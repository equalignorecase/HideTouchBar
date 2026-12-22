import AppKit
import ApplicationServices
import Carbon

struct HotKeyShortcut: Equatable, Codable {
    var keyCode: UInt32
    var carbonModifiers: UInt32
    var isModifierOnly: Bool
    var tapCount: Int

    // Default: double-tap Left Command
    static let defaultShortcut = HotKeyShortcut(
        keyCode: UInt32(kVK_Command),
        carbonModifiers: 0,
        isModifierOnly: true,
        tapCount: 2
    )

    init(keyCode: UInt32, carbonModifiers: UInt32, isModifierOnly: Bool = false, tapCount: Int = 2) {
        self.keyCode = keyCode
        self.carbonModifiers = carbonModifiers
        self.isModifierOnly = isModifierOnly
        self.tapCount = max(1, min(2, tapCount))
    }

    // Backwards-compatible decoding for older saved preferences.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.keyCode = try container.decode(UInt32.self, forKey: .keyCode)
        self.carbonModifiers = try container.decode(UInt32.self, forKey: .carbonModifiers)
        self.isModifierOnly = try container.decodeIfPresent(Bool.self, forKey: .isModifierOnly) ?? false
        let decodedTaps = try container.decodeIfPresent(Int.self, forKey: .tapCount) ?? 2
        self.tapCount = max(1, min(2, decodedTaps))
    }

    var cocoaModifiers: NSEvent.ModifierFlags {
        var flags: NSEvent.ModifierFlags = []
        if (carbonModifiers & UInt32(controlKey)) != 0 { flags.insert(.control) }
        if (carbonModifiers & UInt32(optionKey)) != 0 { flags.insert(.option) }
        if (carbonModifiers & UInt32(shiftKey)) != 0 { flags.insert(.shift) }
        if (carbonModifiers & UInt32(cmdKey)) != 0 { flags.insert(.command) }
        return flags
    }

    var isSinglePrintableKey: Bool {
        !isModifierOnly && carbonModifiers == 0 && Self.printableKeyCodes.contains(keyCode)
    }

    var menuKeyEquivalent: String {
        guard !isModifierOnly, tapCount == 1, carbonModifiers != 0 else { return "" }
        return Self.keyEquivalentString(for: keyCode)
    }

    var displayString: String {
        let base: String
        if isModifierOnly {
            base = Self.keyDisplayName(for: keyCode)
        } else {
            var parts: [String] = []
            if (carbonModifiers & UInt32(controlKey)) != 0 { parts.append("⌃") }
            if (carbonModifiers & UInt32(optionKey)) != 0 { parts.append("⌥") }
            if (carbonModifiers & UInt32(shiftKey)) != 0 { parts.append("⇧") }
            if (carbonModifiers & UInt32(cmdKey)) != 0 { parts.append("⌘") }
            parts.append(Self.keyDisplayName(for: keyCode))
            base = parts.joined(separator: " ")
        }
        return tapCount == 2 ? "\(base) ×2" : base
    }

    static func carbonModifiers(from flags: NSEvent.ModifierFlags) -> UInt32 {
        var result: UInt32 = 0
        if flags.contains(.control) { result |= UInt32(controlKey) }
        if flags.contains(.option) { result |= UInt32(optionKey) }
        if flags.contains(.shift) { result |= UInt32(shiftKey) }
        if flags.contains(.command) { result |= UInt32(cmdKey) }
        return result
    }

    static func isModifierOnlyKey(_ keyCode: UInt16) -> Bool {
        modifierKeyCodes.contains(keyCode)
    }

    static func modifierFlag(for keyCode: UInt16) -> NSEvent.ModifierFlags? {
        switch Int(keyCode) {
        case kVK_Command, kVK_RightCommand: return .command
        case kVK_Shift, kVK_RightShift: return .shift
        case kVK_Option, kVK_RightOption: return .option
        case kVK_Control, kVK_RightControl: return .control
        case kVK_CapsLock: return .capsLock
        case kVK_Function: return .function
        default: return nil
        }
    }

    private static let modifierKeyCodes: Set<UInt16> = [
        UInt16(kVK_Command), UInt16(kVK_RightCommand),
        UInt16(kVK_Shift), UInt16(kVK_RightShift),
        UInt16(kVK_Option), UInt16(kVK_RightOption),
        UInt16(kVK_Control), UInt16(kVK_RightControl),
        UInt16(kVK_CapsLock), UInt16(kVK_Function),
    ]

    private static let printableKeyCodes: Set<UInt32> = [
        UInt32(kVK_ANSI_A), UInt32(kVK_ANSI_B), UInt32(kVK_ANSI_C), UInt32(kVK_ANSI_D),
        UInt32(kVK_ANSI_E), UInt32(kVK_ANSI_F), UInt32(kVK_ANSI_G), UInt32(kVK_ANSI_H),
        UInt32(kVK_ANSI_I), UInt32(kVK_ANSI_J), UInt32(kVK_ANSI_K), UInt32(kVK_ANSI_L),
        UInt32(kVK_ANSI_M), UInt32(kVK_ANSI_N), UInt32(kVK_ANSI_O), UInt32(kVK_ANSI_P),
        UInt32(kVK_ANSI_Q), UInt32(kVK_ANSI_R), UInt32(kVK_ANSI_S), UInt32(kVK_ANSI_T),
        UInt32(kVK_ANSI_U), UInt32(kVK_ANSI_V), UInt32(kVK_ANSI_W), UInt32(kVK_ANSI_X),
        UInt32(kVK_ANSI_Y), UInt32(kVK_ANSI_Z),
        UInt32(kVK_ANSI_0), UInt32(kVK_ANSI_1), UInt32(kVK_ANSI_2), UInt32(kVK_ANSI_3),
        UInt32(kVK_ANSI_4), UInt32(kVK_ANSI_5), UInt32(kVK_ANSI_6), UInt32(kVK_ANSI_7),
        UInt32(kVK_ANSI_8), UInt32(kVK_ANSI_9),
        UInt32(kVK_ANSI_Minus), UInt32(kVK_ANSI_Equal),
        UInt32(kVK_ANSI_LeftBracket), UInt32(kVK_ANSI_RightBracket),
        UInt32(kVK_ANSI_Backslash), UInt32(kVK_ANSI_Semicolon), UInt32(kVK_ANSI_Quote),
        UInt32(kVK_ANSI_Comma), UInt32(kVK_ANSI_Period), UInt32(kVK_ANSI_Slash),
        UInt32(kVK_ANSI_Grave), UInt32(kVK_Space), UInt32(kVK_Return), UInt32(kVK_Tab),
        UInt32(kVK_Delete), UInt32(kVK_ForwardDelete),
    ]

    private static let keyNames: [UInt32: String] = [
        UInt32(kVK_ANSI_A): "A", UInt32(kVK_ANSI_B): "B", UInt32(kVK_ANSI_C): "C",
        UInt32(kVK_ANSI_D): "D", UInt32(kVK_ANSI_E): "E", UInt32(kVK_ANSI_F): "F",
        UInt32(kVK_ANSI_G): "G", UInt32(kVK_ANSI_H): "H", UInt32(kVK_ANSI_I): "I",
        UInt32(kVK_ANSI_J): "J", UInt32(kVK_ANSI_K): "K", UInt32(kVK_ANSI_L): "L",
        UInt32(kVK_ANSI_M): "M", UInt32(kVK_ANSI_N): "N", UInt32(kVK_ANSI_O): "O",
        UInt32(kVK_ANSI_P): "P", UInt32(kVK_ANSI_Q): "Q", UInt32(kVK_ANSI_R): "R",
        UInt32(kVK_ANSI_S): "S", UInt32(kVK_ANSI_T): "T", UInt32(kVK_ANSI_U): "U",
        UInt32(kVK_ANSI_V): "V", UInt32(kVK_ANSI_W): "W", UInt32(kVK_ANSI_X): "X",
        UInt32(kVK_ANSI_Y): "Y", UInt32(kVK_ANSI_Z): "Z",
        UInt32(kVK_ANSI_0): "0", UInt32(kVK_ANSI_1): "1", UInt32(kVK_ANSI_2): "2",
        UInt32(kVK_ANSI_3): "3", UInt32(kVK_ANSI_4): "4", UInt32(kVK_ANSI_5): "5",
        UInt32(kVK_ANSI_6): "6", UInt32(kVK_ANSI_7): "7", UInt32(kVK_ANSI_8): "8",
        UInt32(kVK_ANSI_9): "9",
        UInt32(kVK_ANSI_Minus): "-", UInt32(kVK_ANSI_Equal): "=",
        UInt32(kVK_ANSI_LeftBracket): "[", UInt32(kVK_ANSI_RightBracket): "]",
        UInt32(kVK_ANSI_Backslash): "\\", UInt32(kVK_ANSI_Semicolon): ";",
        UInt32(kVK_ANSI_Quote): "'", UInt32(kVK_ANSI_Comma): ",",
        UInt32(kVK_ANSI_Period): ".", UInt32(kVK_ANSI_Slash): "/",
        UInt32(kVK_ANSI_Grave): "`", UInt32(kVK_ISO_Section): "§",
        UInt32(kVK_Space): "Space", UInt32(kVK_Return): "↩", UInt32(kVK_Tab): "⇥",
        UInt32(kVK_Delete): "⌫", UInt32(kVK_ForwardDelete): "⌦",
        UInt32(kVK_Escape): "Esc", UInt32(kVK_Help): "Help",
        UInt32(kVK_LeftArrow): "←", UInt32(kVK_RightArrow): "→",
        UInt32(kVK_UpArrow): "↑", UInt32(kVK_DownArrow): "↓",
        UInt32(kVK_Home): "Home", UInt32(kVK_End): "End",
        UInt32(kVK_PageUp): "PgUp", UInt32(kVK_PageDown): "PgDn",
        UInt32(kVK_ANSI_Keypad0): "Num 0", UInt32(kVK_ANSI_Keypad1): "Num 1",
        UInt32(kVK_ANSI_Keypad2): "Num 2", UInt32(kVK_ANSI_Keypad3): "Num 3",
        UInt32(kVK_ANSI_Keypad4): "Num 4", UInt32(kVK_ANSI_Keypad5): "Num 5",
        UInt32(kVK_ANSI_Keypad6): "Num 6", UInt32(kVK_ANSI_Keypad7): "Num 7",
        UInt32(kVK_ANSI_Keypad8): "Num 8", UInt32(kVK_ANSI_Keypad9): "Num 9",
        UInt32(kVK_ANSI_KeypadDecimal): "Num .", UInt32(kVK_ANSI_KeypadMultiply): "Num *",
        UInt32(kVK_ANSI_KeypadPlus): "Num +", UInt32(kVK_ANSI_KeypadClear): "Num Clear",
        UInt32(kVK_ANSI_KeypadDivide): "Num /", UInt32(kVK_ANSI_KeypadEnter): "Num ↩",
        UInt32(kVK_ANSI_KeypadMinus): "Num -", UInt32(kVK_ANSI_KeypadEquals): "Num =",
        UInt32(kVK_F1): "F1", UInt32(kVK_F2): "F2", UInt32(kVK_F3): "F3",
        UInt32(kVK_F4): "F4", UInt32(kVK_F5): "F5", UInt32(kVK_F6): "F6",
        UInt32(kVK_F7): "F7", UInt32(kVK_F8): "F8", UInt32(kVK_F9): "F9",
        UInt32(kVK_F10): "F10", UInt32(kVK_F11): "F11", UInt32(kVK_F12): "F12",
        UInt32(kVK_F13): "F13", UInt32(kVK_F14): "F14", UInt32(kVK_F15): "F15",
        UInt32(kVK_F16): "F16", UInt32(kVK_F17): "F17", UInt32(kVK_F18): "F18",
        UInt32(kVK_F19): "F19", UInt32(kVK_F20): "F20",
        UInt32(kVK_Command): "Left ⌘", UInt32(kVK_RightCommand): "Right ⌘",
        UInt32(kVK_Shift): "Left ⇧", UInt32(kVK_RightShift): "Right ⇧",
        UInt32(kVK_Option): "Left ⌥", UInt32(kVK_RightOption): "Right ⌥",
        UInt32(kVK_Control): "Left ⌃", UInt32(kVK_RightControl): "Right ⌃",
        UInt32(kVK_CapsLock): "Caps Lock", UInt32(kVK_Function): "Fn",
    ]

    static func keyDisplayName(for keyCode: UInt32) -> String {
        keyNames[keyCode] ?? "Key(\(keyCode))"
    }

    private static func keyEquivalentString(for keyCode: UInt32) -> String {
        if let name = keyNames[keyCode], name.count == 1 {
            return name.lowercased()
        }
        if keyCode == UInt32(kVK_Space) {
            return " "
        }
        return ""
    }
}

enum HotKeyRegistrationResult {
    case registered
    case needsAccessibility
    case conflict
}

final class HotKeyManager {
    private static let hotKeySignature: OSType = 0x4854_4252 // 'HTBR'
    private static let hotKeyIDValue: UInt32 = 1
    private static let doubleTapWindow: TimeInterval = 0.4

    private var eventHandlerRef: EventHandlerRef?
    private var hotKeyRef: EventHotKeyRef?
    private var activeTapCount = 1
    private var lastCarbonPressTime: TimeInterval?

    // Used when the user binds a bare modifier key (e.g. Left Command, Right Option, Fn, Caps Lock).
    private var globalModifierMonitor: Any?
    private var localModifierMonitor: Any?
    private var watchedModifierKeyCode: UInt16?
    private var modifierKeyDown = false
    private var lastModifierTapReleaseTime: TimeInterval?

    private let onTrigger: () -> Void

    init(onTrigger: @escaping () -> Void) {
        self.onTrigger = onTrigger
        installHandler()
    }

    deinit {
        unregister()
        if let handler = eventHandlerRef {
            RemoveEventHandler(handler)
        }
    }

    static func requestAccessibilityPermission() {
        let key = kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String
        let options = [key: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }

    private func installHandler() {
        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )
        let userData = Unmanaged.passUnretained(self).toOpaque()
        let callback: EventHandlerUPP = { _, event, userData in
            guard let event = event, let userData = userData else {
                return OSStatus(eventNotHandledErr)
            }
            var hotKeyID = EventHotKeyID()
            let status = GetEventParameter(
                event,
                EventParamName(kEventParamDirectObject),
                EventParamType(typeEventHotKeyID),
                nil,
                MemoryLayout<EventHotKeyID>.size,
                nil,
                &hotKeyID
            )
            guard status == noErr,
                  hotKeyID.signature == HotKeyManager.hotKeySignature,
                  hotKeyID.id == HotKeyManager.hotKeyIDValue else {
                return OSStatus(eventNotHandledErr)
            }
            let manager = Unmanaged<HotKeyManager>.fromOpaque(userData).takeUnretainedValue()
            DispatchQueue.main.async {
                manager.handleCarbonHotKeyPress()
            }
            return noErr
        }

        InstallEventHandler(
            GetApplicationEventTarget(),
            callback,
            1,
            &eventType,
            userData,
            &eventHandlerRef
        )
    }

    private func handleCarbonHotKeyPress() {
        if activeTapCount <= 1 {
            onTrigger()
            return
        }
        let now = ProcessInfo.processInfo.systemUptime
        if let last = lastCarbonPressTime, now - last <= Self.doubleTapWindow {
            lastCarbonPressTime = nil
            onTrigger()
        } else {
            lastCarbonPressTime = now
        }
    }

    @discardableResult
    func register(_ shortcut: HotKeyShortcut?) -> HotKeyRegistrationResult {
        unregister()
        guard let shortcut = shortcut else { return .registered }

        activeTapCount = shortcut.tapCount

        if shortcut.isModifierOnly {
            return registerModifierTap(keyCode: UInt16(shortcut.keyCode))
        }

        let hotKeyID = EventHotKeyID(
            signature: Self.hotKeySignature,
            id: Self.hotKeyIDValue
        )
        let status = RegisterEventHotKey(
            shortcut.keyCode,
            shortcut.carbonModifiers,
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )
        return status == noErr ? .registered : .conflict
    }

    func unregister() {
        if let ref = hotKeyRef {
            UnregisterEventHotKey(ref)
            hotKeyRef = nil
        }
        if let monitor = globalModifierMonitor {
            NSEvent.removeMonitor(monitor)
            globalModifierMonitor = nil
        }
        if let monitor = localModifierMonitor {
            NSEvent.removeMonitor(monitor)
            localModifierMonitor = nil
        }
        watchedModifierKeyCode = nil
        modifierKeyDown = false
        lastCarbonPressTime = nil
        lastModifierTapReleaseTime = nil
    }

    private func registerModifierTap(keyCode: UInt16) -> HotKeyRegistrationResult {
        watchedModifierKeyCode = keyCode
        modifierKeyDown = false
        lastModifierTapReleaseTime = nil

        globalModifierMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.flagsChanged, .keyDown]) { [weak self] event in
            self?.handleModifierMonitorEvent(event)
        }
        localModifierMonitor = NSEvent.addLocalMonitorForEvents(matching: [.flagsChanged, .keyDown]) { [weak self] event in
            self?.handleModifierMonitorEvent(event)
            return event
        }

        return AXIsProcessTrusted() ? .registered : .needsAccessibility
    }

    private func handleModifierMonitorEvent(_ event: NSEvent) {
        guard let targetKeyCode = watchedModifierKeyCode else { return }

        if event.type == .keyDown {
            // Another key was pressed (e.g. Cmd+C), so cancel any pending bare modifier tap.
            modifierKeyDown = false
            lastModifierTapReleaseTime = nil
            return
        }

        guard event.type == .flagsChanged, event.keyCode == targetKeyCode else {
            if event.type == .flagsChanged {
                modifierKeyDown = false
                lastModifierTapReleaseTime = nil
            }
            return
        }

        let now = ProcessInfo.processInfo.systemUptime

        // Caps Lock toggles state on each press rather than sending a press/release pair.
        if targetKeyCode == UInt16(kVK_CapsLock) {
            completeModifierTap(at: now)
            return
        }

        guard let flag = HotKeyShortcut.modifierFlag(for: targetKeyCode) else { return }
        let isPressed = event.modifierFlags.contains(flag)
        let otherModifiers = event.modifierFlags
            .intersection([.command, .option, .control, .shift, .function])
            .subtracting(flag)

        if isPressed && otherModifiers.isEmpty {
            if let last = lastModifierTapReleaseTime, now - last > Self.doubleTapWindow {
                lastModifierTapReleaseTime = nil
            }
            modifierKeyDown = true
        } else if !isPressed && modifierKeyDown {
            modifierKeyDown = false
            completeModifierTap(at: now)
        } else {
            modifierKeyDown = false
            lastModifierTapReleaseTime = nil
        }
    }

    private func completeModifierTap(at now: TimeInterval) {
        if activeTapCount <= 1 {
            DispatchQueue.main.async { [weak self] in
                self?.onTrigger()
            }
            return
        }
        if let last = lastModifierTapReleaseTime, now - last <= Self.doubleTapWindow {
            lastModifierTapReleaseTime = nil
            DispatchQueue.main.async { [weak self] in
                self?.onTrigger()
            }
        } else {
            lastModifierTapReleaseTime = now
        }
    }
}
