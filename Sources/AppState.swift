import Combine
import Foundation

final class AppState: ObservableObject {
    private enum Keys {
        static let shortcutData = "toggleShortcutData"
        static let shortcutDisabled = "toggleShortcutDisabled"
        static let autoHideOnWake = "autoHideOnWake"
        static let keepOff = "keepOff"
        static let preferredTapCount = "preferredTapCount"
    }

    static let launchAgentLabel = "com.local.hidetouchbar"

    @Published var isTouchBarHidden: Bool
    @Published var shortcut: HotKeyShortcut?
    @Published var preferredTapCount: Int
    @Published var autoHideOnWake: Bool
    @Published var launchAtLogin: Bool
    @Published var isRecordingShortcut: Bool = false
    @Published var needsAccessibility: Bool = false
    @Published var statusMessage: String?

    var onShortcutChanged: ((HotKeyShortcut?) -> Void)?
    var onToggleRequested: ((Bool) -> Void)?
    var onRecordingChanged: ((Bool) -> Void)?

    private let defaults = UserDefaults.standard

    init() {
        if defaults.object(forKey: Keys.autoHideOnWake) == nil {
            self.autoHideOnWake = true
        } else {
            self.autoHideOnWake = defaults.bool(forKey: Keys.autoHideOnWake)
        }

        if defaults.object(forKey: Keys.keepOff) == nil {
            self.isTouchBarHidden = true
        } else {
            self.isTouchBarHidden = defaults.bool(forKey: Keys.keepOff)
        }

        let savedTapCount = defaults.integer(forKey: Keys.preferredTapCount)
        self.preferredTapCount = (savedTapCount == 1 || savedTapCount == 2) ? savedTapCount : 2

        if defaults.bool(forKey: Keys.shortcutDisabled) {
            self.shortcut = nil
        } else if let data = defaults.data(forKey: Keys.shortcutData),
                  let saved = try? JSONDecoder().decode(HotKeyShortcut.self, from: data) {
            self.shortcut = saved
            self.preferredTapCount = saved.tapCount
        } else {
            self.shortcut = .defaultShortcut
            self.preferredTapCount = HotKeyShortcut.defaultShortcut.tapCount
        }

        self.launchAtLogin = Self.isLaunchAgentInstalled()
    }

    func setTouchBarHidden(_ hidden: Bool) {
        isTouchBarHidden = hidden
        defaults.set(hidden, forKey: Keys.keepOff)
        onToggleRequested?(hidden)
    }

    func toggleTouchBar() {
        setTouchBarHidden(!isTouchBarHidden)
    }

    func setTapCount(_ count: Int) {
        let clamped = max(1, min(2, count))
        preferredTapCount = clamped
        defaults.set(clamped, forKey: Keys.preferredTapCount)
        if var current = shortcut {
            current.tapCount = clamped
            updateShortcut(current)
        }
    }

    func updateShortcut(_ newShortcut: HotKeyShortcut?) {
        shortcut = newShortcut
        if let newShortcut = newShortcut,
           let data = try? JSONEncoder().encode(newShortcut) {
            preferredTapCount = newShortcut.tapCount
            defaults.set(newShortcut.tapCount, forKey: Keys.preferredTapCount)
            defaults.set(data, forKey: Keys.shortcutData)
            defaults.set(false, forKey: Keys.shortcutDisabled)
        } else {
            defaults.removeObject(forKey: Keys.shortcutData)
            defaults.set(true, forKey: Keys.shortcutDisabled)
        }
        onShortcutChanged?(newShortcut)
    }

    func setAutoHideOnWake(_ enabled: Bool) {
        autoHideOnWake = enabled
        defaults.set(enabled, forKey: Keys.autoHideOnWake)
    }

    func setRecording(_ recording: Bool) {
        isRecordingShortcut = recording
        onRecordingChanged?(recording)
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        let agentURL = Self.launchAgentURL
        if enabled {
            let executablePath = Bundle.main.executablePath
                ?? "\(NSHomeDirectory())/Applications/hidetouchbar.app/Contents/MacOS/hidetouchbar"
            let plist: [String: Any] = [
                "Label": Self.launchAgentLabel,
                "ProgramArguments": [executablePath, "--background"],
                "RunAtLoad": true,
                "LimitLoadToSessionType": "Aqua",
                "ProcessType": "Interactive",
            ]
            do {
                try FileManager.default.createDirectory(
                    at: agentURL.deletingLastPathComponent(),
                    withIntermediateDirectories: true
                )
                let data = try PropertyListSerialization.data(
                    fromPropertyList: plist,
                    format: .xml,
                    options: 0
                )
                try data.write(to: agentURL, options: .atomic)
                launchAtLogin = true
                statusMessage = nil
            } catch {
                launchAtLogin = Self.isLaunchAgentInstalled()
                statusMessage = "ไม่สามารถบันทึก LaunchAgent ได้: \(error.localizedDescription)"
            }
        } else {
            do {
                if FileManager.default.fileExists(atPath: agentURL.path) {
                    try FileManager.default.removeItem(at: agentURL)
                }
                launchAtLogin = false
                statusMessage = nil
            } catch {
                launchAtLogin = Self.isLaunchAgentInstalled()
                statusMessage = "ไม่สามารถลบ LaunchAgent ได้: \(error.localizedDescription)"
            }
        }
    }

    private static var launchAgentURL: URL {
        URL(fileURLWithPath: NSHomeDirectory())
            .appendingPathComponent("Library/LaunchAgents/\(launchAgentLabel).plist")
    }

    private static func isLaunchAgentInstalled() -> Bool {
        FileManager.default.fileExists(atPath: launchAgentURL.path)
    }
}
