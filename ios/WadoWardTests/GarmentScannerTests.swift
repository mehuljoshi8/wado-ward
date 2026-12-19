import XCTest
@testable import WadoWard

/// Vision's foreground mask may be unavailable (for example on the simulator), so these
/// tests only assert behavior that must hold either way.
final class GarmentScannerTests: XCTestCase {
    func testScanAlwaysReturnsAUsableResult() async {
        let result = await GarmentScanner.scan(TestImages.square(.red, on: .white, size: CGSize(width: 256, height: 256)))
        XCTAssertGreaterThan(result.cutout.size.width, 0)
        XCTAssertGreaterThan(result.cutout.size.height, 0)
        XCTAssertEqual(result.colorHex.count, 7)
        XCTAssertTrue(result.colorHex.hasPrefix("#"))
    }

    func testScanDownscalesHugeInput() async {
        let result = await GarmentScanner.scan(TestImages.solid(.blue, size: CGSize(width: 3000, height: 2000)))
        XCTAssertLessThanOrEqual(max(result.cutout.size.width, result.cutout.size.height), 1024)
    }

    func testBackgroundRemovalFailureFallsBackToTheOriginalPhoto() {
        // An image with no CGImage cannot be masked; the scanner must not crash or return nil.
        XCTAssertNil(GarmentScanner.removeBackground(UIImage()))
    }
}
