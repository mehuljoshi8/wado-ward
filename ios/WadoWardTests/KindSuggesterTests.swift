import XCTest
@testable import WadoWard

final class KindSuggesterTests: XCTestCase {
    func testShoes() {
        XCTAssertEqual(KindSuggester.kind(forLabels: ["sneaker"]), .shoes)
        XCTAssertEqual(KindSuggester.kind(forLabels: ["boot"]), .shoes)
        XCTAssertEqual(KindSuggester.kind(forLabels: ["footwear"]), .shoes)
    }

    func testPants() {
        XCTAssertEqual(KindSuggester.kind(forLabels: ["jeans"]), .pants)
        XCTAssertEqual(KindSuggester.kind(forLabels: ["denim", "trousers"]), .pants)
    }

    func testJacket() {
        XCTAssertEqual(KindSuggester.kind(forLabels: ["jacket"]), .jacket)
        XCTAssertEqual(KindSuggester.kind(forLabels: ["coat"]), .jacket)
    }

    func testHoodie() {
        XCTAssertEqual(KindSuggester.kind(forLabels: ["hoodie"]), .hoodie)
        XCTAssertEqual(KindSuggester.kind(forLabels: ["sweatshirt"]), .hoodie)
    }

    func testShirts() {
        XCTAssertEqual(KindSuggester.kind(forLabels: ["t-shirt"]), .tShirt)
        XCTAssertEqual(KindSuggester.kind(forLabels: ["jersey"]), .tShirt)
        XCTAssertEqual(KindSuggester.kind(forLabels: ["dress shirt"]), .dressShirt)
    }

    func testMatchingIsCaseInsensitive() {
        XCTAssertEqual(KindSuggester.kind(forLabels: ["SNEAKER"]), .shoes)
    }

    func testFirstMatchingLabelWins() {
        XCTAssertEqual(KindSuggester.kind(forLabels: ["banana", "jacket", "sneaker"]), .jacket)
    }

    func testUnknownOrEmptyGivesNil() {
        XCTAssertNil(KindSuggester.kind(forLabels: ["banana"]))
        XCTAssertNil(KindSuggester.kind(forLabels: []))
    }
}
