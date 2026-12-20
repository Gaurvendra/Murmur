import SwiftUI
import AVFoundation

enum VoiceModel: String, CaseIterable {
    case large = "large-v3", turbo = "large-v3-turbo", original = "model"
    var name: String {
        switch self { case .large: return "Large v3"; case .turbo: return "Turbo"; case .original: return "Turbo Original" }
    }
    var detail: String {
        switch self { case .large: return "Dictate or translate"; case .turbo: return "Fast dictation"; case .original: return "Original compact model" }
    }
    var size: String {
        switch self { case .large: return "FP16   ·   3.10 GB"; case .turbo: return "FP16   ·   1.62 GB"; case .original: return "Q5_0   ·   574 MB" }
    }
    var icon: String {
        switch self { case .large: return "waveform"; case .turbo: return "bolt.fill"; case .original: return "leaf.fill" }
    }
}
struct Options {
    var language = UserDefaults.standard.string(forKey:"language") ?? "auto"
    var cpuOnly = UserDefaults.standard.bool(forKey:"cpuOnly")
    var quality = UserDefaults.standard.integer(forKey:"quality")
    var model = VoiceModel(rawValue:UserDefaults.standard.string(forKey:"voiceModel") ?? "") ?? .original
    var translate = UserDefaults.standard.bool(forKey:"translate")
    var quick = !UserDefaults.standard.bool(forKey:"fullContext")
    var width: String { quality == 2 ? "5" : quality == 1 ? "3" : "1" }
}
final class LiveStatus: ObservableObject {
    @Published var engine = "Loading…"
    @Published var recording = false
    @Published var processing = false
    @Published var testText = ""
    @Published var testing = false
}
struct SettingsView: View {
    let owner: Murmur
    @ObservedObject var live: LiveStatus
    @AppStorage("language") var language = "auto"
    @AppStorage("cpuOnly") var cpuOnly = false
    @AppStorage("quality") var quality = 0
    @AppStorage("voiceModel") var model: VoiceModel = .original
    @AppStorage("translate") var translate = false
    @State var mic = AVCaptureDevice.authorizationStatus(for:.audio) == .authorized
    @State var access = false
    @State var advanced = false
    @State var testing = false
    @State var requested = false
    @AppStorage("fullContext") var fullContext=false
    @Environment(\.colorScheme) var scheme
    var ink:Color { scheme == .dark ? .mint : Color(red:0.01,green:0.39,blue:0.34) }
    var card: Color { scheme == .dark ? Color.white.opacity(0.055) : Color.white }
    var active:Bool { live.recording || live.processing }
    var ready:Bool { mic && access }
    var status:String {
        if live.recording { return "Listening" }
        if live.processing { return "Transcribing" }
        if !ready { return "Setup needed" }
        if live.engine.hasPrefix("Loading") { return "Preparing model" }
        if live.engine.hasPrefix("Load failed") { return "Check model" }
        return "Ready to dictate"
    }
    var body: some View {
        VStack(spacing:0) {
            banner
            VStack(alignment:.leading,spacing:12) {
                if !ready { permissions }
                HStack {
                    Text("Whisper model").font(.title3.bold())
                    Spacer()
                    Label(live.engine,systemImage:"memorychip").font(.callout).foregroundStyle(.secondary)
                }
                HStack(spacing:12) {
                    ForEach(VoiceModel.allCases,id:\.self) { m in modelButton(m) }
                }.disabled(active)
                controls.disabled(active)
                if testing { testArea }
            }.padding(.horizontal,24).padding(.vertical,12)
            Divider()
            HStack(spacing:12) {
                Button {
                    testing.toggle()
                    if !testing { live.testText = "" }
                } label: { Label(testing ? "Close test" : "Test dictation",systemImage:"mic") }
                .disabled(active)
                Button { advanced.toggle() } label: { Label("Advanced",systemImage:"slider.horizontal.3") }
                    .popover(isPresented:$advanced) { tuning }
                    .disabled(active)
                Spacer()
                Text("Saved automatically").font(.caption).foregroundStyle(.secondary)
                Button("Done") { owner.window?.close() }.keyboardShortcut(.defaultAction).disabled(active)
            }.padding(.horizontal,24).padding(.vertical,15)
        }.frame(width:700)
        .background(Color(nsColor:.windowBackgroundColor))
        .onAppear { access=owner.key.ready; mic=owner.micOK }
        .onChange(of:model) { _,_ in owner.engine.prepare(Options()) }
        .onChange(of:cpuOnly) { _,_ in owner.engine.prepare(Options()) }
        .onChange(of:ready) { old,new in
            if new && !old && requested { owner.preferences(); requested=false }
        }
        .onReceive(Timer.publish(every:0.6,on:.main,in:.common).autoconnect()) { _ in
            mic=owner.micOK
            access=owner.key.ready
        }
    }
    var banner: some View {
        HStack(spacing:15) {
            Image(systemName:"waveform").font(.system(size:31,weight:.medium)).foregroundStyle(.mint)
                .frame(width:54,height:54).background(.mint.opacity(0.13),in:RoundedRectangle(cornerRadius:15))
            VStack(alignment:.leading,spacing:5) {
                HStack(spacing:10) {
                    Text("Murmur").font(.system(size:26,weight:.bold,design:.rounded))
                    Label("Offline",systemImage:"lock.fill").font(.caption.weight(.medium)).foregroundStyle(.mint)
                }
                Text("Hold Fn to speak. Release to insert text.").foregroundStyle(.white.opacity(0.82))
            }
            Spacer()
            HStack(spacing:7) {
                Circle().fill(ready || active ? Color.mint : .orange).frame(width:8,height:8)
                Text(status).font(.callout.weight(.medium))
            }.padding(.horizontal,13).padding(.vertical,8).background(.white.opacity(0.1),in:Capsule())
        }.foregroundStyle(.white).padding(24)
            .background(LinearGradient(colors:[Color(red:0.06,green:0.10,blue:0.17),Color(red:0.06,green:0.23,blue:0.25)],startPoint:.leading,endPoint:.trailing))
    }
    var permissions: some View {
        HStack(spacing:14) {
            Image(systemName:mic ? "keyboard":"mic.fill").font(.title2).foregroundStyle(ink)
            VStack(alignment:.leading,spacing:4) {
                Text(!mic ? "1 of 2   Allow the microphone" : "2 of 2   Enable Fn dictation").font(.headline)
                Text(!mic ? "Choose Allow so Murmur can hear your voice." : "Choose Open System Settings, then turn on Murmur. This window will return automatically.").font(.callout).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
                if requested && mic && !access {
                    Text("No prompt? Click Open Settings. If Murmur is missing, click + and choose Applications → Murmur. If already on, remove it with − and add it again.").font(.caption).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
                }
            }
            Spacer()
            Button(mic ? (requested ? "Open Settings" : "Allow Accessibility") : "Allow microphone") {
                if !mic {
                    if AVCaptureDevice.authorizationStatus(for:.audio) == .notDetermined {
                        AVCaptureDevice.requestAccess(for:.audio) { allowed in
                            DispatchQueue.main.async { mic=allowed }
                        }
                    } else { owner.mic() }
                } else {
                    requested=true
                    let prompt=kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
                    if AXIsProcessTrustedWithOptions([prompt:true] as CFDictionary) || owner.hasPrompted {
                        owner.access()
                    }
                    owner.hasPrompted=true
                }
            }.buttonStyle(.borderedProminent).tint(ink)
        }.padding(14).background(card,in:RoundedRectangle(cornerRadius:13))
    }
    func modelButton(_ m:VoiceModel) -> some View {
        let selected = m == model
        return Button {
            model=m
            if m != .large { translate=false }
        } label: {
            VStack(alignment:.leading,spacing:6) {
                HStack {
                    Image(systemName:m.icon).font(.system(size:19,weight:.medium)).foregroundStyle(ink)
                    Spacer()
                    Image(systemName:selected ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(selected ? ink : Color.secondary.opacity(0.5)).font(.title3)
                }.padding(.bottom,5)
                Text(m.name).font(.system(size:17,weight:.semibold))
                Text(m.detail).foregroundStyle(.secondary)
                Text(m.size).font(.system(size:11,weight:.medium,design:.monospaced)).foregroundStyle(ink).padding(.top,4)
            }.padding(15).frame(maxWidth:.infinity,alignment:.leading)
                .background(card).overlay(selected ? ink.opacity(0.07) : Color.clear)
                .clipShape(RoundedRectangle(cornerRadius:14))
                .overlay(RoundedRectangle(cornerRadius:14).strokeBorder(selected ? ink : .secondary.opacity(0.2),lineWidth:selected ? 2 : 1))
                .contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityValue(selected ? "Selected" : "")
    }
    var controls: some View {
        VStack(spacing:9) {
            HStack {
                Label("Response",systemImage:"bolt")
                Spacer()
                Picker("Response",selection:$fullContext) {
                    Text("Quick").tag(false)
                    Text("Full context").tag(true)
                }.labelsHidden().pickerStyle(.segmented).frame(width:220)
            }
            Text(fullContext ? "Processes the whole recording on release. Best when quick mode misses words." : "Starts on pauses while you speak. Shorter windows can affect accuracy.").font(.caption).foregroundStyle(.secondary).frame(maxWidth:.infinity,alignment:.leading)
            Divider()
            HStack {
                Label("Spoken language",systemImage:"globe")
                Spacer()
                Picker("Spoken language",selection:$language) {
                    Text("Auto-detect").tag("auto")
                    Divider()
                    ForEach(languages,id:\.0) { pair in Text(pair.1).tag(pair.0) }
                }.labelsHidden().fixedSize()
            }
            Divider()
            HStack {
                Label("Output",systemImage:"text.alignleft")
                Spacer()
                if model == .large {
                    Picker("Output",selection:$translate) {
                        Text("Dictate").tag(false)
                        Text("Translate to English").tag(true)
                    }.labelsHidden().pickerStyle(.segmented).frame(width:285)
                } else { Text("Dictation only · Large v3 adds English translation").font(.callout).foregroundStyle(.secondary) }
            }
        }.padding(15).background(card,in:RoundedRectangle(cornerRadius:13))
    }
    var tuning: some View {
        VStack(alignment:.leading,spacing:14) {
            Text(model.name + " processing").font(.headline)
            Picker("Decoding",selection:$quality) {
                Text("Fast").tag(0)
                Text("Balanced").tag(1)
                Text("Thorough").tag(2)
            }.pickerStyle(.segmented)
            Text("More thorough decoding checks additional word sequences and takes longer.").font(.callout).foregroundStyle(.secondary).fixedSize(horizontal:false,vertical:true)
            Picker("Processor",selection:$cpuOnly) {
                Text("Automatic · GPU preferred").tag(false)
                Text("CPU only").tag(true)
            }
            Divider()
            Button("Restore defaults") { language="auto"; cpuOnly=false; quality=0; model = .original; translate=false; fullContext=false }
        }.padding(20).frame(width:360)
    }
    var testArea: some View {
        HStack(spacing:12) {
            Button(live.recording ? "Stop" : "Record test") {
                if live.recording { owner.toggle(false) }
                else { owner.toggle(true, test:true) }
            }.disabled(!mic || live.processing || (live.recording && !live.testing))
            ScrollView {
                Text(live.testText.isEmpty ? (mic ? "Record a short phrase. Your result appears here." : "Allow microphone access first.") : live.testText)
                    .frame(maxWidth:.infinity,alignment:.leading).textSelection(.enabled)
            }.frame(height:42)
            Button("Copy") { owner.copyLast() }.disabled(active || live.testText.isEmpty || live.testText != owner.last)
        }.padding(12).background(card,in:RoundedRectangle(cornerRadius:12))
    }
}
extension Murmur {
    @objc func preferences() {
        if window == nil {
            let w = NSWindow(contentViewController:NSHostingController(rootView:SettingsView(owner:self,live:live)))
            w.styleMask = [.titled,.closable,.miniaturizable]
            w.title = "Murmur Settings"
            w.isReleasedWhenClosed = false
            w.center()
            window = w
        }
        NSApp.activate(ignoringOtherApps:true)
        window?.makeKeyAndOrderFront(nil)
    }
    func applicationShouldHandleReopen(_ sender:NSApplication,hasVisibleWindows flag:Bool)->Bool {
        preferences()
        return true
    }
}
