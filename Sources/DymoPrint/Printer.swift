import Foundation

enum PrintError: LocalizedError {
    case lp(String)
    var errorDescription: String? {
        switch self { case .lp(let msg): "lp: \(msg)" }
    }
}

enum CUPS {
    static let defaultPrinter = "DYMO_LabelManager_500TS"

    /// Names of CUPS queues (`lpstat -e`).
    static func printers() -> [String] {
        let out = (try? run("/usr/bin/lpstat", ["-e"])) ?? ""
        return out.split(separator: "\n").map(String.init)
    }

    /// Prints a label via `lp`. Returns the lp output (job id line).
    static func print(_ spec: LabelSpec, printer: String, copies: Int) throws -> String {
        let (data, page) = LabelRenderer.pdf(spec)
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("dymoprint-\(UUID().uuidString).pdf")
        try data.write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }

        let w = String(format: "%.1f", page.width)
        let h = String(format: "%.1f", page.height)
        return try run("/usr/bin/lp", [
            "-d", printer,
            "-n", String(max(1, copies)),
            "-t", "DymoPrint",
            "-o", "MediaType=\(spec.tape.mediaType)",
            "-o", "PageSize=Custom.\(w)x\(h)",
            "-o", "DymoLabelAlignment=Center",
            url.path,
        ])
    }

    @discardableResult
    static func run(_ tool: String, _ args: [String]) throws -> String {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: tool)
        p.arguments = args
        let out = Pipe(), err = Pipe()
        p.standardOutput = out
        p.standardError = err
        try p.run()
        p.waitUntilExit()
        let o = String(decoding: out.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
        let e = String(decoding: err.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
        guard p.terminationStatus == 0 else {
            throw PrintError.lp(e.isEmpty ? "exit \(p.terminationStatus)" : e)
        }
        return o.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
