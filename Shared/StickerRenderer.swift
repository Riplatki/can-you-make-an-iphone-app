import UIKit

enum StickerRenderer {
    /// Renders a built-in sticker into a crisp transparent PNG UIImage with a die-cut white outline & soft shadow.
    static func renderBuiltIn(style: StickerStyle, pixelSize: CGFloat = 320) -> UIImage {
        let size = CGSize(width: pixelSize, height: pixelSize)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        format.opaque = false

        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        return renderer.image { context in
            let cg = context.cgContext
            cg.setAllowsAntialiasing(true)
            cg.setShouldAntialias(true)

            let inset = pixelSize * 0.11
            let cardRect = CGRect(
                x: inset,
                y: inset,
                width: pixelSize - inset * 2,
                height: pixelSize - inset * 2
            )
            let cornerRadius = cardRect.width * 0.28

            cg.saveGState()
            cg.translateBy(x: pixelSize / 2, y: pixelSize / 2)
            cg.rotate(by: CGFloat(style.rotationDegrees) * .pi / 180.0)
            cg.translateBy(x: -pixelSize / 2, y: -pixelSize / 2)

            // 1. Die-cut white outer sticker border with soft shadow
            let borderOutset = pixelSize * 0.042
            let outerRect = cardRect.insetBy(dx: -borderOutset, dy: -borderOutset)
            let outerPath = UIBezierPath(roundedRect: outerRect, cornerRadius: cornerRadius + borderOutset * 0.85)

            cg.saveGState()
            cg.setShadow(
                offset: CGSize(width: 0, height: pixelSize * 0.025),
                blur: pixelSize * 0.045,
                color: UIColor.black.withAlphaComponent(0.28).cgColor
            )
            UIColor.white.setFill()
            outerPath.fill()
            cg.restoreGState()

            // 2. Inner vibrant gradient card
            let cardPath = UIBezierPath(roundedRect: cardRect, cornerRadius: cornerRadius)
            cg.saveGState()
            cardPath.addClip()

            let topColor = UIColor(hex: style.topHex)
            let bottomColor = UIColor(hex: style.bottomHex)
            let colors = [topColor.cgColor, bottomColor.cgColor] as CFArray
            if let gradient = CGGradient(
                colorsSpace: CGColorSpaceCreateDeviceRGB(),
                colors: colors,
                locations: [0.0, 1.0]
            ) {
                cg.drawLinearGradient(
                    gradient,
                    start: CGPoint(x: cardRect.minX, y: cardRect.minY),
                    end: CGPoint(x: cardRect.maxX, y: cardRect.maxY),
                    options: []
                )
            }

            // Subtle glossy top highlight
            let highlightRect = CGRect(
                x: cardRect.minX - cardRect.width * 0.1,
                y: cardRect.minY - cardRect.height * 0.35,
                width: cardRect.width * 1.2,
                height: cardRect.height * 0.72
            )
            UIColor.white.withAlphaComponent(0.14).setFill()
            UIBezierPath(ovalIn: highlightRect).fill()
            cg.restoreGState()

            // 3. Center expressive emoji / symbol
            let emojiFontSize = cardRect.width * 0.48
            let emojiAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: emojiFontSize)
            ]
            let emojiStr = NSAttributedString(string: style.symbol, attributes: emojiAttrs)
            let emojiSize = emojiStr.size()
            let emojiOrigin = CGPoint(
                x: cardRect.midX - emojiSize.width / 2,
                y: cardRect.minY + cardRect.height * 0.08
            )
            emojiStr.draw(at: emojiOrigin)

            // 4. Punchy caption pill at bottom
            if !style.caption.isEmpty {
                let captionFont = roundedHeavyFont(size: cardRect.width * 0.145)
                let paragraph = NSMutableParagraphStyle()
                paragraph.alignment = .center

                let captionAttrs: [NSAttributedString.Key: Any] = [
                    .font: captionFont,
                    .foregroundColor: UIColor.black.withAlphaComponent(0.88),
                    .paragraphStyle: paragraph
                ]
                let textSize = (style.caption as NSString).size(withAttributes: captionAttrs)
                let pillPadX = cardRect.width * 0.09
                let pillPadY = cardRect.height * 0.032
                let pillWidth = min(cardRect.width * 0.94, textSize.width + pillPadX * 2)
                let pillHeight = textSize.height + pillPadY * 2
                let pillRect = CGRect(
                    x: cardRect.midX - pillWidth / 2,
                    y: cardRect.maxY - pillHeight - cardRect.height * 0.075,
                    width: pillWidth,
                    height: pillHeight
                )

                let pillPath = UIBezierPath(roundedRect: pillRect, cornerRadius: pillHeight / 2)
                UIColor(hex: style.accentHex).setFill()
                pillPath.fill()

                UIColor.white.withAlphaComponent(0.95).setStroke()
                pillPath.lineWidth = pixelSize * 0.012
                pillPath.stroke()

                let textDrawRect = CGRect(
                    x: pillRect.minX + pillPadX * 0.5,
                    y: pillRect.midY - textSize.height / 2,
                    width: pillRect.width - pillPadX,
                    height: textSize.height
                )
                (style.caption as NSString).draw(in: textDrawRect, withAttributes: captionAttrs)
            }

            cg.restoreGState()
        }
    }

    /// Wraps a custom photo or cutout image in a die-cut white sticker border with an optional caption pill.
    static func composeCustomSticker(
        from sourceImage: UIImage,
        caption: String,
        addWhiteBorder: Bool,
        pixelSize: CGFloat = 512
    ) -> UIImage {
        let size = CGSize(width: pixelSize, height: pixelSize)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        format.opaque = false

        let renderer = UIGraphicsImageRenderer(size: size, format: format)
        return renderer.image { context in
            let cg = context.cgContext
            cg.setAllowsAntialiasing(true)
            cg.setShouldAntialias(true)

            let inset = pixelSize * 0.08
            let maxRect = CGRect(
                x: inset,
                y: inset,
                width: pixelSize - inset * 2,
                height: pixelSize - inset * 2
            )

            let aspect = sourceImage.size.width / max(sourceImage.size.height, 1)
            let drawRect: CGRect
            if aspect > 1 {
                let h = maxRect.width / aspect
                drawRect = CGRect(x: maxRect.minX, y: maxRect.midY - h / 2, width: maxRect.width, height: h)
            } else {
                let w = maxRect.height * aspect
                drawRect = CGRect(x: maxRect.midX - w / 2, y: maxRect.minY, width: w, height: maxRect.height)
            }

            if addWhiteBorder {
                let bordered = applyStickerOutline(to: sourceImage, drawRect: drawRect, canvasSize: size, outlineWidth: pixelSize * 0.028)
                bordered.draw(in: CGRect(origin: .zero, size: size))
            } else {
                let clipPath = UIBezierPath(roundedRect: drawRect, cornerRadius: pixelSize * 0.08)
                cg.saveGState()
                clipPath.addClip()
                sourceImage.draw(in: drawRect)
                cg.restoreGState()
            }

            let trimmed = caption.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                let font = roundedHeavyFont(size: pixelSize * 0.088)
                let attrs: [NSAttributedString.Key: Any] = [
                    .font: font,
                    .foregroundColor: UIColor.black
                ]
                let upper = trimmed.uppercased()
                let textSize = (upper as NSString).size(withAttributes: attrs)
                let padX = pixelSize * 0.055
                let padY = pixelSize * 0.024
                let pillW = min(pixelSize * 0.88, textSize.width + padX * 2)
                let pillH = textSize.height + padY * 2
                let pillRect = CGRect(
                    x: (pixelSize - pillW) / 2,
                    y: pixelSize - pillH - pixelSize * 0.06,
                    width: pillW,
                    height: pillH
                )

                cg.saveGState()
                cg.setShadow(
                    offset: CGSize(width: 0, height: pixelSize * 0.014),
                    blur: pixelSize * 0.028,
                    color: UIColor.black.withAlphaComponent(0.28).cgColor
                )
                let pillPath = UIBezierPath(roundedRect: pillRect, cornerRadius: pillH / 2)
                UIColor.white.setFill()
                pillPath.fill()
                cg.restoreGState()

                let textRect = CGRect(
                    x: pillRect.midX - min(textSize.width, pillW - padX) / 2,
                    y: pillRect.midY - textSize.height / 2,
                    width: min(textSize.width, pillW - padX),
                    height: textSize.height
                )
                (upper as NSString).draw(in: textRect, withAttributes: attrs)
            }
        }
    }

    private static func applyStickerOutline(
        to image: UIImage,
        drawRect: CGRect,
        canvasSize: CGSize,
        outlineWidth: CGFloat
    ) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.0
        format.opaque = false

        // Create a white silhouette of the source image
        let silhouetteRenderer = UIGraphicsImageRenderer(size: drawRect.size, format: format)
        let whiteSilhouette = silhouetteRenderer.image { ctx in
            let rect = CGRect(origin: .zero, size: drawRect.size)
            image.draw(in: rect)
            ctx.cgContext.setBlendMode(.sourceIn)
            UIColor.white.setFill()
            ctx.cgContext.fill(rect)
        }

        let finalRenderer = UIGraphicsImageRenderer(size: canvasSize, format: format)
        return finalRenderer.image { ctx in
            let cg = ctx.cgContext
            // Stamp white silhouette in a ring to create a clean die-cut outline around arbitrary alpha shapes
            cg.saveGState()
            cg.setShadow(
                offset: CGSize(width: 0, height: outlineWidth * 0.4),
                blur: outlineWidth * 0.9,
                color: UIColor.black.withAlphaComponent(0.25).cgColor
            )
            let steps = 16
            for i in 0..<steps {
                let angle = (CGFloat(i) / CGFloat(steps)) * .pi * 2
                let dx = cos(angle) * outlineWidth
                let dy = sin(angle) * outlineWidth
                whiteSilhouette.draw(in: drawRect.offsetBy(dx: dx, dy: dy))
            }
            cg.restoreGState()

            // Fill inner gaps cleanly and draw crisp foreground image on top
            whiteSilhouette.draw(in: drawRect)
            image.draw(in: drawRect)
        }
    }

    private static func roundedHeavyFont(size: CGFloat) -> UIFont {
        let base = UIFont.systemFont(ofSize: size, weight: .heavy)
        if let descriptor = base.fontDescriptor.withDesign(.rounded) {
            return UIFont(descriptor: descriptor, size: size)
        }
        return base
    }
}

extension UIColor {
    convenience init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var value: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&value)

        let r, g, b: CGFloat
        switch cleaned.count {
        case 6:
            r = CGFloat((value >> 16) & 0xFF) / 255.0
            g = CGFloat((value >> 8) & 0xFF) / 255.0
            b = CGFloat(value & 0xFF) / 255.0
        default:
            r = 0.2; g = 0.2; b = 0.25
        }
        self.init(red: r, green: g, blue: b, alpha: 1.0)
    }
}
