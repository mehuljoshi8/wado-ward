import XCTest
@testable import WadoWard

@MainActor
final class ClosetStoreTests: XCTestCase {
    private var root: URL!

    override func setUp() async throws {
        root = FileManager.default.temporaryDirectory
            .appendingPathComponent("wado-tests-\(UUID().uuidString)", isDirectory: true)
    }

    override func tearDown() async throws {
        try? FileManager.default.removeItem(at: root)
    }

    private func makeStore() -> ClosetStore { ClosetStore(rootDirectory: root) }
    private let image = TestImages.solid(.red)

    // MARK: Sign-in

    func testEmptyNameIsRejected() {
        let store = makeStore()
        XCTAssertNotNil(store.signIn("   "))
        XCTAssertNil(store.userName)
    }

    func testNameIsTrimmedAndSpacesCollapsed() {
        let store = makeStore()
        XCTAssertNil(store.signIn("  Alex   Kim "))
        XCTAssertEqual(store.userName, "Alex Kim")
    }

    func testNameLongerThan40IsRejected() {
        let store = makeStore()
        XCTAssertNotNil(store.signIn(String(repeating: "a", count: 41)))
        XCTAssertNil(store.signIn(String(repeating: "a", count: 40)))
    }

    func testReservedNamesAreRejectedInAnyCase() {
        let store = makeStore()
        XCTAssertNotNil(store.signIn("Admin"))
        XCTAssertNotNil(store.signIn("ROOT"))
        XCTAssertNil(store.userName)
    }

    func testNewNameStartsWithEmptyCloset() {
        let store = makeStore()
        XCTAssertNil(store.signIn("Alex"))
        XCTAssertTrue(store.garments.isEmpty)
    }

    func testSignInIsCaseInsensitiveAndOpensTheSameCloset() {
        let store = makeStore()
        _ = store.signIn("Alex")
        store.add(cutout: image, name: "Tee", kind: .tShirt, colorHex: "#FF0000")
        store.signOut()
        XCTAssertNil(store.signIn("  alEX "))
        XCTAssertEqual(store.garments.count, 1)
    }

    func testDifferentNamesHaveSeparateClosets() {
        let store = makeStore()
        _ = store.signIn("Alex")
        store.add(cutout: image, name: "Tee", kind: .tShirt, colorHex: "#FF0000")
        store.signOut()
        _ = store.signIn("Sam")
        XCTAssertTrue(store.garments.isEmpty)
    }

    func testSignOutClearsEverything() {
        let store = makeStore()
        _ = store.signIn("Alex")
        store.add(cutout: image, name: "Tee", kind: .tShirt, colorHex: "#FF0000")
        store.wear(store.garments[0])
        store.signOut()
        XCTAssertNil(store.userName)
        XCTAssertTrue(store.garments.isEmpty)
        XCTAssertNil(store.worn(in: .top))
    }

    // MARK: Garments

    func testAddedGarmentSurvivesANewStoreInstance() {
        let first = makeStore()
        _ = first.signIn("Alex")
        first.add(cutout: image, name: "Navy tee", kind: .tShirt, colorHex: "#1F3A5C")

        let second = makeStore()
        _ = second.signIn("Alex")
        XCTAssertEqual(second.garments.count, 1)
        XCTAssertEqual(second.garments[0].name, "Navy tee")
        XCTAssertEqual(second.garments[0].colorHex, "#1F3A5C")
        XCTAssertNotNil(second.image(for: second.garments[0]))
    }

    func testNewestGarmentComesFirst() {
        let store = makeStore()
        _ = store.signIn("Alex")
        store.add(cutout: image, name: "Old", kind: .tShirt, colorHex: "#000000")
        store.add(cutout: image, name: "New", kind: .pants, colorHex: "#000000")
        XCTAssertEqual(store.garments.map(\.name), ["New", "Old"])
    }

    func testGarmentsInSlotFilters() {
        let store = makeStore()
        _ = store.signIn("Alex")
        store.add(cutout: image, name: "Tee", kind: .tShirt, colorHex: "#000000")
        store.add(cutout: image, name: "Jeans", kind: .pants, colorHex: "#000000")
        XCTAssertEqual(store.garments(in: .top).map(\.name), ["Tee"])
        XCTAssertEqual(store.garments(in: .bottom).map(\.name), ["Jeans"])
        XCTAssertTrue(store.garments(in: .footwear).isEmpty)
    }

    func testDeleteRemovesGarmentImageAndOutfitEntry() {
        let store = makeStore()
        _ = store.signIn("Alex")
        store.add(cutout: image, name: "Tee", kind: .tShirt, colorHex: "#000000")
        let garment = store.garments[0]
        store.wear(garment)

        store.delete(garment)

        XCTAssertTrue(store.garments.isEmpty)
        XCTAssertNil(store.worn(in: .top))
        XCTAssertNil(store.image(for: garment))

        let reopened = makeStore()
        _ = reopened.signIn("Alex")
        XCTAssertTrue(reopened.garments.isEmpty)
    }

    func testAddWithoutSignInDoesNothing() {
        let store = makeStore()
        store.add(cutout: image, name: "Tee", kind: .tShirt, colorHex: "#000000")
        XCTAssertTrue(store.garments.isEmpty)
    }

    // MARK: Mannequin outfit

    func testWearingReplacesTheSameSlot() {
        let store = makeStore()
        _ = store.signIn("Alex")
        store.add(cutout: image, name: "A", kind: .tShirt, colorHex: "#000000")
        store.add(cutout: image, name: "B", kind: .hoodie, colorHex: "#000000")
        store.wear(store.garments[1])
        store.wear(store.garments[0])
        XCTAssertEqual(store.worn(in: .top)?.name, "B")
    }

    func testRemoveClearsSlot() {
        let store = makeStore()
        _ = store.signIn("Alex")
        store.add(cutout: image, name: "A", kind: .shoes, colorHex: "#000000")
        store.wear(store.garments[0])
        store.remove(slot: .footwear)
        XCTAssertNil(store.worn(in: .footwear))
    }

    func testOutfitCanHoldOneGarmentPerSlot() {
        let store = makeStore()
        _ = store.signIn("Alex")
        for (name, kind) in [("T", Garment.Kind.tShirt), ("P", .pants), ("J", .jacket), ("S", .shoes)] {
            store.add(cutout: image, name: name, kind: kind, colorHex: "#000000")
        }
        store.garments.forEach { store.wear($0) }
        XCTAssertEqual(Garment.Slot.allCases.compactMap { store.worn(in: $0)?.name }.sorted(), ["J", "P", "S", "T"])
    }
}
