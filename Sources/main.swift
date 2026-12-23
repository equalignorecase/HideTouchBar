import AppKit

let args = Array(CommandLine.arguments.dropFirst())

// CLI mode: hidetouchbar off | on | toggle
if let first = args.first, ["off", "on", "toggle"].contains(first) {
    let turnOn: Bool
    switch first {
    case "on":
        turnOn = true
    case "off":
        turnOn = false
    default:
        turnOn = !TouchBarController.isLit
    }
    guard TouchBarController.set(on: turnOn) else {
        FileHandle.standardError.write(Data("DFRBrightnessClient refused the request\n".utf8))
        exit(1)
    }
    exit(0)
}

// CLI mode: hidetouchbar login on | off | status
if args.first == "login" {
    do {
        switch args.dropFirst().first {
        case "on": try LoginItem.set(enabled: true)
        case "off": try LoginItem.set(enabled: false)
        case "status": break
        default:
            FileHandle.standardError.write(Data("usage: hidetouchbar login [on|off|status]\n".utf8))
            exit(64)
        }
    } catch {
        FileHandle.standardError.write(Data("login item: \(error.localizedDescription)\n".utf8))
        exit(1)
    }
    if LoginItem.needsApproval {
        print("login: needs approval in System Settings > General > Login Items")
        exit(args[1] == "on" ? 1 : 0)
    }
    print("login: \(LoginItem.isEnabled ? "on" : "off")")
    exit(0)
}

if let first = args.first, first != "--background", first != "--settings" {
    FileHandle.standardError.write(Data("usage: hidetouchbar [off|on|toggle|login|--settings|--background]\n".utf8))
    exit(64)
}

let openWindowOnLaunch = !args.contains("--background")
let app = NSApplication.shared
let delegate = AppDelegate(openWindowOnLaunch: openWindowOnLaunch)
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
