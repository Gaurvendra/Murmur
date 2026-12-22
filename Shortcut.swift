import AppKit
import ApplicationServices

final class Shortcut {
    var changed: (Bool) -> Void = { _ in }
    private var tap: CFMachPort?
    private var source: CFRunLoopSource?
    private var monitor: Timer?
    var paused=false
    private var held = false
    var ready: Bool {
        guard let tap else { return false }
        return CGEvent.tapIsEnabled(tap: tap)
    }

    func start() {
        precondition(Thread.isMainThread)
        guard monitor == nil else { return }
        refresh()
        let timer = Timer(timeInterval: 2, repeats: true) { [weak self] _ in
            self?.refresh()
        }
        RunLoop.main.add(timer, forMode: .common)
        monitor = timer
    }

    private func update(_ down: Bool) {
        guard held != down else { return }
        held = down
        DispatchQueue.main.async { [weak self] in self?.changed(down) }
    }

    private func refresh() {
        guard AXIsProcessTrusted() else {
            update(false)
            if let tap { CFMachPortInvalidate(tap) }
            tap = nil
            source = nil
            return
        }
        if let tap, CFMachPortIsValid(tap) {
            if !ready { CGEvent.tapEnable(tap: tap, enable: true) }
            if held && !CGEventSource.flagsState(.hidSystemState).contains(.maskSecondaryFn) {
                update(false)
            }
            return
        }
        let mask = CGEventMask(1) << CGEventType.flagsChanged.rawValue
        guard let port = CGEvent.tapCreate(
            tap: .cgSessionEventTap, place: .headInsertEventTap,
            options: .defaultTap, eventsOfInterest: mask,
            callback: { _, type, event, context in
                guard let context else { return Unmanaged.passUnretained(event) }
                let owner = Unmanaged<Shortcut>.fromOpaque(context).takeUnretainedValue()
                if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                    owner.update(false)
                    if let tap = owner.tap { CGEvent.tapEnable(tap: tap, enable: true) }
                } else if type == .flagsChanged,
                          event.getIntegerValueField(.keyboardEventKeycode) == 63 {
                    if owner.paused { return Unmanaged.passUnretained(event) }
                    owner.update(event.flags.contains(.maskSecondaryFn))
                    return nil
                }
                return Unmanaged.passUnretained(event)
            }, userInfo: Unmanaged.passUnretained(self).toOpaque()
        ), let loopSource = CFMachPortCreateRunLoopSource(nil, port, 0) else { return }
        tap = port
        source = loopSource
        CFRunLoopAddSource(CFRunLoopGetMain(), loopSource, .commonModes)
        CGEvent.tapEnable(tap: port, enable: true)
    }

    // Keep each event within the 20 UTF-16 unit limit, including surrogate pairs.
    static func chunks(_ text: String) -> [[UInt16]] {
        var result = [[UInt16]]()
        var buffer = [UInt16]()
        for scalar in text.unicodeScalars {
            let units = scalar.utf16
            if buffer.count + units.count > 20 {
                result.append(buffer)
                buffer = []
            }
            buffer.append(contentsOf: units)
        }
        if !buffer.isEmpty { result.append(buffer) }
        return result
    }

    func paste(_ text: String, mode:PasteMode) {
        if mode == .direct { return typeDirectly(text) }
        precondition(Thread.isMainThread)
        guard !text.isEmpty, AXIsProcessTrusted() else { return }
        let board = NSPasteboard.general
        let originalCount = board.changeCount
        var saved = [NSPasteboardItem]()
        guard let items = board.pasteboardItems,
              let keyboard = CGEventSource(stateID: .privateState),
              let down = CGEvent(keyboardEventSource: keyboard, virtualKey: 9, keyDown: true),
              let up = CGEvent(keyboardEventSource: keyboard, virtualKey: 9, keyDown: false)
        else { return typeDirectly(text) }
        for item in items {
            let copy = NSPasteboardItem()
            guard !item.types.isEmpty else { return typeDirectly(text) }
            for type in item.types {
                guard let data = item.data(forType: type), copy.setData(data, forType: type)
                else { return typeDirectly(text) }
            }
            saved.append(copy)
        }
        guard board.changeCount == originalCount else { return typeDirectly(text) }
        _ = board.prepareForNewContents(with: .currentHostOnly)
        guard board.setString(text, forType: .string) else {
            if !saved.isEmpty { board.writeObjects(saved) }
            return typeDirectly(text)
        }
        let writtenCount = board.changeCount
        down.flags = mode == .plain ? [.maskCommand,.maskShift,.maskAlternate] : .maskCommand
        up.flags = down.flags
        down.post(tap: .cghidEventTap)
        up.post(tap: .cghidEventTap)
        DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(650)) {
            guard board.changeCount == writtenCount else { return }
            _ = board.prepareForNewContents(with: .currentHostOnly)
            if !saved.isEmpty { board.writeObjects(saved) }
        }
    }

    private func typeDirectly(_ text: String) {
        precondition(Thread.isMainThread)
        guard AXIsProcessTrusted(), let keyboard = CGEventSource(stateID: .privateState) else {
            NSSound.beep()
            return
        }
        let target = NSWorkspace.shared.frontmostApplication?.processIdentifier
        for (index, units) in Self.chunks(text).enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + .milliseconds(index * 12)) {
                guard NSWorkspace.shared.frontmostApplication?.processIdentifier == target else { return }
                for down in [true, false] {
                    guard let event = CGEvent(keyboardEventSource: keyboard, virtualKey: 0, keyDown: down) else { return }
                    event.flags = []
                    event.keyboardSetUnicodeString(stringLength: units.count, unicodeString: units)
                    event.post(tap: .cghidEventTap)
                }
            }
        }
    }

    deinit {
        monitor?.invalidate()
        if let tap { CFMachPortInvalidate(tap) }
    }
}
