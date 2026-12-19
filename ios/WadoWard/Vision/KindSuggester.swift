import Foundation

/// Maps Apple's built-in image labels (for example "sneaker") to one of our garment kinds.
/// This is only a suggestion; the user confirms or changes it before saving.
enum KindSuggester {
    /// Order matters: within one label the first matching rule wins,
    /// so "dress shirt" is tested before the generic "shirt".
    private static let rules: [(needle: String, kind: Garment.Kind)] = [
        ("shoe", .shoes), ("sneaker", .shoes), ("boot", .shoes), ("sandal", .shoes),
        ("footwear", .shoes), ("loafer", .shoes),
        ("jeans", .pants), ("pants", .pants), ("trouser", .pants), ("denim", .pants),
        ("slacks", .pants), ("chino", .pants),
        ("jacket", .jacket), ("coat", .jacket), ("blazer", .jacket), ("outerwear", .jacket),
        ("parka", .jacket),
        ("hoodie", .hoodie), ("sweatshirt", .hoodie), ("pullover", .hoodie), ("sweater", .hoodie),
        ("dress shirt", .dressShirt), ("oxford", .dressShirt), ("blouse", .dressShirt),
        ("t-shirt", .tShirt), ("tshirt", .tShirt), ("jersey", .tShirt), ("shirt", .tShirt),
    ]

    /// `labels` must be ordered from most to least confident.
    static func kind(forLabels labels: [String]) -> Garment.Kind? {
        for label in labels {
            let lowered = label.lowercased()
            for rule in rules where lowered.contains(rule.needle) {
                return rule.kind
            }
        }
        return nil
    }
}
