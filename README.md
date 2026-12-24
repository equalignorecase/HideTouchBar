# hidetouchbar

แอป Menu Bar สำหรับเปิดและปิด MacBook Pro Touch Bar บน macOS มาพร้อมหน้าต่างตั้งค่า (UI) และระบบกำหนดปุ่มลัดแบบ Global Shortcut ที่รองรับทั้งการกด 2 ครั้ง (double-tap) และกด 1 ครั้ง

พัฒนาต่อยอดจาก [gbili/touchbar-off](https://github.com/gbili/touchbar-off) ภายใต้สัญญาอนุญาต MIT License

## ฟีเจอร์หลัก

- **หน้าต่างตั้งค่า UI:** ดูสถานะปัจจุบันและกดสวิตช์เปิดหรือปิด Touch Bar ได้ทันที
- **โหมดกด 2 ครั้ง (Double-tap) และกด 1 ครั้ง:** เลือกรูปแบบการกดได้จากหน้าตั้งค่า เช่น กด `Left Command` 2 ครั้งติดกันภายใน 0.4 วินาทีเพื่อสลับเปิดหรือปิด (ไม่รบกวนคีย์ลัดปกติอย่าง `Command + C` / `Command + V`)
- **กำหนดปุ่มลัดได้ทุกปุ่ม:** รองรับทั้งปุ่ม Modifier เดี่ยว (`Left/Right Command`, `Option`, `Control`, `Shift`, `Fn`, `Caps Lock`), ปุ่มเดี่ยวทั่วไป (`F1-F20`, `` ` ``, `Space`, `Esc`, `Delete`, Numpad) และปุ่มผสม ค่าเริ่มต้นคือ `Left Command` กด 2 ครั้ง
- **ปิด Touch Bar อัตโนมัติ:** คอยสั่งดับหน้าจอ Touch Bar กลับทันทีเมื่อมีเหตุการณ์ปลุกหน้าจอ เช่น หลัง Login หรือตื่นจาก Sleep (สามารถเปิดหรือปิดตัวเลือกนี้ได้ในหน้าตั้งค่า)
- **เปิดอัตโนมัติเมื่อ Login:** เปิดหรือปิดได้จากสวิตช์ในหน้า UI หรือใน System Settings > General > Login Items
- **รองรับภาษาไทยและภาษาอังกฤษ:** สลับภาษาได้จากหน้าตั้งค่า มีผลทันทีทั้งหน้าต่างและเมนู (ค่าเริ่มต้นคือภาษาไทย)
- **รองรับการใช้งานผ่าน Terminal (CLI):** สั่ง `off`, `on` หรือ `toggle` ได้จากบรรทัดคำสั่ง

## ความต้องการของระบบ

- MacBook Pro ที่มี Touch Bar
- macOS 13 ขึ้นไป
- Xcode Command Line Tools เฉพาะเมื่อ build เอง (ติดตั้งได้ด้วยคำสั่ง `xcode-select --install`)
- บัญชีผู้ใช้แบบ Administrator (ไม่ต้องใช้ `sudo`)

## การติดตั้ง

### ดาวน์โหลด DMG

1. ดาวน์โหลดไฟล์ `.dmg` จาก [Releases](https://github.com/equalignorecase/HideTouchBar/releases/latest) แล้วเปิดไฟล์
2. ลาก `hidetouchbar` ไปที่ `Applications`
3. เปิดแอป แอปยังไม่ได้ notarize กับ Apple macOS จึงจะบล็อกการเปิดครั้งแรก ให้ไปที่ **System Settings > Privacy & Security** แล้วกด **Open Anyway**
4. ถ้าต้องการให้เปิดเองเมื่อ Login ให้เปิดสวิตช์ในหน้าตั้งค่าของแอป

รองรับ Apple Silicon และ Intel (เวอร์ชัน Intel ยังไม่ได้ทดสอบบนเครื่องจริง)

### Build เอง

```sh
git clone https://github.com/equalignorecase/HideTouchBar.git
cd HideTouchBar
./install.sh
```

สคริปต์จะ build แอปไปที่ `/Applications/hidetouchbar.app`, ตั้งให้เปิดอัตโนมัติเมื่อ Login และเริ่มทำงานทันที หากเคยติดตั้งเวอร์ชันเก่าใน `~/Applications` สคริปต์จะลบแอปและ LaunchAgent เดิมให้

แอปเซ็นแบบ ad-hoc เมื่อติดตั้งเวอร์ชันใหม่อาจต้องอนุญาตสิทธิ์ Accessibility อีกครั้ง

## วิธีใช้งาน

### ผ่าน Menu Bar
คลิกที่ไอคอนรูปหลอดไฟบน Menu Bar เพื่อดูสถานะ สลับเปิดหรือปิด Touch Bar หรือเลือก **ตั้งค่าและกำหนดปุ่มลัด...**

### เปิดหน้าต่างตั้งค่า
- เลือก **ตั้งค่าและกำหนดปุ่มลัด...** จากเมนูบน Menu Bar
- หรือเปิดแอปซ้ำจาก Finder, Spotlight หรือ Terminal:

```sh
open -a /Applications/hidetouchbar.app
```

### การกำหนดปุ่มลัด
1. เลือกโหมด **กด 2 ครั้ง** หรือ **กด 1 ครั้ง**
2. คลิกช่อง **ปุ่มลัดเปิด–ปิด Touch Bar**
3. กดปุ่มที่ต้องการ 1 ครั้งเพื่อบันทึก (เช่น กด `Command` ซ้าย เพื่อตั้งเป็น `Left Command x2`) กดปุ่ม **ยกเลิก** เพื่อออกจากการบันทึก, ปุ่ม **ล้าง** เพื่อปิดปุ่มลัด หรือ **ค่าเริ่มต้น** เพื่อกลับไปใช้ `Left Command` กด 2 ครั้ง

หมายเหตุเรื่องสิทธิ์การใช้งาน:
- ปุ่มเดี่ยวทั่วไปและปุ่มผสมทำงานผ่าน Carbon `RegisterEventHotKey` จึงใช้งานได้ทันทีในทุกแอปโดยไม่ต้องขอสิทธิ์ Accessibility
- ปุ่ม Modifier เดี่ยว (`Left/Right Command`, `Option`, `Control`, `Shift`, `Caps Lock`, `Fn`) ต้องอนุญาตสิทธิ์ Accessibility ใน System Settings เพื่อให้ตรวจจับได้ขณะใช้งานแอปอื่น (กดปุ่ม **ขอสิทธิ์ Accessibility** ในหน้าตั้งค่าได้เลย)

### ผ่าน Terminal (CLI)

```sh
/Applications/hidetouchbar.app/Contents/MacOS/hidetouchbar off
/Applications/hidetouchbar.app/Contents/MacOS/hidetouchbar on
/Applications/hidetouchbar.app/Contents/MacOS/hidetouchbar toggle
/Applications/hidetouchbar.app/Contents/MacOS/hidetouchbar login status   # หรือ login on, login off
```

## หลักการทำงานโดยย่อ

- **`DFRBrightness.framework`:** ใช้คลาส `DFRBrightnessClient` เรียก `turnOff` และ `turnOn` เพื่อปิดหรือเปิดไฟแผง Touch Bar โดยตรง
- **`DFRFoundation.framework`:** ใช้ `DFRGetStatus()` ตรวจสอบสถานะ และ `DFRRegisterStatusChangeCallback` รับแจ้งเตือนแบบ event-driven เพื่อสั่งดับกลับทันทีเมื่อระบบปลุกจอ
- **`HotKeyManager`:** ใช้ Carbon `RegisterEventHotKey` สำหรับปุ่มทั่วไป/ปุ่มผสม และ `NSEvent` `.flagsChanged` monitor สำหรับปุ่ม Modifier เดี่ยว พร้อมจับเวลาช่วงห่างไม่เกิน 0.4 วินาทีสำหรับโหมดกด 2 ครั้ง

## โครงสร้างโปรเจกต์

- `Sources/TouchBarController.swift` - ส่วนเชื่อมต่อ `DFRBrightness` และ `DFRFoundation`
- `Sources/HotKeyManager.swift` - จัดการ Global Hotkey, Double-tap และการแปลงชื่อปุ่ม
- `Sources/AppState.swift` - เก็บสถานะและบันทึกค่าลง `UserDefaults`
- `Sources/Localization.swift` - ตัวเลือกภาษาและข้อความแจ้งสถานะภาษาไทย/อังกฤษ
- `Sources/LoginItem.swift` - เปิดแอปอัตโนมัติเมื่อ Login ผ่าน `SMAppService`
- `Sources/SettingsView.swift` - หน้าต่าง UI ตั้งค่าและตัวบันทึกปุ่มลัด
- `Sources/AppDelegate.swift` - จัดการ Menu Bar, หน้าต่างตั้งค่า และตัวรับแจ้งเตือนจากระบบ
- `Sources/main.swift` - จุดเริ่มต้นโปรแกรมและโหมด CLI
- `Scripts/make_icon.swift` - วาดไอคอนแอป (`Resources/AppIcon.icns`)
- `Scripts/make_dmg.sh` - สร้างไฟล์ DMG แบบ universal ไว้ใน `dist/`
- `install.sh` / `uninstall.sh` - สคริปต์ติดตั้งและถอนการติดตั้ง

## การถอนการติดตั้ง

```sh
./uninstall.sh
```

สคริปต์จะหยุดการทำงานของแอป เปิดไฟ Touch Bar กลับมา และลบทั้งแอปและรายการ Login Items ออกทั้งหมด

## ข้อจำกัด

- ช่วงหน้าจอ Login ก่อนเข้าบัญชีผู้ใช้ Touch Bar จะยังสว่างอยู่ เนื่องจากแอปเริ่มทำงานหลัง Login
- แอปพึ่งพา Private Framework ของ macOS การอัปเดต macOS เวอร์ชันใหญ่อาจส่งผลต่อความเข้ากันได้
- เป็นการปิดไฟแผงจอทางซอฟต์แวร์เพื่อซ่อนอาการกระพริบหรือเส้นแตก ไม่ใช่การซ่อมฮาร์ดแวร์

## สัญญาอนุญาต

MIT License ดูรายละเอียดได้ในไฟล์ [LICENSE](LICENSE) (ต่อยอดจาก `gbili/touchbar-off`)
