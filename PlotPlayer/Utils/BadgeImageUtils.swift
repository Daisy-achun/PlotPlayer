//
//  BadgeImageUtils.swift
//  PlotPlayer
//
//  勋章图片统一裁剪：自动去掉透明边缘，再按统一圆形尺寸展示
//

import UIKit

/// 勋章图片缓存：避免在动画过程中重复做像素级抠图造成卡顿
enum BadgeImageCache {
    private static var cache: [String: UIImage] = [:]

    static func croppedBadge(named name: String) -> UIImage? {
        if let cached = cache[name] {
            return cached
        }
        guard let original = UIImage(named: name) else { return nil }
        let processed = original.croppedToContent() ?? original
        cache[name] = processed
        return processed
    }
}

extension UIImage {
    /// 裁掉透明边缘，返回紧贴内容的方形图
    func croppedToContent() -> UIImage? {
        guard let cgImage = self.cgImage else { return nil }
        let width = cgImage.width
        let height = cgImage.height
        let bytesPerPixel = 4
        let bytesPerRow = bytesPerPixel * width
        let bitsPerComponent = 8

        guard let data = calloc(height * width * 4, MemoryLayout<UInt8>.size) else { return nil }
        defer { free(data) }

        guard let ctx = CGContext(
            data: data,
            width: width,
            height: height,
            bitsPerComponent: bitsPerComponent,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }

        ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))

        guard let buffer = ctx.data?.assumingMemoryBound(to: UInt8.self) else { return nil }

        var minX = width
        var maxX: Int = 0
        var minY = height
        var maxY: Int = 0

        for y in 0..<height {
            for x in 0..<width {
                let idx = y * bytesPerRow + x * bytesPerPixel
                let alpha = buffer[idx + 3]
                if alpha > 5 { // 略过极小透明
                    if x < minX { minX = x }
                    if x > maxX { maxX = x }
                    if y < minY { minY = y }
                    if y > maxY { maxY = y }
                }
            }
        }

        if minX > maxX || minY > maxY {
            return self
        }

        let cropRect = CGRect(
            x: minX,
            y: minY,
            width: maxX - minX + 1,
            height: maxY - minY + 1
        )

        guard let croppedCg = cgImage.cropping(to: cropRect) else { return nil }
        return UIImage(cgImage: croppedCg, scale: scale, orientation: imageOrientation)
    }
}

