// Draws the 1024x1024 master icon: a yellow label tape coming out of a dark printer slot.
// Usage: swift icon/make-icon.swift icon/icon-1024.png
import AppKit

let S: CGFloat = 1024
let out = CommandLine.arguments.dropFirst().first ?? "icon-1024.png"
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(S), pixelsHigh: Int(S),
                           bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                           colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
let ctx = NSGraphicsContext.current!.cgContext

// macOS icon grid: 824pt body, ~185 corner radius, soft drop shadow.
let body = CGRect(x: 100, y: 100, width: 824, height: 824)
let squircle = NSBezierPath(roundedRect: body, xRadius: 185, yRadius: 185)
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -12), blur: 28, color: NSColor.black.withAlphaComponent(0.35).cgColor)
NSGradient(starting: NSColor(red: 0.20, green: 0.24, blue: 0.32, alpha: 1),
           ending: NSColor(red: 0.09, green: 0.11, blue: 0.15, alpha: 1))!.draw(in: squircle, angle: -90)
ctx.restoreGState()
squircle.addClip()

// Printer slot (top area).
let slot = NSBezierPath(roundedRect: CGRect(x: 190, y: 640, width: 644, height: 70), xRadius: 35, yRadius: 35)
NSColor(white: 0.02, alpha: 1).setFill(); slot.fill()

// Tape coming down out of the slot, slightly rotated.
ctx.saveGState()
ctx.translateBy(x: 512, y: 705)
ctx.rotate(by: -0.06)
let tapeW: CGFloat = 460, tapeH: CGFloat = 470
let tapeRect = CGRect(x: -tapeW / 2, y: -tapeH, width: tapeW, height: tapeH)
// Zig-zag cut at the bottom end.
let tape = NSBezierPath()
tape.move(to: CGPoint(x: tapeRect.minX, y: tapeRect.maxY))
tape.line(to: CGPoint(x: tapeRect.maxX, y: tapeRect.maxY))
tape.line(to: CGPoint(x: tapeRect.maxX, y: tapeRect.minY + 40))
let teeth = 6
for i in 0..<teeth {
    let x0 = tapeRect.maxX - CGFloat(i) * tapeW / CGFloat(teeth)
    tape.line(to: CGPoint(x: x0 - tapeW / CGFloat(teeth) / 2, y: tapeRect.minY))
    tape.line(to: CGPoint(x: x0 - tapeW / CGFloat(teeth), y: tapeRect.minY + 40))
}
tape.close()
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -10), blur: 20, color: NSColor.black.withAlphaComponent(0.5).cgColor)
NSColor(red: 1.0, green: 0.82, blue: 0.10, alpha: 1).setFill(); tape.fill()
ctx.restoreGState()
// Text-like bold bars on the tape (reads as a printed label, no real text).
NSColor(white: 0.08, alpha: 1).setFill()
let lines: [[CGFloat]] = [[0.62, 0.22], [0.38, 0.44]]   // widths of word blocks per line
var y = tapeRect.maxY - 190
for line in lines {
    var x = tapeRect.minX + 70
    for w in line {
        let ww = w * (tapeW - 140) - 20
        NSBezierPath(roundedRect: CGRect(x: x, y: y, width: ww, height: 82), xRadius: 18, yRadius: 18).fill()
        x += ww + 34
    }
    y -= 130
}
ctx.restoreGState()

// Slot lip over the tape so it looks like it comes out of the printer.
let lip = NSBezierPath(roundedRect: CGRect(x: 170, y: 670, width: 684, height: 58), xRadius: 29, yRadius: 29)
NSGradient(starting: NSColor(white: 0.40, alpha: 1), ending: NSColor(white: 0.22, alpha: 1))!.draw(in: lip, angle: -90)

NSGraphicsContext.current = nil
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: out))
print("wrote \(out)")
