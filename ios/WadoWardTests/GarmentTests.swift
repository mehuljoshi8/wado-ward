import XCTest
@testable import WadoWard

final class GarmentTests: XCTestCase {
    func testEveryKindMapsToTheExpectedSlot() {
        XCTAssertEqual(Garment.Kind.tShirt.slot, .top)
        XCTAssertEqual(Garment.Kind.dressShirt.slot, .top)
        XCTAssertEqual(Garment.Kind.hoodie.slot, .top)
        XCTAssertEqual(Garment.Kind.pants.slot, .bottom)
        XCTAssertEqual(Garment.Kind.jacket.slot, .outerwear)
        XCTAssertEqual(Garment.Kind.shoes.slot, .footwear)
    }

    func testEverySlotHasAtLeastOneKind() {
        for slot in Garment.Slot.allCases {
            XCTAssertTrue(Garment.Kind.allCases.contains { $0.slot == slot }, "No kind for \(slot)")
        }
    }

    func testGarmentSlotFollowsKind() {
        XCTAssertEqual(Garment(name: "Boots", kind: .shoes, colorHex: "#000000").slot, .footwear)
    }

    func testCodableRoundTrip() throws {
        let original = Garment(name: "Navy tee", kind: .tShirt, colorHex: "#1F3A5C")
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(Garment.self, from: data)
        XCTAssertEqual(decoded, original)
    }

    func testLabelsAreNonEmptyAndUnique() {
        let labels = Garment.Kind.allCases.map(\.label)
        XCTAssertTrue(labels.allSatisfy { !$0.isEmpty })
        XCTAssertEqual(Set(labels).count, labels.count)
    }
}
