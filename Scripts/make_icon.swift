// Draws the app icon. Usage: swift Scripts/make_icon.swift <output.iconset>
// Then: iconutil -c icns <output.iconset> -o Resources/AppIcon.icns
import AppKit

let output = URL(fileURLWithPath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)

func color(_ hex: Int, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat(hex >> 16 & 255) / 255, green: CGFloat(hex >> 8 & 255) / 255,
            blue: CGFloat(hex & 255) / 255, alpha: alpha)
}

func draw() {
    // Coordinates are on a 1024-point canvas with Apple's 824-point icon body.
    let body = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824),
                            xRadius: 185, yRadius: 185)
    NSGradient(starting: color(0x3A4568), ending: color(0x11141F))!.draw(in: body, angle: -90)

    // Crescent moon: a disc with a second disc cut out of it.
    let moon = CGMutablePath()
    moon.addEllipse(in: CGRect(x: 372, y: 500, width: 280, height: 280))
    let bite = CGPath(ellipseIn: CGRect(x: 462, y: 556, width: 250, height: 250), transform: nil)
    let context = NSGraphicsContext.current!.cgContext
    context.addPath(moon.subtracting(bite))
    context.setFillColor(color(0xFFD978).cgColor)
    context.fillPath()

    // Touch Bar strip whose keys fade to dark.
    color(0x05060A).setFill()
    NSBezierPath(roundedRect: NSRect(x: 180, y: 290, width: 664, height: 130),
                 xRadius: 36, yRadius: 36).fill()
    for (index, alpha) in [1.0, 0.6, 0.3, 0.12].enumerated() {
        color(0x7FB2FF, alpha).setFill()
        NSBezierPath(roundedRect: NSRect(x: 208 + CGFloat(index) * 155, y: 318, width: 143, height: 74),
                     xRadius: 18, yRadius: 18).fill()
    }
}

for points in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let pixels = points * scale
        let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8,
            samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
            bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: bitmap)
        let transform = NSAffineTransform()
        transform.scale(by: CGFloat(pixels) / 1024)
        transform.concat()
        draw()
        NSGraphicsContext.current!.flushGraphics()
        let name = "icon_\(points)x\(points)\(scale == 2 ? "@2x" : "").png"
        try bitmap.representation(using: .png, properties: [:])!.write(to: output.appendingPathComponent(name))
    }
}
