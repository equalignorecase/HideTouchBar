import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate, @unchecked Sendable {
    private let state = AppState()
    private var statusItem: NSStatusItem!
    private var hotKeyManager: HotKeyManager!
    private var settingsWindow: NSWindow?

    private let statusMenuItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private let toggleMenuItem = NSMenuItem(title: "", action: #selector(toggleTouchBarAction), keyEquivalent: "")
    private let settingsMenuItem = NSMenuItem(title: "", action: #selector(openSettingsAction), keyEquivalent: ",")
    private let quitMenuItem = NSMenuItem(title: "", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")

    private let openWindowOnLaunch: Bool

    init(openWindowOnLaunch: Bool) {
        self.openWindowOnLaunch = openWindowOnLaunch
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStateBindings()
        setupStatusBar()
        setupHotKey()
        setupTouchBarObservers()

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appDidBecomeActive),
            name: NSApplication.didBecomeActiveNotification,
            object: nil
        )

        applyTouchBarState(hidden: state.isTouchBarHidden)
        refreshMenuAndIcon()

        if openWindowOnLaunch && !LoginItem.launchedAtLogin {
            showSettingsWindow()
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showSettingsWindow()
        return true
    }

    @objc private func appDidBecomeActive() {
        state.refreshLaunchAtLogin()
        // Re-check Accessibility trust when returning from System Settings.
        if state.needsAccessibility && !state.isRecordingShortcut {
            applyHotKeyRegistration(state.shortcut)
        }
    }

    private func setupStateBindings() {
        state.onToggleRequested = { [weak self] hidden in
            self?.applyTouchBarState(hidden: hidden)
            self?.refreshMenuAndIcon()
        }
        state.onShortcutChanged = { [weak self] shortcut in
            guard let self = self else { return }
            self.applyHotKeyRegistration(shortcut)
            self.refreshMenuAndIcon()
        }
        state.onRecordingChanged = { [weak self] recording in
            guard let self = self else { return }
            if recording {
                self.hotKeyManager.unregister()
            } else {
                self.applyHotKeyRegistration(self.state.shortcut)
            }
        }
        state.onLanguageChanged = { [weak self] in
            self?.refreshMenuAndIcon()
        }
    }

    private func setupStatusBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        let menu = NSMenu()
        statusMenuItem.isEnabled = false
        menu.addItem(statusMenuItem)
        menu.addItem(.separator())

        toggleMenuItem.target = self
        menu.addItem(toggleMenuItem)

        settingsMenuItem.target = self
        menu.addItem(settingsMenuItem)

        menu.addItem(.separator())

        menu.addItem(quitMenuItem)

        statusItem.menu = menu
    }

    private func setupHotKey() {
        hotKeyManager = HotKeyManager { [weak self] in
            self?.state.toggleTouchBar()
        }
        applyHotKeyRegistration(state.shortcut)
    }

    private func applyHotKeyRegistration(_ shortcut: HotKeyShortcut?) {
        let result = hotKeyManager.register(shortcut)
        switch result {
        case .registered:
            state.needsAccessibility = false
            state.statusMessage = nil
        case .needsAccessibility:
            state.needsAccessibility = true
            state.statusMessage = .accessibilityRequired
        case .conflict:
            state.needsAccessibility = false
            state.statusMessage = .shortcutConflict
        }
    }

    private func setupTouchBarObservers() {
        TouchBarController.onStatusChange { [weak self] _ in
            DispatchQueue.main.async {
                self?.darkenIfNeeded()
            }
        }
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(systemDidWake),
            name: NSWorkspace.didWakeNotification,
            object: nil
        )
    }

    private func darkenIfNeeded() {
        if state.isTouchBarHidden && TouchBarController.isLit {
            applyTouchBarState(hidden: true)
        }
    }

    @objc private func systemDidWake() {
        if state.autoHideOnWake {
            state.setTouchBarHidden(true)
        }
    }

    @objc private func toggleTouchBarAction() {
        state.toggleTouchBar()
    }

    @objc private func openSettingsAction() {
        showSettingsWindow()
    }

    private func applyTouchBarState(hidden: Bool) {
        guard TouchBarController.isSupported else {
            state.statusMessage = .unsupportedMac
            return
        }
        if !TouchBarController.set(on: !hidden) {
            state.statusMessage = .touchBarRefused
        } else if state.statusMessage == .touchBarRefused {
            state.statusMessage = nil
        }
    }

    private func refreshMenuAndIcon() {
        let language = state.language
        if let button = statusItem.button {
            let symbolName = state.isTouchBarHidden ? "lightbulb.slash" : "lightbulb"
            let description = state.isTouchBarHidden
                ? language.text("Touch Bar ปิดอยู่", "Touch Bar is off")
                : language.text("Touch Bar เปิดอยู่", "Touch Bar is on")
            if let image = NSImage(systemSymbolName: symbolName, accessibilityDescription: description) {
                image.isTemplate = true
                button.image = image
            }
            let shortcutText = state.shortcut.map { " (\($0.displayString))" } ?? ""
            button.toolTip = "hidetouchbar — \(description)\(shortcutText)"
        }

        statusMenuItem.title = state.isTouchBarHidden
            ? language.text("สถานะ: ปิด Touch Bar อยู่", "Status: Touch Bar is off")
            : language.text("สถานะ: เปิด Touch Bar อยู่", "Status: Touch Bar is on")
        settingsMenuItem.title = language.text("ตั้งค่าและกำหนดปุ่มลัด...", "Settings and Shortcut...")
        quitMenuItem.title = language.text("ออก (Quit)", "Quit")

        let baseTitle = state.isTouchBarHidden
            ? language.text("เปิด Touch Bar", "Turn On Touch Bar")
            : language.text("ปิด Touch Bar", "Turn Off Touch Bar")

        if let shortcut = state.shortcut {
            if !shortcut.menuKeyEquivalent.isEmpty {
                toggleMenuItem.title = baseTitle
                toggleMenuItem.keyEquivalent = shortcut.menuKeyEquivalent
                toggleMenuItem.keyEquivalentModifierMask = shortcut.cocoaModifiers
            } else {
                toggleMenuItem.title = "\(baseTitle) (\(shortcut.displayString))"
                toggleMenuItem.keyEquivalent = ""
                toggleMenuItem.keyEquivalentModifierMask = []
            }
        } else {
            toggleMenuItem.title = baseTitle
            toggleMenuItem.keyEquivalent = ""
            toggleMenuItem.keyEquivalentModifierMask = []
        }
    }

    func showSettingsWindow() {
        if settingsWindow == nil {
            let hosting = NSHostingController(rootView: SettingsView(state: state))
            let window = NSWindow(contentViewController: hosting)
            window.title = "hidetouchbar"
            window.styleMask = [.titled, .closable, .miniaturizable]
            window.isReleasedWhenClosed = false
            // Open on the Space in use, including over a full-screen app, instead of
            // switching back to the Space where the window was first shown.
            window.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
            window.center()
            settingsWindow = window
        }

        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.makeKeyAndOrderFront(nil)
    }
}
