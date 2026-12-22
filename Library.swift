import SwiftUI

enum Tone:String, Codable, CaseIterable {
    case neutral="Neutral", formal="Formal", casual="Casual", verbatim="Verbatim"
    var hint:String {
        switch self {
        case .neutral: return "Apply your dictionary and keep Whisper’s punctuation."
        case .formal: return "Expand common English contractions and add a final period."
        case .casual: return "Use common English contractions and drop the last period."
        case .verbatim: return "Use Whisper’s output directly, skipping dictionary and style edits."
        }
    }
}
enum PasteMode:String, Codable, CaseIterable {
    case standard="⌘V", plain="⌥⇧⌘V", direct="Type directly", copy="Copy only"
}
struct AppRule:Codable,Identifiable {
    var id:String, name:String, tone:Tone, paste:PasteMode
}
struct Term:Codable,Identifiable {
    var id=UUID()
    var heard:String, written:String
}
struct Entry:Codable,Identifiable {
    var id=UUID()
    var date=Date()
    var text:String, app:String, duration:Double
}
struct Snippet: Codable, Identifiable {
    var id = UUID()
    var phrase = ""
    var body = ""
    static func key(_ text: String) -> String {
        text.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines.union(.punctuationCharacters))
            .split(whereSeparator: { $0.isWhitespace }).joined(separator:" ").lowercased()
    }
    func expand(at date: Date = Date()) -> String {
        body.replacingOccurrences(of:"{{date}}",with:date.formatted(date:.abbreviated,time:.omitted))
            .replacingOccurrences(of:"{{time}}",with:date.formatted(date:.omitted,time:.shortened))
    }
}
struct Archive:Codable {
    var snippets: [Snippet]?
    var entries=[Entry](), terms=[Term](), apps=[AppRule]()
    func render(_ raw:String, tone:Tone)->String {
        if tone == .verbatim { return raw }
        let key = Snippet.key(raw)
        if !key.isEmpty, let snippet = snippets?.first(where: { Snippet.key($0.phrase) == key }) {
            return snippet.expand()
        }
        var text=raw
        let pairs=[("I'm","I am"),("can't","cannot"),("won't","will not"),("don't","do not"),("we're","we are"),("it's","it is"),("you're","you are"),("I'll","I will")]
        if tone != .neutral {
            for (short,long) in pairs {
                let (a,b) = tone == .formal ? (short,long):(long,short)
                text=text.replacingOccurrences(of:"(?<![\\p{L}\\p{N}_])"+a.replacingOccurrences(of:"'",with:"['’]")+"(?![\\p{L}\\p{N}_])",with:b,options:.regularExpression)
            }
        }
        if !terms.isEmpty {
            let keys=terms.map(\.heard).sorted{$0.count > $1.count}.map(NSRegularExpression.escapedPattern).joined(separator:"|")
            if let regex=try? NSRegularExpression(pattern:"(?<![\\p{L}\\p{N}_])(?:"+keys+")(?![\\p{L}\\p{N}_])",options:.caseInsensitive) {
                let source=text as NSString
                let output=NSMutableString(string:text)
                for m in regex.matches(in:text,range:NSRange(location:0,length:source.length)).reversed() {
                    if let term=terms.first(where:{$0.heard.caseInsensitiveCompare(source.substring(with:m.range)) == .orderedSame}) {
                        output.replaceCharacters(in:m.range,with:term.written)
                    }
                }
                text=output as String
            }
        }
        if tone == .formal, let end=text.last, end.isLetter || end.isNumber { text+="." }
        if tone == .casual && text.hasSuffix(".") && !text.hasSuffix("..") { text.removeLast() }
        return text
    }
}
final class Library:ObservableObject {
    @Published var issue=""
    @Published var data=Archive() { didSet { persist() } }
    let file:URL
    private var blocked=false
    init(folder:URL=URL.applicationSupportDirectory.appending(path:"Murmur")) {
        file=folder.appending(path:"Library.json")
        do {
            try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true,attributes:[.posixPermissions:0o700])
            if FileManager.default.fileExists(atPath:file.path) {
                data=try JSONDecoder().decode(Archive.self,from:Data(contentsOf:file))
            }
        } catch { blocked=true; issue="Couldn’t open local library. Changes are temporary. "+error.localizedDescription }
    }
    private func persist() {
        guard !blocked else { return }
        do {
            try JSONEncoder().encode(data).write(to:file,options:.atomic)
            issue=""
        } catch { issue="Couldn’t save changes. "+error.localizedDescription }
    }
    func learn(_ heard:String,_ written:String) {
        let a=heard.trimmingCharacters(in:.whitespacesAndNewlines)
        let b=written.trimmingCharacters(in:.whitespacesAndNewlines)
        guard !a.isEmpty else { return }
        data.terms.removeAll{$0.heard.caseInsensitiveCompare(a) == .orderedSame}
        data.terms.insert(Term(heard:a,written:b.isEmpty ? a:b),at:0)
    }
    func rule(for app:NSRunningApplication?)->AppRule {
        let id=app?.bundleIdentifier ?? ""
        return data.apps.first{$0.id==id} ?? AppRule(id:id,name:app?.localizedName ?? "Dictation",tone:Tone(rawValue:UserDefaults.standard.string(forKey:"tone") ?? "") ?? .neutral,paste:PasteMode(rawValue:UserDefaults.standard.string(forKey:"paste") ?? "") ?? .standard)
    }
}
