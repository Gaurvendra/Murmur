import Foundation
import AVFoundation
func runBench() {
    let engine=LocalEngine()
    let clips=CommandLine.arguments.dropFirst(2).map { path -> [Float] in
        let f=try! AVAudioFile(forReading:URL(fileURLWithPath:path))
        let b=AVAudioPCMBuffer(pcmFormat:f.processingFormat,frameCapacity:AVAudioFrameCount(f.length))!
        try! f.read(into:b)
        return Array(UnsafeBufferPointer(start:b.floatChannelData![0],count:Int(b.frameLength)))
    }
    for model in [VoiceModel.original,.turbo,.large] {
        var o=Options(); o.model=model; o.quality=0; o.cpuOnly=false; o.language="auto"; o.translate=false;o.quick=true
        let load=Date()
        try! engine.open(o)
        print(model.rawValue,"load",Date().timeIntervalSince(load));fflush(stdout)
        for mode in ["warm","quick","quick","quick","full","live","pause"] {
            o.quick = mode != "full"
            for (i,a) in clips.enumerated() {
                let start=Date()
                var released=start
                var result=""
                if mode=="live" || mode=="pause" {
                    let utterance=Utterance(engine,o)
                    for pos in stride(from:0,to:a.count,by:1600) {
                        let end=min(pos+1600,a.count)
                        Thread.sleep(until:start.addingTimeInterval(Double(end)/16000))
                        utterance.push(Array(a[pos..<end]))
                    }
                    if mode=="pause" {
                        for _ in 0..<8 { Thread.sleep(forTimeInterval:0.1);utterance.push([Float](repeating:0,count:1600)) }
                    }
                    released=Date()
                    var done=false
                    utterance.finish { value in result=value ?? "ERROR";done=true }
                    while !done { RunLoop.current.run(until:Date().addingTimeInterval(0.002)) }
                } else {
                    result=try! engine.recognize(a,o)
                }
                print(model.rawValue,mode,i,Date().timeIntervalSince(released),result);fflush(stdout)
            }
        }
        if model == .large {
            o.translate=true;o.language="es"
            print("translation",try! engine.recognize(clips[1],o))
        }
    }
    engine.stop()
}
