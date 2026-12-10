// Draws the "Just a Display" app icon: a flat-panel display on two feet with an HDMI cable,
// on a dark squircle. Usage: swift make-icon.swift <AppIcon.appiconset directory>
import AppKit
import SwiftUI

let outDir = URL(fileURLWithPath: CommandLine.arguments[1])
let srgb = CGColorSpace(name: CGColorSpace.sRGB)!

func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
}

func gradient(_ colors: [CGColor]) -> CGGradient {
    CGGradient(colorsSpace: srgb, colors: colors as CFArray,
               locations: (0..<colors.count).map { CGFloat($0) / CGFloat(colors.count - 1) })!
}

func roundedRect(_ rect: CGRect, _ radius: CGFloat) -> CGPath {
    RoundedRectangle(cornerRadius: radius, style: .continuous).path(in: rect).cgPath
}

/// Draws the 1024×1024 master in a top-left origin coordinate space.
func drawIcon(in ctx: CGContext) {
    // Background squircle (macOS grid: 824×824 at 100,100).
    let body = CGRect(x: 100, y: 100, width: 824, height: 824)
    ctx.saveGState()
    ctx.addPath(roundedRect(body, 185.4))
    ctx.clip()
    ctx.drawLinearGradient(gradient([color(0x2A2F6B), color(0x14163A)]),
                           start: CGPoint(x: 100, y: 100), end: CGPoint(x: 924, y: 924), options: [])
    // Soft glow behind the display.
    ctx.drawRadialGradient(gradient([color(0x7C5CFF, 0.45), color(0x7C5CFF, 0)]),
                           startCenter: CGPoint(x: 512, y: 440), startRadius: 0,
                           endCenter: CGPoint(x: 512, y: 440), endRadius: 420, options: [])

    // HDMI cable: from the back of the display down out of the icon.
    let cable = CGMutablePath()
    cable.move(to: CGPoint(x: 600, y: 620))
    cable.addCurve(to: CGPoint(x: 700, y: 940), control1: CGPoint(x: 610, y: 800), control2: CGPoint(x: 690, y: 820))
    ctx.addPath(cable)
    ctx.setStrokeColor(color(0x0A0B1E))
    ctx.setLineWidth(30)
    ctx.setLineCap(.round)
    ctx.strokePath()
    ctx.addPath(cable)
    ctx.setStrokeColor(color(0x3B3F7A))
    ctx.setLineWidth(18)
    ctx.strokePath()
    ctx.restoreGState()

    // Feet (two short legs, like a TV / generic monitor).
    for x in [300.0, 724.0] {
        let foot = CGMutablePath()
        foot.move(to: CGPoint(x: x - 14, y: 600))
        foot.addLine(to: CGPoint(x: x + 14, y: 600))
        foot.addLine(to: CGPoint(x: x + 46, y: 690))
        foot.addLine(to: CGPoint(x: x - 46, y: 690))
        foot.closeSubpath()
        ctx.addPath(foot)
        ctx.setFillColor(color(0x0A0B1E))
        ctx.fillPath()
        ctx.addPath(roundedRect(CGRect(x: x - 58, y: 682, width: 116, height: 18), 9))
        ctx.setFillColor(color(0x0A0B1E))
        ctx.fillPath()
    }

    // Display frame with drop shadow (uniform thin bezel, no chin).
    let frame = CGRect(x: 192, y: 250, width: 640, height: 370)
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: 18), blur: 40, color: color(0x000000, 0.55))
    ctx.addPath(roundedRect(frame, 34))
    ctx.setFillColor(color(0x0A0B1E))
    ctx.fillPath()
    ctx.restoreGState()

    // Screen content: bright diagonal gradient with soft waves.
    let screen = frame.insetBy(dx: 20, dy: 20)
    ctx.saveGState()
    ctx.addPath(roundedRect(screen, 16))
    ctx.clip()
    ctx.drawLinearGradient(gradient([color(0xFF8A3D), color(0xFF3D8B), color(0x8A4DFF), color(0x2F9BFF)]),
                           start: CGPoint(x: screen.minX, y: screen.minY),
                           end: CGPoint(x: screen.maxX, y: screen.maxY), options: [])
    for (offset, alpha) in [(0.0, 0.18), (70.0, 0.12)] {
        let wave = CGMutablePath()
        let baseY = screen.midY + 40 + offset
        wave.move(to: CGPoint(x: screen.minX, y: baseY))
        wave.addCurve(to: CGPoint(x: screen.maxX, y: baseY - 60),
                      control1: CGPoint(x: screen.minX + 200, y: baseY - 140),
                      control2: CGPoint(x: screen.maxX - 220, y: baseY + 90))
        wave.addLine(to: CGPoint(x: screen.maxX, y: screen.maxY))
        wave.addLine(to: CGPoint(x: screen.minX, y: screen.maxY))
        wave.closeSubpath()
        ctx.addPath(wave)
        ctx.setFillColor(color(0xFFFFFF, alpha))
        ctx.fillPath()
    }
    // Glass highlight.
    ctx.drawLinearGradient(gradient([color(0xFFFFFF, 0.22), color(0xFFFFFF, 0)]),
                           start: CGPoint(x: screen.minX, y: screen.minY),
                           end: CGPoint(x: screen.minX + 160, y: screen.midY), options: [])
    ctx.restoreGState()

    // Small power LED on the bottom bezel.
    ctx.addEllipse(in: CGRect(x: 506, y: 604, width: 12, height: 12))
    ctx.setFillColor(color(0x4CFF9A))
    ctx.fillPath()
}

func render(_ size: Int) -> Data {
    let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                        space: srgb, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let scale = CGFloat(size) / 1024
    // Flip to a top-left origin so the drawing code reads top-down.
    ctx.translateBy(x: 0, y: CGFloat(size))
    ctx.scaleBy(x: scale, y: -scale)
    drawIcon(in: ctx)
    return NSBitmapImageRep(cgImage: ctx.makeImage()!).representation(using: .png, properties: [:])!
}

var images: [[String: String]] = []
for points in [16, 32, 128, 256, 512] {
    for scale in [1, 2] {
        let name = "icon_\(points)x\(points)\(scale == 2 ? "@2x" : "").png"
        try! render(points * scale).write(to: outDir.appendingPathComponent(name))
        images.append(["idiom": "mac", "size": "\(points)x\(points)", "scale": "\(scale)x", "filename": name])
    }
}
let json: [String: Any] = ["images": images, "info": ["author": "xcode", "version": 1]]
try! JSONSerialization.data(withJSONObject: json, options: [.prettyPrinted, .sortedKeys])
    .write(to: outDir.appendingPathComponent("Contents.json"))
