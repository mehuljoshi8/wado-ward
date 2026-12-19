import XCTest
@testable import WadoWard

final class GarmentDraftTests: XCTestCase {
    private func scan(kind: Garment.Kind?, hex: String = "#336699") -> ScanResult {
        ScanResult(cutout: TestImages.solid(.red), colorHex: hex, suggestedKind: kind, backgroundRemoved: true)
    }

    func testUsesSuggestedKindAndColor() {
        let draft = GarmentDraft(scan: scan(kind: .jacket, hex: "#112233"))
        XCTAssertEqual(draft.kind, .jacket)
        XCTAssertEqual(draft.colorHex, "#112233")
    }

    func testDefaultsToTShirtWithoutASuggestion() {
        XCTAssertEqual(GarmentDraft(scan: scan(kind: nil)).kind, .tShirt)
    }

    func testBlankNameFallsBackToKindLabel() {
        var draft = GarmentDraft(scan: scan(kind: .pants))
        draft.name = "   "
        XCTAssertEqual(draft.finalName, "Pants")
    }

    func testNameIsTrimmed() {
        var draft = GarmentDraft(scan: scan(kind: .pants))
        draft.name = "  Grey chinos "
        XCTAssertEqual(draft.finalName, "Grey chinos")
    }

    func testNameIsCappedAt60Characters() {
        var draft = GarmentDraft(scan: scan(kind: .pants))
        draft.name = String(repeating: "x", count: 100)
        XCTAssertEqual(draft.finalName.count, 60)
    }
}
