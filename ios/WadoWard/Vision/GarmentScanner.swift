import UIKit
import Vision
import CoreImage

struct ScanResult: Identifiable {
    let id = UUID()
    var cutout: UIImage
    var colorHex: String
    var suggestedKind: Garment.Kind?
    /// False when background removal was unavailable and the whole photo is used.
    var backgroundRemoved: Bool
}

/// On-device scanning. Uses Apple's Vision framework only; no network and no external model.
enum GarmentScanner {
    static let maxSide: CGFloat = 1024

    static func scan(_ original: UIImage) async -> ScanResult {
        await Task.detached(priority: .userInitiated) { scanSync(original) }.value
    }

    static func scanSync(_ original: UIImage) -> ScanResult {
        let photo = ImageNormalizer.normalized(original, maxSide: maxSide)
        let masked = removeBackground(photo)
        let cutout = masked ?? photo
        return ScanResult(
            cutout: cutout,
            colorHex: ColorAnalysis.averageHex(of: cutout, requireAlpha: masked != nil),
            suggestedKind: suggestKind(for: cutout),
            backgroundRemoved: masked != nil
        )
    }

    /// Lifts the foreground object out of the photo (iOS 17 Vision). Returns nil if it cannot.
    static func removeBackground(_ image: UIImage) -> UIImage? {
        guard let cg = image.cgImage else { return nil }
        let handler = VNImageRequestHandler(cgImage: cg, options: [:])
        let request = VNGenerateForegroundInstanceMaskRequest()
        do {
            try handler.perform([request])
            guard let observation = request.results?.first else { return nil }
            let buffer = try observation.generateMaskedImage(
                ofInstances: observation.allInstances,
                from: handler,
                croppedToInstancesExtent: true
            )
            let ci = CIImage(cvPixelBuffer: buffer)
            guard let out = CIContext().createCGImage(ci, from: ci.extent) else { return nil }
            return UIImage(cgImage: out)
        } catch {
            return nil
        }
    }

    static func suggestKind(for image: UIImage) -> Garment.Kind? {
        guard let cg = image.cgImage else { return nil }
        let request = VNClassifyImageRequest()
        let handler = VNImageRequestHandler(cgImage: cg, options: [:])
        guard (try? handler.perform([request])) != nil else { return nil }
        let labels = (request.results ?? [])
            .filter { $0.confidence > 0.05 }
            .sorted { $0.confidence > $1.confidence }
            .prefix(15)
            .map(\.identifier)
        return KindSuggester.kind(forLabels: Array(labels))
    }
}
