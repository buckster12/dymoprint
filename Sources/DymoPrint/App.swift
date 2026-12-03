import AppKit
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

@main
struct DymoPrintApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    init() {
        // Debug: `DymoPrint --pdf out.pdf <tape-mm> <text>` renders without printing.
        let args = CommandLine.arguments
        if args.count >= 5, args[1] == "--pdf" {
            var spec = LabelSpec()
            spec.tape = Tape(rawValue: Int(args[3]) ?? 12) ?? .mm12
            spec.text = args[4...].joined(separator: " ").replacingOccurrences(of: "\\n", with: "\n")
            let (data, page) = LabelRenderer.pdf(spec)
            try? data.write(to: URL(fileURLWithPath: args[2]))
            print("page \(page.width)x\(page.height) pt, font \(LabelRenderer.effectiveFontSize(spec))")
            exit(0)
        }
        // Running as a bare SwiftPM executable: make it a regular foreground app.
        NSApplication.shared.setActivationPolicy(.regular)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    var body: some Scene {
        WindowGroup("DymoPrint") {
            ContentView()
                .frame(minWidth: 560, minHeight: 540)
        }
        .windowResizability(.contentMinSize)
    }
}

struct ContentView: View {
    @AppStorage("tape") private var tapeRaw = Tape.mm12.rawValue
    @AppStorage("bold") private var bold = true
    @AppStorage("flip") private var flip = false
    @AppStorage("printer") private var printer = CUPS.defaultPrinter

    @State private var text = "Hello"
    @AppStorage("autoSize") private var autoSize = true
    @AppStorage("fontSize") private var fontSize: Double = 20
    @AppStorage("fontName") private var fontName = ".AppleSystemUIFont"
    @AppStorage("alignment") private var alignment = 1   // 0 left, 1 center, 2 right
    @AppStorage("paddingMM") private var paddingMM: Double = 2
    @AppStorage("fixedLengthMM") private var fixedLengthMM: Double = 0
    @AppStorage("lang") private var langRaw = Lang.en.rawValue
    @State private var copies = 1
    @State private var status = ""
    @State private var printers: [String] = []
    @State private var showFonts = false

    private var spec: LabelSpec {
        LabelSpec(
            text: text,
            tape: Tape(rawValue: tapeRaw) ?? .mm12,
            fontName: fontName,
            bold: bold,
            autoSize: autoSize,
            fontSize: fontSize,
            alignment: [.left, .center, .right][alignment],
            paddingMM: paddingMM,
            fixedLengthMM: fixedLengthMM,
            flip: flip
        )
    }

    private var t: L10n { L10n(lang: Lang(rawValue: langRaw) ?? .en) }

    private static let fonts: [(String, String)] = [
        ("System", ".AppleSystemUIFont"),
        ("Helvetica", "Helvetica"),
        ("Helvetica Neue", "Helvetica Neue"),
        ("Arial", "Arial"),
        ("Arial Black", "Arial Black"),
        ("Verdana", "Verdana"),
        ("Gill Sans", "Gill Sans"),
        ("PT Sans", "PT Sans"),
        ("Avenir Next", "Avenir Next"),
        ("Avenir Next Condensed", "Avenir Next Condensed"),
        ("DIN Condensed", "DIN Condensed"),
        ("Impact", "Impact"),
        ("Futura", "Futura"),
        ("Georgia", "Georgia"),
        ("Times", "Times New Roman"),
        ("Rockwell", "Rockwell"),
        ("American Typewriter", "American Typewriter"),
        ("Marker Felt", "Marker Felt"),
        ("Menlo", "Menlo"),
        ("Courier", "Courier"),
        ("Courier New", "Courier New"),
    ]

    var body: some View {
        let s = spec
        let size = LabelRenderer.layout(s).size
        VStack(alignment: .leading, spacing: 14) {
            TextEditor(text: $text)
                .font(.system(size: 16))
                .frame(height: 70)
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(.quaternary))

            Form {
                Picker(t("Tape"), selection: $tapeRaw) {
                    ForEach(Tape.allCases) { Text("\($0.rawValue) \(t("mm"))").tag($0.rawValue) }
                }
                .pickerStyle(.segmented)

                HStack {
                    Picker(t("Font"), selection: $fontName) {
                        ForEach(Self.fonts, id: \.1) { Text(t($0.0)).tag($0.1) }
                    }
                    Button(t("Choose…")) { showFonts = true }
                        .popover(isPresented: $showFonts, arrowEdge: .bottom) {
                            FontBrowser(fonts: Self.fonts, fontName: $fontName, sample: text,
                                        bold: bold, t: t) { showFonts = false }
                        }
                    Toggle(t("Bold"), isOn: $bold)
                }

                HStack {
                    Toggle(t("Auto size"), isOn: $autoSize)
                    Slider(value: $fontSize, in: 4...60, step: 1)
                        .disabled(autoSize)
                    Text("\(Int(LabelRenderer.effectiveFontSize(s))) pt")
                        .monospacedDigit().frame(width: 50, alignment: .trailing)
                }

                Picker(t("Alignment"), selection: $alignment) {
                    Text(t("Left")).tag(0); Text(t("Center")).tag(1); Text(t("Right")).tag(2)
                }
                .pickerStyle(.segmented)

                HStack {
                    Stepper(t("Margins: %@ mm", "\(Int(paddingMM))"), value: $paddingMM, in: 0...30)
                    Spacer()
                    Stepper(fixedLengthMM == 0 ? t("Length: auto") : t("Length: %@ mm", "\(Int(fixedLengthMM))"),
                            value: $fixedLengthMM, in: 0...300, step: 5)
                }

                Toggle(t("Rotate 180°"), isOn: $flip)

                Picker(t("Language"), selection: $langRaw) {
                    ForEach(Lang.allCases) { Text($0.title).tag($0.rawValue) }
                }
                .pickerStyle(.segmented)
                .frame(maxWidth: 260)
            }

            GroupBox(t("Preview · %@ mm + printer margins", String(format: "%.0f", size.width / Units.pointsPerMM))) {
                ScrollView(.horizontal) {
                    Image(nsImage: LabelRenderer.previewImage(s))
                        .interpolation(.high)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(height: 70)
                        .rotationEffect(flip ? .degrees(180) : .zero)
                        .border(.gray.opacity(0.5))
                        .padding(8)
                }
            }

            HStack {
                Picker(t("Printer"), selection: $printer) {
                    ForEach(printers.isEmpty ? [printer] : printers, id: \.self) { Text($0).tag($0) }
                }
                .frame(maxWidth: 300)
                Stepper(t("Copies: %@", "\(copies)"), value: $copies, in: 1...50)
                Spacer()
                Button(t("Print")) { doPrint() }
                    .keyboardShortcut("p", modifiers: .command)
                    .buttonStyle(.borderedProminent)
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            Text(status).font(.caption).foregroundStyle(.secondary).textSelection(.enabled)
        }
        .padding()
        .onAppear { printers = CUPS.printers() }
    }

    private func doPrint() {
        do {
            let out = try CUPS.print(spec, printer: printer, copies: copies)
            status = out.isEmpty ? t("Sent") : out
        } catch {
            status = t("Error: %@", error.localizedDescription)
        }
    }
}

/// Popover listing all fonts rendered with the current label text.
/// Arrow keys move the selection; the main preview updates live.
struct FontBrowser: View {
    let fonts: [(String, String)]
    @Binding var fontName: String
    let sample: String
    let bold: Bool
    let t: L10n
    let done: () -> Void
    @FocusState private var focused: Bool

    private var sampleLine: String {
        let line = sample.split(separator: "\n").first.map(String.init) ?? ""
        return line.trimmingCharacters(in: .whitespaces).isEmpty ? "Hello Привет 123" : line
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                List(fonts, id: \.1, selection: Binding(
                    get: { Optional(fontName) },
                    set: { if let v = $0 { fontName = v } }
                )) { name, id in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(t(name)).font(.caption).foregroundStyle(.secondary)
                        Text(sampleLine)
                            .font(Font(nsFont(id)))
                            .lineLimit(1)
                    }
                    .padding(.vertical, 2)
                    .tag(id)
                    .id(id)
                }
                .focused($focused)
                .onAppear {
                    focused = true
                    proxy.scrollTo(fontName, anchor: .center)
                }
                .onSubmit(done)
            }
            Divider()
            HStack {
                Text(t("↑ ↓ to browse, Return to choose")).font(.caption).foregroundStyle(.secondary)
                Spacer()
                Button(t("Choose")) { done() }
                    .keyboardShortcut(.defaultAction)
            }
            .padding(10)
        }
        .frame(width: 380, height: 460)
    }

    private func nsFont(_ id: String) -> NSFont {
        var spec = LabelSpec()
        spec.fontName = id
        spec.bold = bold
        return LabelRenderer.font(for: spec, size: 22)
    }
}
