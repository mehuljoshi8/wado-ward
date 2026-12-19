import XCTest
@testable import WadoWard

final class ImageNormalizerTests: XCTestCase {
    func testLargeLandscapeImageIsScaledToMaxSide() {
        let big = TestImages.solid(.red, size: CGSize(width: 2000, height: 1000))
        let result = ImageNormalizer.normalized(big, maxSide: 1024)
        XCTAssertEqual(result.size.width, 1024, accuracy: 1)
        XCTAssertEqual(result.size.height, 512, accuracy: 1)
    }

    func testLargePortraitImageIsScaledToMaxSide() {
        let big = TestImages.solid(.red, size: CGSize(width: 1000, height: 3000))
        let result = ImageNormalizer.normalized(big, maxSide: 1024)
        XCTAssertEqual(result.size.height, 1024, accuracy: 1)
        XCTAssertEqual(result.size.width, 341, accuracy: 1)
    }

    func testSmallImageIsNotUpscaled() {
        let small = TestImages.solid(.red, size: CGSize(width: 200, height: 100))
        let result = ImageNormalizer.normalized(small, maxSide: 1024)
        XCTAssertEqual(result.size.width, 200, accuracy: 1)
        XCTAssertEqual(result.size.height, 100, accuracy: 1)
    }

    func testResultHasScaleOne() {
        XCTAssertEqual(ImageNormalizer.normalized(TestImages.solid(.red), maxSide: 1024).scale, 1)
    }
}
