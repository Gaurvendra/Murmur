import Foundation
import AVFoundation

enum EngineFault: Error { case failed }
final class LocalEngine {
    let queue = DispatchQueue(label:"Murmur.Inference",qos:.userInitiated)
    private var process:Process?
    private var input:FileHandle?, output:FileHandle?
    private var current:VoiceModel?
    private var cpu=false
    private var fallback:VoiceModel?
    private var desired = UUID()
    var notice: ((String)->Void)?
    func prepare(_ o: Options) {
        let token=UUID()
        desired=token
        notice?("Loading " + o.model.name + "…")
        queue.async {
            let ok = (try? self.open(o)) != nil
            let message = ok ? o.model.name + (self.cpu ? " · CPU" : " · GPU") : "Load failed · select another model"
            DispatchQueue.main.async { if self.desired == token { self.notice?(message) } }
        }
    }
    private func read(_ count:Int) throws -> Data {
        guard let output else { throw EngineFault.failed }
        var d=Data()
        while d.count < count {
            guard let part=try output.read(upToCount:count-d.count), !part.isEmpty else { throw EngineFault.failed }
            d.append(part)
        }
        return d
    }
    private func response() throws -> String {
        let n=try read(4).withUnsafeBytes { Int($0.loadUnaligned(as:UInt32.self)) }
        guard n<=4_000_000 else { throw EngineFault.failed }
        return String(decoding:try read(n),as:UTF8.self).trimmingCharacters(in:.whitespacesAndNewlines)
    }
    func stop() {
        try? input?.close()
        if let p=process, p.isRunning { p.terminate();p.waitUntilExit() }
        try? output?.close()
        process=nil;input=nil;output=nil;current=nil
    }
    func open(_ o:Options) throws {
        let useCPU=o.cpuOnly || fallback==o.model
        if current==o.model && cpu==useCPU && process?.isRunning==true { return }
        stop()
        let p=Process(),to=Pipe(),from=Pipe()
        p.executableURL=Bundle.main.executableURL!.deletingLastPathComponent().appendingPathComponent("murmur-engine")
        p.arguments=[Bundle.main.resourceURL!.appendingPathComponent(o.model.rawValue+".bin").path,useCPU ? "cpu":"gpu"]
        p.standardInput=to;p.standardOutput=from;p.standardError=FileHandle.nullDevice
        try p.run()
        input=to.fileHandleForWriting;output=from.fileHandleForReading;process=p
        cpu=useCPU
        do {
            guard try response()=="ready" else { throw EngineFault.failed }
            current=o.model
        } catch {
            stop()
            if useCPU { throw error }
            fallback=o.model;try open(o)
        }
    }
    func recognize(_ samples:[Float],_ o:Options,retry:Bool=true) throws -> String {
        try open(o)
        let lang=Data(o.language.utf8)
        let head:[UInt32]=[UInt32(samples.count),UInt32(lang.count),UInt32(o.width) ?? 1,o.model == .large && o.translate ? 1:0,o.quick ? 1:0]
        var request=head.withUnsafeBytes { Data($0) }
        request.append(lang)
        samples.withUnsafeBytes { request.append(contentsOf:$0) }
        do {
            guard let input else { throw EngineFault.failed }
            try input.write(contentsOf:request)
            let result=try response()
            return result=="[BLANK_AUDIO]" ? "" : result
        } catch {
            stop()
            guard retry else { throw error }
            fallback=o.model
            DispatchQueue.main.async { self.notice?(o.model.name+" · CPU") }
            return try recognize(samples,o,retry:false)
        }
    }
}

// All analysis and decoding for a phrase runs in order on the engine queue.
final class Utterance {
    let engine:LocalEngine, options:Options
    var pending=[Float](), text=[String]()
    var failed=false, voiced=false, quiet=0
    init(_ engine:LocalEngine,_ options:Options) { self.engine=engine; self.options=options }
    func push(_ audio:[Float]) {
        engine.queue.async {
            let rms=sqrt(audio.reduce(Float.zero){$0+$1*$1}/Float(max(1,audio.count)))
            let peak=audio.reduce(Float.zero){max($0,abs($1))}
            self.pending.append(contentsOf:audio)
            if rms>0.003 || peak>0.015 { self.voiced=true;self.quiet=0 }
            else { self.quiet+=audio.count }
            if self.options.quick && self.voiced && self.pending.count>=24000 && self.quiet>=4000 {
                self.decode()
            } else if !self.voiced && self.pending.count>8000 {
                self.pending=Array(self.pending.suffix(4000))
            }
        }
    }
    private func decode() {
        defer { pending.removeAll(keepingCapacity:true);voiced=false;quiet=0 }
        guard voiced, pending.count>=2400 else { return }
        do {
            let s=try engine.recognize(pending,options)
            if !s.isEmpty { text.append(s) }
        } catch { failed=true }
    }
    func finish(_ done:@escaping (String?)->Void) {
        engine.queue.async {
            self.decode()
            let answer=self.failed ? nil:self.text.joined(separator:" ")
            DispatchQueue.main.async { done(answer) }
        }
    }
}

final class Capture {
    private let system=AVAudioEngine()
    private let lock=NSLock()
    private var accepting=true
    var level:Double { lock.lock();defer{lock.unlock()};return meter }
    private var meter=0.0
    private var installed=false
    let phrase:Utterance
    init(_ phrase:Utterance){ self.phrase=phrase }
    func start() throws {
        let node=system.inputNode, format=node.outputFormat(forBus:0)
        guard format.sampleRate>0, format.channelCount>0,
              let target=AVAudioFormat(standardFormatWithSampleRate:16000,channels:1),
              let converter=AVAudioConverter(from:format,to:target) else { throw EngineFault.failed }
        node.installTap(onBus:0,bufferSize:1024,format:format){ [weak self] buffer,_ in
            guard let self else {return}
            self.lock.lock();defer{self.lock.unlock()}
            guard self.accepting else {return}
            let cap=AVAudioFrameCount(Double(buffer.frameLength)*16000/format.sampleRate)+128
            guard let out=AVAudioPCMBuffer(pcmFormat:target,frameCapacity:cap) else {return}
            var supplied=false
            var error:NSError?
            let status=converter.convert(to:out,error:&error){ _,flag in
                if supplied {flag.pointee = .noDataNow;return nil}
                supplied=true;flag.pointee = .haveData;return buffer
            }
            guard status != .error, out.frameLength>0,let ptr=out.floatChannelData?[0] else {return}
            let audio=Array(UnsafeBufferPointer(start:ptr,count:Int(out.frameLength)))
            self.meter=min(1,sqrt(Double(audio.reduce(Float.zero){$0+$1*$1})/Double(audio.count))*12)
            self.phrase.push(audio)
        }
        installed=true
        system.prepare()
        do {try system.start()} catch {stop();throw error}
    }
    func stop() {
        system.stop()
        if installed {system.inputNode.removeTap(onBus:0);installed=false}
        lock.lock();accepting=false;lock.unlock()
    }
}
