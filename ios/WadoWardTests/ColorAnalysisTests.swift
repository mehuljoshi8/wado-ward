import XCTest
@testable import WadoWard

final class ColorAnalysisTests: XCTestCase {
    func testSolidRedImage() {
        assertHex(ColorAnalysis.averageHex(of: TestImages.solid(.red), requireAlpha: false), closeTo: "#FF0000")
    }

    func testSolidNavyImage() {
        let navy = UIColor(red: 0x1F / 255, green: 0x3A / 255, blue: 0x5C / 255, alpha: 1)
        assertHex(ColorAnalysis.averageHex(of: TestImages.solid(navy), requireAlpha: true), closeTo: "#1F3A5C")
    }

    func testTransparentBackgroundIsIgnoredWhenAlphaRequired() {
        let image = TestImages.square(.blue, on: nil)
        assertHex(ColorAnalysis.averageHex(of: image, requireAlpha: true), closeTo: "#0000FF")
    }

    func testFullyTransparentImageFallsBackToGrey() {
        let clear = TestImages.solid(.clear)
        XCTAssertEqual(ColorAnalysis.averageHex(of: clear, requireAlpha: true), "#808080")
    }

    func testUnmaskedPhotoUsesTheCenterNotTheBorder() {
        let image = TestImages.square(.green, on: .red)
        assertHex(ColorAnalysis.averageHex(of: image, requireAlpha: false), closeTo: "#00FF00")
    }

    func testResultIsAlwaysSevenCharactersWithHash() {
        let hex = ColorAnalysis.averageHex(of: TestImages.solid(.orange), requireAlpha: false)
        XCTAssertEqual(hex.count, 7)
        XCTAssertTrue(hex.hasPrefix("#"))
    }
}
