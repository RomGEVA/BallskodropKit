import UIKit

// MARK: - UIImage Extensions
extension UIImage {
    convenience init?(color: UIColor, size: CGSize = CGSize(width: 1, height: 1)) {
        let rect = CGRect(origin: .zero, size: size)
        UIGraphicsBeginImageContextWithOptions(rect.size, false, 0.0)
        color.setFill()
        UIRectFill(rect)
        let image = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        guard let cgImage = image?.cgImage else { return nil }
        self.init(cgImage: cgImage)
    }

    static func beautifulBrickImage(size: CGSize, colors: [CGColor]) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)
        let cornerRadius = size.height / 3.0
        return renderer.image { context in
            let cgContext = context.cgContext
            let rect = CGRect(origin: .zero, size: size)
            
            let path = UIBezierPath(roundedRect: rect, cornerRadius: cornerRadius).cgPath
            cgContext.addPath(path)
            cgContext.clip()
            
            let colorSpace = CGColorSpaceCreateDeviceRGB()
            let gradient = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: [0.0, 1.0])!
            cgContext.drawLinearGradient(gradient, start: CGPoint(x: size.width / 2, y: 0), end: CGPoint(x: size.width / 2, y: size.height), options: [])
            
            cgContext.resetClip()
            
            let highlightRect = rect.insetBy(dx: 2, dy: 2)
            let highlightPath = UIBezierPath(roundedRect: highlightRect, cornerRadius: cornerRadius).cgPath
            cgContext.addPath(highlightPath)
            cgContext.setStrokeColor(UIColor.white.withAlphaComponent(0.5).cgColor)
            cgContext.setLineWidth(1.5)
            
            cgContext.saveGState()
            cgContext.clip(to: CGRect(x: 0, y: 0, width: size.width, height: size.height / 2))
            cgContext.strokePath()
            cgContext.restoreGState()
            
            cgContext.addPath(path)
            cgContext.setStrokeColor(UIColor.black.withAlphaComponent(0.3).cgColor)
            cgContext.setLineWidth(1)
            cgContext.strokePath()
        }
    }

    static func gradientImage(from layer: CAGradientLayer) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: layer.bounds.size)
        return renderer.image { context in
            layer.render(in: context.cgContext)
        }
    }
} 