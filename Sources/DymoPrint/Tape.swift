import CoreGraphics

/// D1 tape cassettes supported by the LabelManager 500TS.
/// Values come from the CUPS PPD (/etc/cups/ppd/DYMO_LabelManager_500TS.ppd).
enum Tape: Int, CaseIterable, Identifiable {
    case mm6 = 6, mm9 = 9, mm12 = 12, mm19 = 19, mm24 = 24

    var id: Int { rawValue }
    var title: String { "\(rawValue) мм" }

    /// `MediaType` option value for CUPS.
    var mediaType: String { rawValue < 10 ? "0\(rawValue)mm" : "\(rawValue)mm" }

    /// Printable band across the tape, in points. The PPD's custom page size
    /// width range (14.4…51.2 pt) equals this band, so the custom page width is
    /// exactly the printable area.
    var printableWidth: CGFloat {
        switch self {
        case .mm6: 14.4    // 16.0 - 1.6
        case .mm9: 20.0    // 22.8 - 2.8
        case .mm12: 25.6   // 30.0 - 4.4
        case .mm19: 40.0   // 47.2 - 7.2
        case .mm24: 51.2   // 59.6 - 8.4
        }
    }
}

enum Units {
    static let pointsPerMM: CGFloat = 72 / 25.4
}
