import SwiftUI

/// Four flat accent colors. Backgrounds and text use the system colors, so light and dark mode work.
enum Palette {
    static let brown   = "#5A3F3A"
    static let green   = "#2F6B33"
    static let red     = "#A8341F"
    static let mustard = "#E0A030"

    static let all: [String: String] = [
        "brown": brown, "green": green, "red": red, "mustard": mustard,
    ]
}

enum Theme {
    static let brown = Color(hex: Palette.brown)
    static let green = Color(hex: Palette.green)
    static let red = Color(hex: Palette.red)
    static let mustard = Color(hex: Palette.mustard)

    static let background = Color(.systemBackground)
    static let surface = Color(.secondarySystemBackground)

    /// One accent color per slot, used for section markers.
    static func accentHex(for slot: Garment.Slot) -> String {
        switch slot {
        case .top: return Palette.green
        case .bottom: return Palette.brown
        case .outerwear: return Palette.red
        case .footwear: return Palette.mustard
        }
    }

    static func accent(for slot: Garment.Slot) -> Color { Color(hex: accentHex(for: slot)) }

    /// Colors of the strip on the sign-in screen.
    static let swatchStrip = [Palette.brown, Palette.green, Palette.red, Palette.mustard]
}

/// A row of flat color blocks.
struct SwatchStrip: View {
    var height: CGFloat = 14
    var body: some View {
        HStack(spacing: 0) {
            ForEach(Theme.swatchStrip, id: \.self) { Color(hex: $0) }
        }
        .frame(height: height)
    }
}

/// A solid color button with a white label.
struct BlockButtonStyle: ButtonStyle {
    var fill: Color = Theme.green
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(Color.white)
            .padding(.horizontal, 20).padding(.vertical, 12)
            .background(fill.opacity(configuration.isPressed ? 0.8 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
