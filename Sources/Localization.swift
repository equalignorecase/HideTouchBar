import Foundation

enum AppLanguage: String, CaseIterable {
    case thai = "th"
    case english = "en"

    /// Name shown in the language picker, always in the language itself.
    var nativeName: String {
        switch self {
        case .thai: return "ไทย"
        case .english: return "English"
        }
    }

    func text(_ thai: String, _ english: String) -> String {
        switch self {
        case .thai: return thai
        case .english: return english
        }
    }
}

/// Kept as a case instead of a string so a visible message follows a language change.
enum StatusMessage: Equatable {
    case accessibilityRequired
    case shortcutConflict
    case unsupportedMac
    case touchBarRefused
    case loginItemFailed(String)
    case loginItemNeedsApproval

    func text(in language: AppLanguage) -> String {
        switch self {
        case .accessibilityRequired:
            return language.text(
                "ปุ่ม Modifier เดี่ยวต้องอนุญาต Accessibility เพื่อให้ทำงานในทุกแอป",
                "A modifier key on its own needs Accessibility permission to work in every app"
            )
        case .shortcutConflict:
            return language.text(
                "ปุ่มลัดนี้ถูกแอปอื่นใช้งานอยู่ ลองเลือกปุ่มอื่น",
                "Another app is using this shortcut. Try a different key"
            )
        case .unsupportedMac:
            return language.text(
                "เครื่องนี้ไม่รองรับ DFRBrightness / DFRFoundation",
                "This Mac does not support DFRBrightness / DFRFoundation"
            )
        case .touchBarRefused:
            return language.text(
                "ระบบปฏิเสธคำสั่งเปลี่ยนสถานะ Touch Bar",
                "macOS refused to change the Touch Bar state"
            )
        case .loginItemFailed(let reason):
            return language.text(
                "ไม่สามารถเปลี่ยนการเปิดอัตโนมัติเมื่อ Login ได้: \(reason)",
                "Could not change opening at login: \(reason)"
            )
        case .loginItemNeedsApproval:
            return language.text(
                "เปิดสวิตช์ hidetouchbar ใน System Settings > General > Login Items",
                "Turn on hidetouchbar in System Settings > General > Login Items"
            )
        }
    }
}
