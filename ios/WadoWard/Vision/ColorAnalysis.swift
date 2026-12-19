import UIKit

enum ColorAnalysis {
    static let fallbackHex = "#808080"
    private static let side = 32

    /// Average color of the image as "#RRGGBB".
    /// - `requireAlpha: true`  — for a cut-out: only opaque pixels count.
    /// - `requireAlpha: false` — for an unmasked photo: only the middle of the frame counts,
    ///   because the garment is usually centered and the edges are background.
    static func averageHex(of image: UIImage, requireAlpha: Bool) -> String {
        guard let cg = image.cgImage else { return fallbackHex }
        let w = side, h = side
        var pixels = [UInt8](repeating: 0, count: w * h * 4)

        let drawn: Bool = pixels.withUnsafeMutableBytes { buffer in
            guard let ctx = CGContext(
                data: buffer.baseAddress, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return false }
            ctx.interpolationQuality = .medium
            ctx.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))
            return true
        }
        guard drawn else { return fallbackHex }

        let range = requireAlpha ? 0..<side : 10..<22
        var r = 0.0, g = 0.0, b = 0.0, count = 0.0
        for y in range {
            for x in range {
                let i = (y * w + x) * 4
                let a = Double(pixels[i + 3])
                if requireAlpha && a < 200 { continue }
                if a == 0 { continue }
                // Un-premultiply.
                r += Double(pixels[i]) * 255 / a
                g += Double(pixels[i + 1]) * 255 / a
                b += Double(pixels[i + 2]) * 255 / a
                count += 1
            }
        }
        guard count > 0 else { return fallbackHex }
        return String(format: "#%02X%02X%02X",
                      Int(min(255, (r / count).rounded())),
                      Int(min(255, (g / count).rounded())),
                      Int(min(255, (b / count).rounded())))
    }
}
