import CoreGraphics

/// Where each garment cut-out sits on the mannequin, as fractions of the figure's size.
/// Kept separate from the view so it can be unit tested.
enum MannequinLayout {
    /// Back to front.
    static let drawOrder: [Garment.Slot] = [.bottom, .top, .outerwear, .footwear]

    static func garmentFrame(for slot: Garment.Slot, in size: CGSize) -> CGRect {
        let (cx, cy, fw, fh): (CGFloat, CGFloat, CGFloat, CGFloat)
        switch slot {
        case .top:       (cx, cy, fw, fh) = (0.5, 0.32, 0.70, 0.34)
        case .outerwear: (cx, cy, fw, fh) = (0.5, 0.33, 0.82, 0.38)
        case .bottom:    (cx, cy, fw, fh) = (0.5, 0.68, 0.50, 0.46)
        case .footwear:  (cx, cy, fw, fh) = (0.5, 0.945, 0.60, 0.10)
        }
        let w = size.width * fw, h = size.height * fh
        return CGRect(x: size.width * cx - w / 2, y: size.height * cy - h / 2, width: w, height: h)
    }
}
