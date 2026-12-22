# hidetouchbar

แอป Menu Bar สำหรับเปิดและปิด MacBook Pro Touch Bar บน macOS มาพร้อมหน้าต่างตั้งค่า (UI) และระบบกำหนดปุ่มลัดแบบ Global Shortcut ที่รองรับทุกปุ่มรวมถึงปุ่มเดี่ยว

พัฒนาต่อยอดจาก [gbili/touchbar-off](https://github.com/gbili/touchbar-off) ภายใต้สัญญาอนุญาต MIT License

## ฟีเจอร์หลัก

- **หน้าต่างตั้งค่า UI:** ดูสถานะปัจจุบันและกดสวิตช์เปิดหรือปิด Touch Bar ได้ทันที
- **กำหนดปุ่มลัดได้ทุกปุ่ม:** รองรับทั้งปุ่มเดี่ยว (เช่น `` ` ``, `F1-F20`, `Space`, `Esc`, `Delete`, ตัวอักษร, ตัวเลข, Numpad รวมถึงปุ่ม Modifier เดี่ยวอย่าง `Right Option`, `Right Command`, `Fn`, `Caps Lock`) และปุ่มผสม (`Command`, `Option`, `Control`, `Shift` ร่วมกับปุ่มอื่น) ค่าเริ่มต้นคือ `Control + Option + T`
- **ปิด Touch Bar อัตโนมัติ:** คอยสั่งดับหน้าจอ Touch Bar กลับทันทีเมื่อมีเหตุการณ์ปลุกหน้าจอ เช่น หลัง Login หรือตื่นจาก Sleep (สามารถเปิดหรือปิดตัวเลือกนี้ได้ในหน้าตั้งค่า)
- **เปิดอัตโนมัติเมื่อ Login:** จัดการ LaunchAgent จากสวิตช์ในหน้า UI ได้โดยตรง
- **รองรับการใช้งานผ่าน Terminal (CLI):** สั่ง `off`, `on` หรือ `toggle` ได้จากบรรทัดคำสั่ง

## ความต้องการของระบบ

- MacBook Pro ที่มี Touch Bar
- Xcode Command Line Tools (ติดตั้งได้ด้วยคำสั่ง `xcode-select --install`)
- ไม่ต้องใช้สิทธิ์ `sudo`

## การติดตั้ง

```sh
git clone https://github.com/equalignorecase/HideTouchBar.git
cd HideTouchBar
./install.sh
```

สคริปต์จะ build แอปไปที่ `~/Applications/hidetouchbar.app`, สร้าง LaunchAgent ที่ `~/Library/LaunchAgents/com.local.hidetouchbar.plist` และเริ่มทำงานทันที

## วิธีใช้งาน

### ผ่าน Menu Bar
คลิกที่ไอคอนรูปหลอดไฟบน Menu Bar เพื่อดูสถานะ สลับเปิดหรือปิด Touch Bar หรือเลือก **ตั้งค่าและกำหนดปุ่มลัด...**

### เปิดหน้าต่างตั้งค่า
- เลือก **ตั้งค่าและกำหนดปุ่มลัด...** จากเมนูบน Menu Bar
- หรือเปิดแอปซ้ำจาก Finder, Spotlight หรือ Terminal:

```sh
open -a ~/Applications/hidetouchbar.app
```

### การกำหนดปุ่มลัด
1. คลิกช่อง **ปุ่มลัดเปิด–ปิด Touch Bar** ในหน้าตั้งค่า
2. กดปุ่มเดี่ยวหรือปุ่มผสมที่ต้องการบันทึก (กดปุ่ม **ยกเลิก** เพื่อออกจากการบันทึก, ปุ่ม **ล้าง** เพื่อปิดการใช้งานปุ่มลัด หรือ **ค่าเริ่มต้น** เพื่อกลับไปใช้ `Control + Option + T`)

หมายเหตุเรื่องสิทธิ์การใช้งาน:
- ปุ่มเดี่ยวทั่วไปและปุ่มผสมทำงานผ่าน Carbon `RegisterEventHotKey` จึงใช้งานได้ทันทีในทุกแอปโดยไม่ต้องขอสิทธิ์ Accessibility
- ปุ่ม Modifier เดี่ยว (`Left/Right Command`, `Option`, `Control`, `Shift`, `Caps Lock`, `Fn`) ต้องอนุญาตสิทธิ์ Accessibility ใน System Settings เพื่อให้ตรวจจับได้ขณะใช้งานแอปอื่น

### ผ่าน Terminal (CLI)

```sh
~/Applications/hidetouchbar.app/Contents/MacOS/hidetouchbar off
~/Applications/hidetouchbar.app/Contents/MacOS/hidetouchbar on
~/Applications/hidetouchbar.app/Contents/MacOS/hidetouchbar toggle
```

## หลักการทำงานโดยย่อ

- **`DFRBrightness.framework`:** ใช้คลาส `DFRBrightnessClient` เรียก `turnOff` และ `turnOn` เพื่อปิดหรือเปิดไฟแผง Touch Bar โดยตรง
- **`DFRFoundation.framework`:** ใช้ `DFRGetStatus()` ตรวจสอบสถานะ และ `DFRRegisterStatusChangeCallback` รับแจ้งเตือนแบบ event-driven เพื่อสั่งดับกลับทันทีเมื่อระบบปลุกจอ
- **`HotKeyManager`:** ใช้ Carbon `RegisterEventHotKey` สำหรับปุ่มทั่วไป/ปุ่มผสม และ `NSEvent` `.flagsChanged` monitor สำหรับปุ่ม Modifier เดี่ยว

## โครงสร้างโปรเจกต์

- `Sources/TouchBarController.swift` - ส่วนเชื่อมต่อ `DFRBrightness` และ `DFRFoundation`
- `Sources/HotKeyManager.swift` - จัดการ Global Hotkey และการแปลงชื่อปุ่ม
- `Sources/AppState.swift` - เก็บสถานะ, บันทึกค่าลง `UserDefaults` และจัดการ LaunchAgent
- `Sources/SettingsView.swift` - หน้าต่าง UI ตั้งค่าและตัวบันทึกปุ่มลัด
- `Sources/AppDelegate.swift` - จัดการ Menu Bar, หน้าต่างตั้งค่า และตัวรับแจ้งเตือนจากระบบ
- `Sources/main.swift` - จุดเริ่มต้นโปรแกรมและโหมด CLI
- `install.sh` / `uninstall.sh` - สคริปต์ติดตั้งและถอนการติดตั้ง

## การถอนการติดตั้ง

```sh
./uninstall.sh
```

สคริปต์จะหยุดการทำงานของแอป เปิดไฟ Touch Bar กลับมา และลบทั้งแอปและ LaunchAgent ออกทั้งหมด

## ข้อจำกัด

- ช่วงหน้าจอ Login ก่อนเข้าบัญชีผู้ใช้ Touch Bar จะยังสว่างอยู่ เนื่องจาก LaunchAgent เริ่มทำงานหลัง Login
- แอปพึ่งพา Private Framework ของ macOS การอัปเดต macOS เวอร์ชันใหญ่อาจส่งผลต่อความเข้ากันได้
- เป็นการปิดไฟแผงจอทางซอฟต์แวร์เพื่อซ่อนอาการกระพริบหรือเส้นแตก ไม่ใช่การซ่อมฮาร์ดแวร์

## สัญญาอนุญาต

MIT License ดูรายละเอียดได้ในไฟล์ [LICENSE](LICENSE) (ต่อยอดจาก `gbili/touchbar-off`)
