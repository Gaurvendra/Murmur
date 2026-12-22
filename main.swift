import Cocoa
import AVFoundation

final class Wave: NSView {
    var level = 0.0, busy = false
    var message = ""
    override func draw(_ dirtyRect: NSRect) {
        let pill = NSBezierPath(roundedRect:bounds.insetBy(dx:1,dy:1),xRadius:22,yRadius:22)
        NSColor(srgbRed:0.055,green:0.065,blue:0.09,alpha:0.97).setFill()
        pill.fill()
        NSColor.white.withAlphaComponent(0.22).setStroke()
        pill.stroke()
        if !message.isEmpty {
            let s = NSAttributedString(string:message,attributes:[.font:NSFont.systemFont(ofSize:13,weight:.medium),.foregroundColor:NSColor.white])
            s.draw(at:NSPoint(x:(bounds.width-s.size().width)/2,y:(bounds.height-s.size().height)/2))
            return
        }
        let t = ProcessInfo.processInfo.systemUptime
        for i in -6...6 {
            let x = Double(i)
            let pulse = (1 + sin(t * (busy ? 7 : 14) - x * 0.83))/2
            let h = 4 + (busy ? 10*pulse : (4+22*level)*(0.3+0.7*pulse)*(1-abs(x)/9))
            NSColor(srgbRed:busy ? 0.76 : 0.42,green:busy ? 0.72 : 0.96,blue:busy ? 1 : 0.82,alpha:1).setFill()
            NSBezierPath(roundedRect:NSRect(x:bounds.midX+x*6-1.8,y:bounds.midY-h/2,width:3.6,height:h),xRadius:2,yRadius:2).fill()
        }
    }
}

final class Murmur: NSObject, NSApplicationDelegate, NSMenuDelegate {
    let library=Library()
    var destination:AppRule?
    let live = LiveStatus()
    let engine = LocalEngine()
    var began=Date()
    var hasPrompted=false
    let key = Shortcut(), wave = Wave()
    let panel = NSPanel(contentRect:.zero,styleMask:[.borderless,.nonactivatingPanel],backing:.buffered,defer:false)
    let item = NSStatusBar.system.statusItem(withLength:NSStatusItem.squareLength)
    let state = NSMenuItem()
    var window:NSWindow?
    var recorder: Capture?
    var timer: Timer?, hide: Timer?
    var target: pid_t?
    var last = ""
    var micOK: Bool { AVCaptureDevice.authorizationStatus(for:.audio) == .authorized }
    func applicationDidFinishLaunching(_ note:Notification) {
        panel.contentView = wave
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.level = .statusBar
        panel.hidesOnDeactivate = false
        panel.ignoresMouseEvents = true
        panel.collectionBehavior = [.canJoinAllSpaces,.fullScreenAuxiliary,.transient,.ignoresCycle]
        item.button?.image = NSImage(systemSymbolName:"waveform",accessibilityDescription:"Murmur")
        item.button?.toolTip = "Murmur · Hold Fn to dictate"
        let menu = NSMenu()
        menu.delegate = self
        menu.addItem(state)
        menu.addItem(.separator())
        for (title,action) in [("Copy Last Transcript",#selector(copyLast)),("Open Murmur…",#selector(preferences)),("Quit Murmur",#selector(quit))] {
            menu.addItem(withTitle:title,action:action,keyEquivalent:action == #selector(quit) ? "q" : "").target = self
        }
        menu.insertItem(withTitle:"Pause",action:#selector(pause),keyEquivalent:"",at:3).target=self
        item.menu = menu
        key.changed = { [weak self] down in guard let self, !self.live.testing else { return }; self.toggle(down) }
        engine.notice = { [weak self] status in self?.live.engine=status }
        engine.prepare(Options())
        key.start()
        preferences()
    }
    func menuNeedsUpdate(_ menu:NSMenu) {
        menu.item(at:3)?.title = live.paused ? "Resume" : "Pause"
        state.title = live.paused ? "Paused" : !micOK ? "Allow microphone access" : !key.ready ? "Allow Accessibility access" : wave.busy ? "Transcribing…" : recorder != nil ? "Listening…" : "Hold Fn to dictate"
        menu.item(at:2)?.isHidden = last.isEmpty
    }
    @objc func pause() {
        guard !live.recording && !live.processing else { return }
        live.paused.toggle()
        key.paused=live.paused
        item.button?.image=NSImage(systemSymbolName:live.paused ? "pause.circle":"waveform",accessibilityDescription:"Murmur")
    }
    @objc func copyLast() { let p = NSPasteboard.general; p.clearContents(); p.setString(last,forType:.string) }
    func settings(_ name:String) { NSWorkspace.shared.open(URL(string:"x-apple.systempreferences:com.apple.preference.security?Privacy_"+name)!) }
    @objc func mic() { settings("Microphone") }
    @objc func access() { settings("Accessibility") }
    @objc func quit() { NSApp.terminate(nil) }
    func applicationWillTerminate(_ notification:Notification) {
        recorder?.stop()
    }
    func show(_ message:String = "") {
        hide?.invalidate()
        wave.message = message
        let screen = NSScreen.screens.first { $0.frame.contains(NSEvent.mouseLocation) } ?? NSScreen.main!
        let f = screen.visibleFrame, w:CGFloat = message.isEmpty ? 116 : 300
        panel.setFrame(NSRect(x:f.midX-w/2,y:f.minY+26,width:w,height:46),display:true)
        wave.needsDisplay = true
        panel.orderFrontRegardless()
        if !message.isEmpty {
            hide = Timer.scheduledTimer(withTimeInterval:2.5,repeats:false) { _ in self.panel.orderOut(nil) }
        }
    }
    func tick() {
        if let r = recorder {
            wave.level=r.level
            if Date().timeIntervalSince(began)>600 { toggle(false) }
        }
        wave.needsDisplay = true
    }
    func toggle(_ down:Bool, test:Bool = false) {
        if wave.busy || live.paused { return }
        if down {
            guard recorder == nil else { return }
            guard micOK else { show("Allow microphone access for Murmur"); return }
            let front=NSWorkspace.shared.frontmostApplication
            target=front?.processIdentifier
            destination=library.rule(for:front)
            do {
                let r=Capture(Utterance(engine,Options()))
                try r.start()
                began=Date()
                live.testing = test
                live.recording = true
                if test { live.testText = "Listening… Press Stop to finish." }
                recorder = r
                show()
                timer = Timer.scheduledTimer(withTimeInterval:1/30,repeats:true) { _ in self.tick() }
            } catch { show("Couldn’t start the microphone") }
        } else if let r=recorder {
            let duration=Date().timeIntervalSince(began)
            r.stop()
            recorder=nil
            live.recording=false
            let preview=live.testing
            live.testing=false
            live.processing=true
            wave.busy=true
            if preview {live.testText="Transcribing…"}
            r.phrase.finish { result in
                    self.live.processing = false
                    let rule=self.destination ?? self.library.rule(for:nil)
                    let result=result.map { self.library.data.render($0,tone:rule.tone) }
                    if preview { self.live.testText = (result == "") ? "No speech detected." : (result ?? "Transcription failed.") }
                    self.wave.busy = false
                    self.timer?.invalidate()
                    self.panel.orderOut(nil)
                    guard let text = result else { self.show("Transcription failed"); return }
                    guard !text.isEmpty else { self.show("No speech detected"); return }
                    self.last = text
                    if preview { return }
                    if !UserDefaults.standard.bool(forKey:"privateMode") {
                        self.library.data.entries.insert(Entry(text:text,app:rule.name,duration:duration),at:0)
                    }
                    if rule.paste == .copy { self.copyLast(); self.show("Copied"); return }
                    guard self.target == NSWorkspace.shared.frontmostApplication?.processIdentifier, self.key.ready else {
                        self.show("Use Copy Last Transcript in Murmur"); return
                    }
                    self.key.paste(text,mode:rule.paste)
            }
        }
    }
}
signal(SIGPIPE,SIG_IGN)
if CommandLine.arguments.count == 4 && CommandLine.arguments[1]=="--bench" {
    runBench()
    exit(0)
}
let app = NSApplication.shared
let delegate = Murmur()
app.delegate = delegate
app.run()
