import CoreImage
import UIKit
import Vision

enum StickerCutoutProcessor {
    /// Uses Apple's on-device Vision framework (iOS 17+) to lift the foreground subject out of a photo.
    /// Returns the original image untouched if no foreground mask can be computed (e.g., on Simulator).
    static func extractForegroundSubject(from image: UIImage) async -> UIImage {
        guard let normalized = normalizeOrientation(image),
              let inputCI = CIImage(image: normalized) else {
            return image
        }

        return await Task.detached(priority: .userInitiated) {
            let request = VNGenerateForegroundInstanceMaskRequest()
            let handler = VNImageRequestHandler(ciImage: inputCI, options: [:])

            do {
                try handler.perform([request])
                guard let observation = request.results?.first,
                      !observation.allInstances.isEmpty else {
                    return normalized
                }

                let maskBuffer = try observation.generateScaledMaskForImage(
                    forInstances: observation.allInstances,
                    from: handler
                )
                let maskCI = CIImage(cvPixelBuffer: maskBuffer)

                guard let blend = CIFilter(name: "CIBlendWithMask") else {
                    return normalized
                }
                let transparentBG = CIImage(color: .clear).cropped(to: inputCI.extent)
                blend.setValue(inputCI, forKey: kCIInputImageKey)
                blend.setValue(transparentBG, forKey: kCIInputBackgroundImageKey)
                blend.setValue(maskCI, forKey: kCIInputMaskImageKey)

                guard let outputCI = blend.outputImage else {
                    return normalized
                }

                let ciContext = CIContext(options: nil)
                guard let cgImage = ciContext.createCGImage(outputCI, from: outputCI.extent) else {
                    return normalized
                }
                return cropToOpaqueBounds(UIImage(cgImage: cgImage)) ?? UIImage(cgImage: cgImage)
            } catch {
                return normalized
            }
        }.value
    }

    private static func normalizeOrientation(_ image: UIImage) -> UIImage? {
        if image.imageOrientation == .up { return image }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        format.opaque = false
        return UIGraphicsImageRenderer(size: image.size, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: image.size))
        }
    }

    private static func cropToOpaqueBounds(_ image: UIImage) -> UIImage? {
        guard let cg = image.cgImage else { return nil }
        let width = cg.width
        let height = cg.height
        let bytesPerPixel = 4
        let bytesPerRow = bytesPerPixel * width
        var pixelData = [UInt8](repeating: 0, count: height * bytesPerRow)

        guard let context = CGContext(
            data: &pixelData,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return nil
        }

        context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))

        var minX = width
        var minY = height
        var maxX = 0
        var maxY = 0

        for y in 0..<height {
            let rowOffset = y * bytesPerRow
            for x in 0..<width {
                let alpha = pixelData[rowOffset + x * bytesPerPixel + 3]
                if alpha > 16 {
                    if x < minX { minX = x }
                    if x > maxX { maxX = x }
                    if y < minY { minY = y }
                    if y > maxY { maxY = y }
                }
            }
        }

        guard maxX > minX, maxY > minY else { return nil }
        let cropRect = CGRect(x: minX, y: minY, width: maxX - minX + 1, height: maxY - minY + 1)
        guard let cropped = cg.cropping(to: cropRect) else { return nil }
        return UIImage(cgImage: cropped)
    }
}
