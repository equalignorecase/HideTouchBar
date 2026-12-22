import Foundation
import ObjectiveC

// Based on gbili/touchbar-off (MIT License).
// Uses macOS private frameworks DFRBrightness and DFRFoundation to control
// the MacBook Pro Touch Bar panel and observe status changes.
enum TouchBarController {
    private static let brightnessHandle: UnsafeMutableRawPointer? = loadFramework("DFRBrightness")
    private static let foundationHandle: UnsafeMutableRawPointer? = loadFramework("DFRFoundation")

    // Bit of DFRGetStatus() that is set while the panel is dark (0x1 lit, 0x5 dark).
    private static let panelDarkBit = 0x4

    private static func loadFramework(_ framework: String) -> UnsafeMutableRawPointer? {
        dlopen("/System/Library/PrivateFrameworks/\(framework).framework/\(framework)", RTLD_NOW)
    }

    private static func foundationFunction<T>(_ name: String, as type: T.Type) -> T? {
        guard let handle = foundationHandle, let address = dlsym(handle, name) else {
            return nil
        }
        return unsafeBitCast(address, to: type)
    }

    static var isSupported: Bool {
        brightnessHandle != nil && foundationHandle != nil
    }

    static var isLit: Bool {
        guard let getStatus = foundationFunction("DFRGetStatus", as: (@convention(c) () -> Int).self) else {
            return false
        }
        return (getStatus() & panelDarkBit) == 0
    }

    // Registers a callback invoked on a DFRFoundation queue whenever the Touch Bar status changes.
    static func onStatusChange(_ handler: @escaping @Sendable @convention(block) (Int) -> Void) {
        typealias Register = @convention(c) (@Sendable @convention(block) (Int) -> Void) -> Void
        guard let register = foundationFunction("DFRRegisterStatusChangeCallback", as: Register.self) else {
            return
        }
        register(handler)
    }

    @discardableResult
    static func set(on: Bool) -> Bool {
        guard brightnessHandle != nil,
              let clientClass = NSClassFromString("DFRBrightnessClient") as? NSObject.Type else {
            return false
        }
        // A new client per call avoids stale cached state after the system relights the panel.
        let client = clientClass.init()
        let selector = NSSelectorFromString(on ? "turnOn" : "turnOff")
        guard client.responds(to: selector) else {
            return false
        }
        typealias Call = @convention(c) (AnyObject, Selector) -> Bool
        return unsafeBitCast(client.method(for: selector), to: Call.self)(client, selector)
    }
}
