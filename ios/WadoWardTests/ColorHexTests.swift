import XCTest
import SwiftUI
@testable import WadoWard

final class ColorHexTests: XCTestCase {
    func testUIColorHexString() {
        XCTAssertEqual(UIColor(red: 1, green: 0, blue: 0, alpha: 1).hexString, "#FF0000")
        XCTAssertEqual(UIColor.white.hexString, "#FFFFFF")
        XCTAssertEqual(UIColor.black.hexString, "#000000")
    }

    func testHexRoundTrip() {
        XCTAssertEqual(UIColor(Color(hex: "#1F3A5C")).hexString, "#1F3A5C")
        XCTAssertEqual(UIColor(Color(hex: "1F3A5C")).hexString, "#1F3A5C")
    }

    func testInvalidHexFallsBackToGrey() {
        XCTAssertEqual(UIColor(Color(hex: "zzz")).hexString, "#808080")
        XCTAssertEqual(UIColor(Color(hex: "")).hexString, "#808080")
    }
}
