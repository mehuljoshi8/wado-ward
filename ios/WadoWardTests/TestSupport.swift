import UIKit
import XCTest

enum TestImages {
    /// A solid, fully opaque image.
    static func solid(_ color: UIColor, size: CGSize = CGSize(width: 64, height: 64)) -> UIImage {
        render(size: size) { ctx in
            color.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))
        }
    }

    /// A transparent image with an opaque square in the middle.
    static func square(_ color: UIColor, on background: UIColor?, size: CGSize = CGSize(width: 64, height: 64)) -> UIImage {
        render(size: size) { ctx in
            if let background {
                background.setFill()
                ctx.fill(CGRect(origin: .zero, size: size))
            }
            color.setFill()
            ctx.fill(CGRect(x: size.width * 0.25, y: size.height * 0.25,
                            width: size.width * 0.5, height: size.height * 0.5))
        }
    }

    private static func render(size: CGSize, _ draw: (CGContext) -> Void) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        return UIGraphicsImageRenderer(size: size, format: format).image { draw($0.cgContext) }
    }
}

func assertHex(_ actual: String, closeTo expected: String, tolerance: Int = 3,
               file: StaticString = #filePath, line: UInt = #line) {
    func parse(_ hex: String) -> [Int]? {
        let s = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        guard s.count == 6, let v = Int(s, radix: 16) else { return nil }
        return [(v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF]
    }
    guard let a = parse(actual), let e = parse(expected) else {
        XCTFail("Bad hex: \(actual) vs \(expected)", file: file, line: line)
        return
    }
    for i in 0..<3 where abs(a[i] - e[i]) > tolerance {
        XCTFail("\(actual) is not within \(tolerance) of \(expected)", file: file, line: line)
        return
    }
}
