import AppKit
import Carbon
import SwiftUI

struct SettingsView: View {
    @ObservedObject var state: AppState
    @State private var eventMonitor: Any?
    @State private var pendingModifierKeyCode: UInt16?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            headerSection
            Divider()
            toggleCard
            shortcutSection
            optionsSection

            if let message = state.statusMessage {
                VStack(alignment: .leading, spacing: 6) {
                    Text(message)
                        .font(.caption)
                        .foregroundColor(.orange)
                    if state.needsAccessibility {
                        HStack(spacing: 8) {
                            Button("ขอสิทธิ์ Accessibility") {
                                HotKeyManager.requestAccessibilityPermission()
                            }
                            .font(.caption)
                            Button("เปิดตั้งค่าระบบ") {
                                if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
                                    NSWorkspace.shared.open(url)
                                }
                            }
                            .font(.caption)
                        }
                    }
                }
            }

            Spacer(minLength: 0)

            HStack {
                Text("เวอร์ชัน 1.0 • เมนูบาร์แอป")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Button("ปิดแอป") {
                    NSApp.terminate(nil)
                }
            }
        }
        .padding(20)
        .frame(width: 430, height: 460)
        .onDisappear {
            stopRecording()
        }
    }

    private var headerSection: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(state.isTouchBarHidden ? Color.indigo.opacity(0.18) : Color.yellow.opacity(0.22))
                    .frame(width: 44, height: 44)
                Image(systemName: state.isTouchBarHidden ? "lightbulb.slash.fill" : "lightbulb.fill")
                    .font(.system(size: 20))
                    .foregroundColor(state.isTouchBarHidden ? .indigo : .orange)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("hidetouchbar")
                    .font(.title3.weight(.semibold))
                Text(state.isTouchBarHidden ? "สถานะ: ปิด Touch Bar อยู่" : "สถานะ: เปิด Touch Bar อยู่")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Circle()
                .fill(state.isTouchBarHidden ? Color.indigo : Color.green)
                .frame(width: 10, height: 10)
        }
    }

    private var toggleCard: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("ซ่อน / ปิดไฟ Touch Bar")
                    .font(.headline)
                Text("กดสวิตช์หรือใช้ปุ่มลัดเพื่อสลับได้ทันที")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Toggle(
                "",
                isOn: Binding(
                    get: { state.isTouchBarHidden },
                    set: { state.setTouchBarHidden($0) }
                )
            )
            .toggleStyle(.switch)
            .labelsHidden()
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color(NSColor.controlBackgroundColor))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }

    private var shortcutSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("ปุ่มลัดเปิด–ปิด Touch Bar")
                    .font(.headline)
                Spacer()
                Picker(
                    "",
                    selection: Binding(
                        get: { state.preferredTapCount },
                        set: { state.setTapCount($0) }
                    )
                ) {
                    Text("กด 2 ครั้ง").tag(2)
                    Text("กด 1 ครั้ง").tag(1)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .frame(width: 165)
            }

            HStack(spacing: 8) {
                Button {
                    if state.isRecordingShortcut {
                        stopRecording()
                    } else {
                        startRecording()
                    }
                } label: {
                    HStack {
                        Image(systemName: state.isRecordingShortcut ? "record.circle" : "keyboard")
                            .foregroundColor(state.isRecordingShortcut ? .red : .secondary)
                        Text(shortcutButtonTitle)
                            .font(.system(.body, design: .rounded).weight(.medium))
                            .foregroundColor(state.isRecordingShortcut ? .accentColor : .primary)
                        Spacer()
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(
                                state.isRecordingShortcut
                                    ? Color.accentColor.opacity(0.12)
                                    : Color(NSColor.textBackgroundColor)
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(
                                state.isRecordingShortcut
                                    ? Color.accentColor
                                    : Color.primary.opacity(0.15),
                                lineWidth: state.isRecordingShortcut ? 1.5 : 1
                            )
                    )
                }
                .buttonStyle(.plain)

                if state.isRecordingShortcut {
                    Button("ยกเลิก") {
                        stopRecording()
                    }
                } else {
                    Button("ล้าง") {
                        state.updateShortcut(nil)
                    }
                    .disabled(state.shortcut == nil)

                    Button("ค่าเริ่มต้น") {
                        state.updateShortcut(.defaultShortcut)
                    }
                }
            }

            Text(shortcutHelperText)
                .font(.caption)
                .foregroundColor(isSinglePrintableActive ? .orange : .secondary)
        }
    }

    private var optionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle(
                "ปิด Touch Bar อัตโนมัติเมื่อเครื่องตื่นจาก Sleep",
                isOn: Binding(
                    get: { state.autoHideOnWake },
                    set: { state.setAutoHideOnWake($0) }
                )
            )
            Toggle(
                "เปิด hidetouchbar อัตโนมัติเมื่อ Login",
                isOn: Binding(
                    get: { state.launchAtLogin },
                    set: { state.setLaunchAtLogin($0) }
                )
            )
        }
    }

    private var shortcutButtonTitle: String {
        if state.isRecordingShortcut {
            return "กดปุ่มใดก็ได้ที่ต้องการ..."
        }
        if let shortcut = state.shortcut {
            return shortcut.displayString
        }
        return "ยังไม่ได้ตั้งปุ่มลัด"
    }

    private var isSinglePrintableActive: Bool {
        !state.isRecordingShortcut && (state.shortcut?.isSinglePrintableKey == true)
    }

    private var shortcutHelperText: String {
        if state.isRecordingShortcut {
            return "กดปุ่มที่ต้องการ 1 ครั้งเพื่อบันทึก (เช่น Command, Option, Control, Shift, F1–F12 หรือปุ่มผสม)"
        }
        if isSinglePrintableActive {
            return "ตั้งเป็นปุ่มตัวอักษรเดี่ยว ปุ่มนี้จะถูกดักจับแทนการพิมพ์ปกติ"
        }
        if state.preferredTapCount == 2 {
            return "โหมดกด 2 ครั้ง: กดปุ่มเดิมซ้ำ 2 ครั้งติดกันภายใน 0.4 วินาทีเพื่อสลับเปิด–ปิด"
        }
        return "คลิกที่ช่องด้านบนเพื่อตั้งค่าได้ทุกปุ่ม ทั้งปุ่มเดี่ยวและปุ่มผสม"
    }

    private func startRecording() {
        stopRecording()
        pendingModifierKeyCode = nil
        state.setRecording(true)

        eventMonitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .flagsChanged]) { event in
            if event.type == .flagsChanged {
                let keyCode = event.keyCode

                // Caps Lock does not send a normal release transition; bind immediately.
                if keyCode == UInt16(kVK_CapsLock) {
                    let shortcut = HotKeyShortcut(
                        keyCode: UInt32(keyCode),
                        carbonModifiers: 0,
                        isModifierOnly: true,
                        tapCount: state.preferredTapCount
                    )
                    state.updateShortcut(shortcut)
                    stopRecording()
                    return nil
                }

                guard let flag = HotKeyShortcut.modifierFlag(for: keyCode) else {
                    return event
                }
                let isPressed = event.modifierFlags.contains(flag)
                let otherModifiers = event.modifierFlags
                    .intersection([.command, .option, .control, .shift, .function])
                    .subtracting(flag)

                if isPressed && otherModifiers.isEmpty {
                    pendingModifierKeyCode = keyCode
                } else if !isPressed && pendingModifierKeyCode == keyCode {
                    let shortcut = HotKeyShortcut(
                        keyCode: UInt32(keyCode),
                        carbonModifiers: 0,
                        isModifierOnly: true,
                        tapCount: state.preferredTapCount
                    )
                    state.updateShortcut(shortcut)
                    stopRecording()
                } else {
                    pendingModifierKeyCode = nil
                }
                return nil
            }

            // Regular keyDown: allow ANY key, with or without modifiers.
            pendingModifierKeyCode = nil
            let keyCode = event.keyCode
            if HotKeyShortcut.isModifierOnlyKey(keyCode) {
                return nil
            }

            let modifiers = event.modifierFlags.intersection([.command, .option, .control, .shift])
            let newShortcut = HotKeyShortcut(
                keyCode: UInt32(keyCode),
                carbonModifiers: HotKeyShortcut.carbonModifiers(from: modifiers),
                isModifierOnly: false,
                tapCount: state.preferredTapCount
            )
            state.updateShortcut(newShortcut)
            stopRecording()
            return nil
        }
    }

    private func stopRecording() {
        pendingModifierKeyCode = nil
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
            eventMonitor = nil
        }
        if state.isRecordingShortcut {
            state.setRecording(false)
        }
    }
}
