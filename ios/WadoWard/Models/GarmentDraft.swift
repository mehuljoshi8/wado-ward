import Foundation

/// The editable state of the "review this scan" form.
struct GarmentDraft {
    static let maxNameLength = 60

    var name: String = ""
    var kind: Garment.Kind
    var colorHex: String

    init(scan: ScanResult) {
        kind = scan.suggestedKind ?? .tShirt
        colorHex = scan.colorHex
    }

    var finalName: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? kind.label : String(trimmed.prefix(Self.maxNameLength))
    }
}
