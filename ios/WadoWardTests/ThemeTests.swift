import XCTest
@testable import WadoWard

final class ThemeTests: XCTestCase {
    func testEveryAccentIsAValidSixDigitHex() {
        for (name, hex) in Palette.all {
            XCTAssertNotNil(ContrastMath.ratio(hex, "#FFFFFF"), "\(name) = \(hex) is not valid")
        }
    }

    func testAccentsAreAllDistinct() {
        let hexes = Palette.all.values.map { $0.uppercased() }
        XCTAssertEqual(Set(hexes).count, hexes.count)
    }

    func testWhiteButtonLabelsReadOnEveryButtonColor() throws {
        for fill in [Palette.green, Palette.red, Palette.brown] {
            let ratio = try XCTUnwrap(ContrastMath.ratio("#FFFFFF", fill))
            XCTAssertGreaterThanOrEqual(ratio, 4.5, "white label on \(fill)")
        }
    }

    func testEachSlotHasItsOwnAccent() {
        let accents = Garment.Slot.allCases.map { Theme.accentHex(for: $0).uppercased() }
        XCTAssertEqual(Set(accents).count, Garment.Slot.allCases.count)
    }

    func testSlotAccentsComeFromThePalette() {
        let palette = Set(Palette.all.values.map { $0.uppercased() })
        for slot in Garment.Slot.allCases {
            XCTAssertTrue(palette.contains(Theme.accentHex(for: slot).uppercased()))
        }
    }

    func testSwatchStripUsesFourDistinctPaletteColors() {
        XCTAssertEqual(Theme.swatchStrip.count, 4)
        XCTAssertEqual(Set(Theme.swatchStrip.map { $0.uppercased() }).count, 4)
        let palette = Set(Palette.all.values.map { $0.uppercased() })
        XCTAssertTrue(Theme.swatchStrip.allSatisfy { palette.contains($0.uppercased()) })
    }
}
