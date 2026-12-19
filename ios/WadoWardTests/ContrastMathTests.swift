import XCTest
@testable import WadoWard

final class ContrastMathTests: XCTestCase {
    func testBlackOnWhiteIs21() throws {
        XCTAssertEqual(try XCTUnwrap(ContrastMath.ratio("#000000", "#FFFFFF")), 21, accuracy: 0.01)
    }

    func testSameColorIs1() throws {
        XCTAssertEqual(try XCTUnwrap(ContrastMath.ratio("#336699", "#336699")), 1, accuracy: 0.001)
    }

    func testRatioIsSymmetric() throws {
        let a = try XCTUnwrap(ContrastMath.ratio("#2A1E18", "#EBD9B8"))
        let b = try XCTUnwrap(ContrastMath.ratio("#EBD9B8", "#2A1E18"))
        XCTAssertEqual(a, b, accuracy: 0.0001)
    }

    func testHashIsOptional() throws {
        XCTAssertEqual(try XCTUnwrap(ContrastMath.ratio("000000", "ffffff")), 21, accuracy: 0.01)
    }

    func testInvalidHexGivesNil() {
        XCTAssertNil(ContrastMath.ratio("nope", "#FFFFFF"))
        XCTAssertNil(ContrastMath.ratio("#FFF", "#FFFFFF"))
    }
}
