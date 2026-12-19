import Foundation

struct Garment: Identifiable, Codable, Equatable {
    enum Slot: String, CaseIterable, Codable {
        case top, bottom, outerwear, footwear

        var title: String {
            switch self {
            case .top: return "Tops"
            case .bottom: return "Bottoms"
            case .outerwear: return "Jackets"
            case .footwear: return "Shoes"
            }
        }
    }

    enum Kind: String, CaseIterable, Codable, Identifiable {
        case tShirt, dressShirt, hoodie, pants, jacket, shoes

        var id: String { rawValue }

        var label: String {
            switch self {
            case .tShirt: return "T-shirt"
            case .dressShirt: return "Dress shirt"
            case .hoodie: return "Hoodie"
            case .pants: return "Pants"
            case .jacket: return "Jacket"
            case .shoes: return "Shoes"
            }
        }

        var slot: Slot {
            switch self {
            case .tShirt, .dressShirt, .hoodie: return .top
            case .pants: return .bottom
            case .jacket: return .outerwear
            case .shoes: return .footwear
            }
        }
    }

    var id: UUID = UUID()
    var name: String
    var kind: Kind
    var colorHex: String
    var createdAt: Date = Date()

    var slot: Slot { kind.slot }
}
