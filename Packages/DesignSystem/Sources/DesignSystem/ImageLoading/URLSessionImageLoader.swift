//
//  URLSessionImageLoader.swift
//  DesignSystem
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import CoreGraphics
import ImageIO
#if canImport(UIKit)
import UIKit
#else
import AppKit

#endif

/// The fallback loader: `URLSession` and its shared `URLCache`, so it is not *un*cached, just
/// unremarkable — but it does downsample, because decoding a listing of photos at full size is how
/// a scrolling screen runs out of memory. `DesignSystemNuke` supplies the real one; this keeps
/// `DesignSystem` free of any dependency and gives previews something that works without wiring.
public struct URLSessionImageLoader: ImageLoading {

    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func image(for url: URL, targetSize: CGSize?) async throws -> PlatformImage? {
        let (data, _) = try await session.data(from: url)

        guard let targetSize, let downsampled = Self.downsample(data, to: targetSize) else {
            return PlatformImage(data: data)
        }
        return downsampled
    }

    /// Decodes straight to the size it will be drawn at. `ImageIO` builds the thumbnail from the
    /// file without ever materialising the full-size bitmap, so the peak cost is the small one.
    private static func downsample(_ data: Data, to size: CGSize) -> PlatformImage? {
        let options = [kCGImageSourceShouldCache: false] as CFDictionary

        guard let source = CGImageSourceCreateWithData(data as CFData, options) else {
            return nil
        }
        let maxPixels = Int(max(size.width, size.height) * scale)
        let thumbnailOptions = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixels,
        ] as CFDictionary

        guard let thumbnail = CGImageSourceCreateThumbnailAtIndex(source, 0, thumbnailOptions) else {
            return nil
        }
        #if canImport(UIKit)
        return UIImage(cgImage: thumbnail)
        #else
        return NSImage(cgImage: thumbnail, size: .zero)
        #endif
    }

    private static var scale: CGFloat {
        #if canImport(UIKit)
        UIScreen.main.scale
        #else
        NSScreen.main?.backingScaleFactor ?? 2
        #endif
    }
}
