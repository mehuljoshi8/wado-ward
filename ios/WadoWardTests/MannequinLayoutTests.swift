import XCTest
@testable import WadoWard

final class MannequinLayoutTests: XCTestCase {
    private let size = CGSize(width: 200, height: 400)

    func testEveryGarmentFrameStaysInsideTheFigure() {
        let bounds = CGRect(origin: .zero, size: size)
        for slot in Garment.Slot.allCases {
            let frame = MannequinLayout.garmentFrame(for: slot, in: size)
            XCTAssertTrue(bounds.contains(frame), "\(slot) frame \(frame) leaves \(bounds)")
        }
    }

    func testVerticalOrderIsTopThenBottomThenShoes() {
        let top = MannequinLayout.garmentFrame(for: .top, in: size)
        let bottom = MannequinLayout.garmentFrame(for: .bottom, in: size)
        let shoes = MannequinLayout.garmentFrame(for: .footwear, in: size)
        XCTAssertLessThan(top.midY, bottom.midY)
        XCTAssertLessThan(bottom.midY, shoes.midY)
    }

    func testOuterwearCoversAtLeastTheTop() {
        let top = MannequinLayout.garmentFrame(for: .top, in: size)
        let outer = MannequinLayout.garmentFrame(for: .outerwear, in: size)
        XCTAssertGreaterThanOrEqual(outer.width, top.width)
        XCTAssertGreaterThanOrEqual(outer.height, top.height)
    }

    func testGarmentsAreHorizontallyCentered() {
        for slot in Garment.Slot.allCases {
            XCTAssertEqual(MannequinLayout.garmentFrame(for: slot, in: size).midX, size.width / 2, accuracy: 0.5)
        }
    }

    func testLayersDrawBottomBeforeTopBeforeOuterwear() {
        let order = MannequinLayout.drawOrder
        XCTAssertLessThan(order.firstIndex(of: .bottom)!, order.firstIndex(of: .top)!)
        XCTAssertLessThan(order.firstIndex(of: .top)!, order.firstIndex(of: .outerwear)!)
        XCTAssertEqual(Set(order), Set(Garment.Slot.allCases))
    }

    func testFramesScaleWithTheContainer() {
        let small = MannequinLayout.garmentFrame(for: .top, in: CGSize(width: 100, height: 200))
        let large = MannequinLayout.garmentFrame(for: .top, in: CGSize(width: 200, height: 400))
        XCTAssertEqual(large.width, small.width * 2, accuracy: 0.5)
        XCTAssertEqual(large.minY, small.minY * 2, accuracy: 0.5)
    }
}
