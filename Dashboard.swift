import SwiftUI
import UniformTypeIdentifiers

enum Page:String,CaseIterable {
    case home="Home", history="History", dictionary="Dictionary", snippets="Snippets", styles="Styles", speech="Speech model", settings="Settings", about="About"
    var icon:String {
        switch self {
        case .home:return "house"
        case .history:return "clock.arrow.circlepath"
        case .dictionary:return "character.book.closed"
        case .snippets:return "text.badge.plus"
        case .styles:return "textformat"
        case .speech:return "waveform"
        case .settings:return "gearshape"
        case .about:return "info.circle"
        }
    }
}
extension View {
    func tile(_ color:Color)->some View {
        padding(18).frame(maxWidth:.infinity,alignment:.leading)
            .background(color,in:RoundedRectangle(cornerRadius:16))
            .overlay(RoundedRectangle(cornerRadius:16).strokeBorder(.secondary.opacity(0.11)))
    }
}
extension SettingsView {
    var dashboard:some View {
        HStack(spacing:0) {
            VStack(alignment:.leading,spacing:5) {
                HStack {
                    Image(systemName:"waveform").font(.title2.bold()).foregroundStyle(.white).frame(width:35,height:35).background(ink.gradient,in:RoundedRectangle(cornerRadius:11))
                    Text("Murmur").font(.system(size:21,weight:.bold,design:.rounded))
                }.padding(.leading,9).padding(.bottom,24)
                ForEach(Page.allCases,id:\.self) { tab in
                    if tab == .settings { Spacer(); Divider().padding(.vertical,8) }
                    Button { page=tab } label:{
                        HStack(spacing:10) {
                            Image(systemName:tab.icon).frame(width:20)
                            Text(tab.rawValue).fontWeight(page == tab ? .semibold:.regular)
                            Spacer()
                        }.padding(10).foregroundStyle(page == tab ? ink:Color.primary)
                        .background {
                            if page == tab { RoundedRectangle(cornerRadius:10).fill(ink.opacity(0.12)).matchedGeometryEffect(id:"tab",in:nav) }
                        }.contentShape(Rectangle())
                    }.buttonStyle(.plain)
                    .background(RoundedRectangle(cornerRadius:10).fill(Color.primary.opacity(hovered == tab && tab != page ? 0.05:0)))
                    .onHover { over in
                        withAnimation(reduceMotion ? nil:.easeOut(duration:0.16)) {
                            if over { hovered=tab } else if hovered==tab { hovered=nil }
                        }
                    }
                }
                Label("On this Mac",systemImage:"lock.fill").font(.caption).foregroundStyle(.secondary).padding(12)
            }.padding(15).padding(.top,28).frame(width:196).background(.regularMaterial)
            Divider()
            ScrollView {
                VStack(alignment:.leading,spacing:17) {
                    HStack {
                        Text(page.rawValue).font(.system(size:29,weight:.bold,design:.rounded))
                        Spacer()
                        if page != .home { Text(status).foregroundStyle(ink) }
                    }
                    if !library.issue.isEmpty { Text(library.issue).foregroundStyle(.orange) }
                    if !ready && (page == .home || page == .settings) { permissions }
                    Group {
                        switch page {
                        case .home: home
                        case .history: history
                        case .dictionary: dictionary
                        case .snippets: snippets
                        case .styles: styles
                        case .speech: speech.disabled(active)
                        case .settings: settingsPage
                        case .about: about
                        }
                    }.id(page).transition(reduceMotion ? .identity : .opacity.combined(with:.offset(y:5)))
                }.padding(28).padding(.top,12)
            }.background(scheme == .dark ? Color(white:0.095):Color(red:0.953,green:0.966,blue:0.968))
        }.frame(minWidth:900,minHeight:590).ignoresSafeArea(.container,edges:.top)
        .tint(ink).animation(reduceMotion ? nil:.smooth(duration:0.28),value:page)
    }
    var home:some View {
        let today=library.data.entries.filter{Calendar.current.isDateInToday($0.date)}
        let words=today.reduce(0){$0+$1.text.split(whereSeparator:{$0.isWhitespace}).count}
        let saved=max(0,Double(words)*60/Double(max(1,speed))-today.reduce(0){$0+$1.duration})
        return VStack(alignment:.leading,spacing:16) {
            HStack(spacing:16) {
                Image(systemName:live.paused ? "pause.fill":"waveform")
                    .font(.system(size:30)).symbolEffect(.variableColor.iterative,isActive:active && !reduceMotion)
                    .foregroundStyle(.mint).frame(width:58,height:58).background(.white.opacity(0.1),in:Circle())
                VStack(alignment:.leading,spacing:6) {
                    Text(status).font(.title2.bold()).contentTransition(.opacity)
                    Text(live.paused ? "Fn dictation is off" : live.recording ? (live.testing ? "Press Stop to finish":"Release Fn to finish") : "Hold Fn to speak · Release to type")
                        .foregroundStyle(.white.opacity(0.8))
                    Label(live.engine,systemImage:"memorychip").font(.caption.bold()).foregroundStyle(.mint)
                }
                Spacer()
                Button { owner.pause() } label:{
                    Label(live.paused ? "Resume":"Pause",systemImage:live.paused ? "play.fill":"pause.fill").padding(.horizontal,14).padding(.vertical,9).background(.white.opacity(0.14),in:Capsule())
                }.buttonStyle(.plain).disabled(active)
            }.foregroundStyle(.white).padding(22).background(LinearGradient(colors:[Color(red:0.045,green:0.12,blue:0.18),Color(red:0.04,green:0.33,blue:0.31)],startPoint:.topLeading,endPoint:.bottomTrailing),in:RoundedRectangle(cornerRadius:20))
            .animation(reduceMotion ? nil:.easeInOut,value:status)
            HStack(spacing:12) {
                metric("Words today","\(words)","text.word.spacing")
                metric("Time saved · est.",saved < 60 ? "\(Int(saved)) sec":"\(Int(saved/60)) min","timer")
                metric("Dictations today","\(today.count)","mic")
            }.help("Based on saved dictations today and \(speed) typed words per minute.")
            Text("Try dictation").font(.headline)
            testArea
            HStack {
                Text("Recent dictations").font(.headline)
                Spacer()
                Button("View history") { page = .history }.buttonStyle(.link)
            }
            if privateMode { Text("History is off. New dictations won’t count toward today’s totals.").foregroundStyle(.secondary) }
            if library.data.entries.isEmpty { Text("Dictate in another app to see your first entry here. Tests stay out of history.").foregroundStyle(.secondary).tile(card) }
            ForEach(library.data.entries.prefix(3)) { item in entryRow(item) }
        }
    }
    func metric(_ title:String,_ value:String,_ icon:String)->some View {
        VStack(alignment:.leading,spacing:9) {
            Label(title,systemImage:icon).foregroundStyle(.secondary)
            Text(value).font(.system(size:24,weight:.semibold,design:.rounded)).contentTransition(.numericText()).animation(reduceMotion ? nil:.smooth(duration:0.35),value:value)
        }.tile(card)
    }
    func entryRow(_ item:Entry)->some View {
        VStack(alignment:.leading,spacing:8) {
            HStack {
                Text(item.app).fontWeight(.medium).foregroundStyle(ink)
                Text(item.date.formatted(date:.abbreviated,time:.shortened)).font(.caption).foregroundStyle(.secondary)
                Spacer()
                Button("Fix") { edit=item }
                Button(copied == item.id ? "Copied":"Copy") {
                    let board=NSPasteboard.general
                    board.clearContents()
                    board.setString(item.text,forType:.string)
                    copied=item.id
                    DispatchQueue.main.asyncAfter(deadline:.now()+1.5) { if copied == item.id { copied=nil } }
                }
                if page == .history {
                    Button(role:.destructive) {
                        library.data.entries.removeAll{$0.id==item.id}
                        if owner.last==item.text { owner.last="" }
                    } label:{ Image(systemName:"trash") }.help("Delete dictation")
                }
            }.buttonStyle(.borderless)
            Text(item.text).lineLimit(page == .home ? 2:nil).textSelection(.enabled).fixedSize(horizontal:false,vertical:true)
        }.tile(card)
    }
    var history:some View {
        let rows=library.data.entries.filter{query.isEmpty || $0.text.localizedCaseInsensitiveContains(query) || $0.app.localizedCaseInsensitiveContains(query)}
        return LazyVStack(alignment:.leading,spacing:12) {
            HStack {
                TextField("Search dictations or apps",text:$query).textFieldStyle(.roundedBorder)
                Button("Clear history",role:.destructive){ clearing=true }.disabled(library.data.entries.isEmpty)
            }
            if rows.isEmpty { ContentUnavailableView("No dictations found",systemImage:"clock") }
            ForEach(rows){entryRow($0)}
        }
    }
    var dictionary:some View {
        VStack(alignment:.leading,spacing:14) {
            VStack(alignment:.leading,spacing:12) {
                Text("Names and replacements").font(.headline)
                Text("Match whole words or phrases, ignoring case. Leave the second field empty to save the spelling you typed.").foregroundStyle(.secondary)
                HStack {
                    TextField("When I say…",text:$heard)
                    Image(systemName:"arrow.right")
                    TextField("Write instead…",text:$written)
                    Button("Save"){ library.learn(heard,written); heard=""; written="" }.disabled(heard.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty).buttonStyle(.borderedProminent)
                }.textFieldStyle(.roundedBorder)
            }.tile(card)
            TextField("Search dictionary",text:$filter).textFieldStyle(.roundedBorder)
            ForEach(library.data.terms.filter{filter.isEmpty || ($0.heard+" "+$0.written).localizedCaseInsensitiveContains(filter)}) { term in
                HStack {
                    Text(term.heard)
                    Image(systemName:"arrow.right").foregroundStyle(.secondary)
                    Text(term.written).bold()
                    Spacer()
                    Button("Edit"){heard=term.heard;written=term.written}
                    Button(role:.destructive){library.data.terms.removeAll{$0.id==term.id}} label:{Image(systemName:"trash")}
                }.tile(card)
            }
        }
    }
    func choices(_ style:Binding<Tone>,_ keys:Binding<PasteMode>)->some View {
        HStack {
            Picker("Style",selection:style){ ForEach(Tone.allCases,id:\.self){Text($0.rawValue)} }
            Picker("Paste",selection:keys){ ForEach(PasteMode.allCases,id:\.self){Text($0.rawValue)} }
        }
    }
    var styles:some View {
        VStack(alignment:.leading,spacing:15) {
            VStack(alignment:.leading,spacing:12) {
                Text("Default for all apps").font(.headline)
                choices($tone,$paste)
                Text(tone.hint).foregroundStyle(.secondary)
                Text("⌘V pastes normally. ⌥⇧⌘V matches the destination’s formatting in supported apps.").font(.callout).foregroundStyle(.secondary)
                Divider()
                Text("Preview").font(.headline)
                Text(library.data.render("I'm ready to send the report.",tone:tone)).foregroundStyle(ink)
            }.tile(card)
            HStack {
                Text("App overrides").font(.headline)
                Spacer()
                Button("Add application…") {
                    let panel=NSOpenPanel()
                    panel.allowedContentTypes=[.applicationBundle]
                    panel.directoryURL=URL(fileURLWithPath:"/Applications")
                    if panel.runModal() == .OK, let url=panel.url,let id=Bundle(url:url)?.bundleIdentifier,
                       !library.data.apps.contains(where:{$0.id==id}) {
                        library.data.apps.append(AppRule(id:id,name:url.deletingPathExtension().lastPathComponent,tone:tone,paste:paste))
                    }
                }
            }
            Text("Murmur uses the app in front when you press Fn.").foregroundStyle(.secondary)
            ForEach($library.data.apps) { $rule in
                VStack(alignment:.leading,spacing:10) {
                    HStack {
                        Text(rule.name).bold()
                        Spacer()
                        Button("Remove"){ let id=rule.id; library.data.apps.removeAll{$0.id==id} }
                    }
                    choices($rule.tone,$rule.paste)
                    Text(rule.tone.hint).foregroundStyle(.secondary)
                }.tile(card)
            }
        }
    }
    var speech:some View {
        VStack(alignment:.leading,spacing:14) {
            Label(live.engine,systemImage:"memorychip").foregroundStyle(ink)
            HStack(spacing:10){ ForEach(VoiceModel.allCases,id:\.self){modelButton($0)} }
            controls
            tuning
            Text("Quick mode starts processing at pauses. Precision comes with each model. All three models are installed. Additional models require a compatible Murmur build.").foregroundStyle(.secondary)
            Button("Show bundled models"){NSWorkspace.shared.open(Bundle.main.resourceURL!)}
        }
    }
    var settingsPage:some View {
        VStack(alignment:.leading,spacing:16) {
            VStack(alignment:.leading,spacing:14) {
                Toggle("Save dictations on this Mac",isOn:Binding(get:{!privateMode},set:{privateMode = !$0})).toggleStyle(.switch)
                Text("History stores text, app name, time and duration until deleted. No audio is saved. Tests are excluded. Turning off history keeps earlier entries.").foregroundStyle(.secondary)
                HStack {
                    Button("Show local folder"){NSWorkspace.shared.open(library.file.deletingLastPathComponent())}
                    Button("Clear history",role:.destructive){clearing=true}.disabled(library.data.entries.isEmpty)
                }
                Divider()
                Stepper("Typing speed · \(speed) words per minute",value:$speed,in:10...180,step:5)
                Text("Time saved is estimated typing time minus recording time for today’s saved entries.").foregroundStyle(.secondary)
            }.tile(card)
            HStack {
                Label("Hold Fn to dictate",systemImage:"keyboard")
                Spacer()
                Button("Microphone"){owner.mic()}
                Button("Accessibility"){owner.access()}
            }.tile(card)
        }
    }
    var about:some View {
        VStack(alignment:.leading,spacing:16) {
            Image(systemName:"waveform").font(.system(size:48)).foregroundStyle(ink)
            Text("Murmur "+(Bundle.main.object(forInfoDictionaryKey:"CFBundleShortVersionString") as? String ?? "")).font(.largeTitle.bold())
            Text("Offline dictation for Apple silicon. Built with OpenAI Whisper and whisper.cpp.")
            ForEach(["OpenAI","Whisper"],id:\.self) { name in
                Button(name+" license"){NSWorkspace.shared.open(Bundle.main.resourceURL!.appending(path:name+"-LICENSE.txt"))}
            }
        }.tile(card)
    }
}
struct FixEditor:View {
    @State var entry:Entry
    let library:Library
    let owner:Murmur
    @Environment(\.dismiss) var dismiss
    @State var learn=false
    @State var heard=""
    @State var written=""
    var body:some View {
        VStack(alignment:.leading,spacing:14) {
            Text("Fix dictation").font(.title2.bold())
            TextEditor(text:$entry.text).font(.body).padding(8).frame(height:130).background(.background,in:RoundedRectangle(cornerRadius:10))
            Toggle("Remember a replacement for future dictations",isOn:$learn)
            if learn {
                HStack {
                    TextField("What Murmur heard",text:$heard)
                    Image(systemName:"arrow.right")
                    TextField("Correct spelling",text:$written)
                }.textFieldStyle(.roundedBorder)
                Text("This adds or updates a dictionary rule on your Mac.").foregroundStyle(.secondary)
            }
            HStack {
                Spacer()
                Button("Cancel"){dismiss()}
                Button("Save fix") {
                    if let i=library.data.entries.firstIndex(where:{$0.id==entry.id}) {
                        if owner.last==library.data.entries[i].text { owner.last=entry.text }
                        library.data.entries[i]=entry
                        if learn {library.learn(heard,written)}
                    }
                    dismiss()
                }.keyboardShortcut(.defaultAction).disabled(entry.text.trimmedEmpty || (learn && (heard.trimmedEmpty || written.trimmedEmpty)))
            }
        }.padding(24).frame(width:510)
    }
}
extension String {
    var trimmedEmpty:Bool {trimmingCharacters(in:.whitespacesAndNewlines).isEmpty}
}

struct StartupScreen: View {
    let model: VoiceModel
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    var body: some View {
        ZStack {
            LinearGradient(colors:[Color(red:0.035,green:0.08,blue:0.14),Color(red:0.03,green:0.22,blue:0.23)],startPoint:.topLeading,endPoint:.bottomTrailing)
            RadialGradient(colors:[.mint.opacity(0.13),.clear],center:.center,startRadius:0,endRadius:340)
            VStack(spacing:16) {
                TimelineView(.animation(minimumInterval:1.0/30,paused:reduceMotion)) { context in
                    let phase = reduceMotion ? 0 : context.date.timeIntervalSinceReferenceDate * 3
                    HStack(spacing:5) {
                        ForEach(-10...10,id:\.self) { i in
                            let envelope = 1.0 - abs(Double(i))/11
                            let pulse = 0.55 + 0.45 * cos(phase - Double(i)*0.84)
                            Capsule().fill(Color.mint.opacity(0.4 + envelope*0.6))
                                .frame(width:5,height:6 + envelope * (14 + pulse*60))
                        }
                    }.frame(height:86)
                }.accessibilityHidden(true)
                Text("Murmur").font(.system(size:42,weight:.bold,design:.rounded))
                Text("Loading "+model.name+" on this Mac…").font(.title3).foregroundStyle(.white.opacity(0.8))
            }.foregroundStyle(.white)
        }.ignoresSafeArea()
    }
}

extension SettingsView {
    var snippets: some View {
        VStack(alignment:.leading,spacing:16) {
            HStack {
                Text("Say a short phrase to insert a longer message.").foregroundStyle(.secondary)
                Spacer()
                Button("New snippet") { snippet=Snippet() }.buttonStyle(.borderedProminent)
            }
            Text("Speak the trigger by itself. Verbatim skips snippets. Use {{date}} and {{time}} for local dates and times.").font(.callout).foregroundStyle(.secondary)
            if (library.data.snippets ?? []).isEmpty {
                VStack(alignment:.leading,spacing:12) {
                    Label("Try a daily update",systemImage:"calendar").font(.headline)
                    Text("Say “daily update” to insert a dated checklist.")
                    Button("Customize example") {
                        snippet=Snippet(phrase:"daily update",body:"Update · {{date}}\nCompleted: \nNext: \nBlockers: ")
                    }
                }.tile(card)
            }
            ForEach(library.data.snippets ?? []) { item in
                VStack(alignment:.leading,spacing:10) {
                    HStack {
                        Label(item.phrase,systemImage:"quote.opening").font(.headline).foregroundStyle(ink)
                        Spacer()
                        Button("Edit") { snippet=item }
                        Button(copied == item.id ? "Copied":"Copy") {
                            let board=NSPasteboard.general
                            board.clearContents()
                            board.setString(item.expand(),forType:.string)
                            copied=item.id
                            DispatchQueue.main.asyncAfter(deadline:.now()+1.5) { if copied==item.id { copied=nil } }
                        }
                        Button(role:.destructive) { library.data.snippets?.removeAll{$0.id==item.id} } label:{Image(systemName:"trash")}.help("Delete snippet")
                    }
                    Text(item.body).textSelection(.enabled)
                }.tile(card)
            }
        }
    }
}
struct SnippetEditor: View {
    @State var draft: Snippet
    @ObservedObject var library: Library
    @Environment(\.dismiss) var dismiss
    var body: some View {
        let key = Snippet.key(draft.phrase)
        let duplicate = library.data.snippets?.contains { $0.id != draft.id && Snippet.key($0.phrase)==key } ?? false
        VStack(alignment:.leading,spacing:14) {
            Text("Voice snippet").font(.title2.bold())
            TextField("Spoken phrase, e.g. my sign-off",text:$draft.phrase).textFieldStyle(.roundedBorder)
            if duplicate { Text("This phrase is already in use.").foregroundStyle(.orange) }
            Text("Text to insert").font(.headline)
            TextEditor(text:$draft.body).font(.body).frame(height:125).padding(8).background(.background,in:RoundedRectangle(cornerRadius:10))
            HStack {
                Button("Append date"){ draft.body += "{{date}}" }
                Button("Append time"){ draft.body += "{{time}}" }
                Spacer()
                Button("Cancel"){ dismiss() }
                Button("Save") {
                    var list=library.data.snippets ?? []
                    list.removeAll{$0.id==draft.id}
                    list.insert(draft,at:0)
                    library.data.snippets=list
                    dismiss()
                }.disabled(duplicate || key.isEmpty || draft.body.trimmedEmpty).buttonStyle(.borderedProminent)
            }
        }.padding(24).frame(width:520)
    }
}
