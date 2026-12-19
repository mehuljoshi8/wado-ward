import UIKit

enum ImageNormalizer {
    /// Redraws the image upright (applying EXIF orientation) at scale 1,
    /// shrinking it so the longest side is at most `maxSide`. Never upscales.
    static func normalized(_ image: UIImage, maxSide: CGFloat) -> UIImage {
        let size = image.size
        let longest = max(size.width, size.height)
        let factor = longest > maxSide ? maxSide / longest : 1
        let target = CGSize(width: (size.width * factor).rounded(), height: (size.height * factor).rounded())

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        return UIGraphicsImageRenderer(size: target, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
    }
}
