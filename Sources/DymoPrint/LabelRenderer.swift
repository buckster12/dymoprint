import AppKit

struct LabelSpec: Equatable {
    var text: String = "Hello"
    var tape: Tape = .mm12
    var fontName: String = ".AppleSystemUIFont"
    var bold: Bool = true
    var autoSize: Bool = true
    var fontSize: CGFloat = 20
    var alignment: NSTextAlignment = .center
    /// Blank space before and after the text along the tape, in mm.
    var paddingMM: CGFloat = 2
    /// 0 = auto length from the text.
    var fixedLengthMM: CGFloat = 0
    var flip: Bool = false
}

/// Renders a label. The label is laid out "landscape" (length × band height),
/// then rotated into a portrait PDF page (band width × length), which is what
/// the DYMO driver expects: the page width is the tape, the height is the length.
enum LabelRenderer {
    static let minLengthPt: CGFloat = 16
    static let maxLengthPt: CGFloat = 12800

    static func font(for spec: LabelSpec, size: CGFloat) -> NSFont {
        let base = NSFont(name: spec.fontName, size: size) ?? .systemFont(ofSize: size)
        guard spec.bold else { return base }
        return NSFontManager.shared.convert(base, toHaveTrait: .boldFontMask)
    }

    static func attributed(_ spec: LabelSpec, size: CGFloat) -> NSAttributedString {
        let para = NSMutableParagraphStyle()
        para.alignment = spec.alignment
        para.lineBreakMode = .byClipping
        return NSAttributedString(string: spec.text.isEmpty ? " " : spec.text, attributes: [
            .font: font(for: spec, size: size),
            .foregroundColor: NSColor.black,
            .paragraphStyle: para,
        ])
    }

    static func textSize(_ s: NSAttributedString) -> CGSize {
        let r = s.boundingRect(with: CGSize(width: 100_000, height: 100_000),
                               options: [.usesLineFragmentOrigin, .usesFontLeading])
        return CGSize(width: ceil(r.width), height: ceil(r.height))
    }

    /// Font size actually used (auto-fit to the band height, or the manual one).
    static func effectiveFontSize(_ spec: LabelSpec) -> CGFloat {
        guard spec.autoSize else { return spec.fontSize }
        let probe: CGFloat = 100
        let h = textSize(attributed(spec, size: probe)).height
        guard h > 0 else { return spec.fontSize }
        return max(4, floor(probe * spec.tape.printableWidth / h * 10) / 10)
    }

    /// Landscape size: width = length along the tape, height = printable band.
    static func layout(_ spec: LabelSpec) -> (size: CGSize, text: NSAttributedString) {
        let text = attributed(spec, size: effectiveFontSize(spec))
        let ts = textSize(text)
        let pad = spec.paddingMM * Units.pointsPerMM
        var length = spec.fixedLengthMM > 0 ? spec.fixedLengthMM * Units.pointsPerMM : ts.width + 2 * pad
        length = min(max(length, minLengthPt), maxLengthPt).rounded(.up)
        return (CGSize(width: length, height: spec.tape.printableWidth), text)
    }

    /// Draws the label upright into the current NSGraphicsContext in a
    /// rect of `layout(spec).size` with origin at 0,0 (y up).
    static func drawLandscape(_ spec: LabelSpec, size: CGSize, text: NSAttributedString) {
        NSColor.white.setFill()
        CGRect(origin: .zero, size: size).fill()
        let ts = textSize(text)
        let pad = spec.paddingMM * Units.pointsPerMM
        let rect = CGRect(x: pad, y: (size.height - ts.height) / 2,
                          width: max(size.width - 2 * pad, 1), height: ts.height)
        text.draw(with: rect, options: [.usesLineFragmentOrigin, .usesFontLeading])
    }

    static func previewImage(_ spec: LabelSpec, scale: CGFloat = 4) -> NSImage {
        let (size, text) = layout(spec)
        let img = NSImage(size: size)
        img.lockFocus()
        drawLandscape(spec, size: size, text: text)
        img.unlockFocus()
        return img
    }

    /// Portrait PDF page: width = band, height = length.
    static func pdf(_ spec: LabelSpec) -> (data: Data, pageSize: CGSize) {
        let (size, text) = layout(spec)
        var media = CGRect(x: 0, y: 0, width: size.height, height: size.width)
        let data = NSMutableData()
        let consumer = CGDataConsumer(data: data as CFMutableData)!
        let ctx = CGContext(consumer: consumer, mediaBox: &media, nil)!
        ctx.beginPDFPage(nil)
        // Rotate landscape drawing 90° into the portrait page:
        // landscape (x, y) -> page (W - y, x)
        ctx.translateBy(x: media.width, y: 0)
        ctx.rotate(by: .pi / 2)
        if spec.flip {
            ctx.translateBy(x: size.width, y: size.height)
            ctx.rotate(by: .pi)
        }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
        drawLandscape(spec, size: size, text: text)
        NSGraphicsContext.restoreGraphicsState()
        ctx.endPDFPage()
        ctx.closePDF()
        return (data as Data, media.size)
    }
}
