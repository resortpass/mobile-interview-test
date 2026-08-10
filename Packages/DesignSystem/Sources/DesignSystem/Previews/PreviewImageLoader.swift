//
//  PreviewImageLoader.swift
//  DesignSystem
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

#if DEBUG
import Foundation

#if canImport(UIKit)
import UIKit
#else
import AppKit

#endif

/// Draws a placeholder photo instead of fetching one, so previews render the same picture every
/// time, offline, with no sample images shipped anywhere. The colour is derived from the URL, so
/// a given hotel keeps its own shade across previews.
public struct PreviewImageLoader: ImageLoading {

    private let size: CGSize
    private let delay: Duration?

    /// Pass a `delay` to hold the placeholder on screen and preview the loading state.
    public init(size: CGSize = CGSize(width: 600, height: 450), delay: Duration? = nil) {
        self.size = size
        self.delay = delay
    }

    public func image(for url: URL, targetSize: CGSize?) async throws -> PlatformImage? {
        if let delay {
            try await Task.sleep(for: delay)
        }
        return Self.gradient(seed: url.absoluteString.hashValue, size: size)
    }

    private static func gradient(seed: Int, size: CGSize) -> PlatformImage? {
        let hue = Double(abs(seed) % 360) / 360
        #if canImport(UIKit)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            draw(in: context.cgContext, size: size, hue: hue)
        }
        #else
        let image = NSImage(size: size)
        image.lockFocus()
        defer { image.unlockFocus() }
        guard let context = NSGraphicsContext.current?.cgContext else {
            return nil
        }
        draw(in: context, size: size, hue: hue)
        return image
        #endif
    }

    private static func draw(in context: CGContext, size: CGSize, hue: Double) {
        let colors = [
            CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: rgb(hue: hue, brightness: 0.85))!,
            CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: rgb(hue: hue, brightness: 0.55))!,
        ]
        guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                        colors: colors as CFArray,
                                        locations: [0, 1]) else {
            return
        }
        context.drawLinearGradient(
            gradient,
            start: .zero,
            end: CGPoint(x: size.width, y: size.height),
            options: []
        )
    }

    /// A cheap HSB-to-RGB, so the fixture target needs no colour framework of its own.
    private static func rgb(hue: Double, brightness: Double) -> [CGFloat] {
        let sector = hue * 6
        let offset = sector - sector.rounded(.down)
        let p = brightness * (1 - 0.45)
        let q = brightness * (1 - 0.45 * offset)
        let t = brightness * (1 - 0.45 * (1 - offset))
        let channels: [Double]
        switch Int(sector) % 6 {
        case 0: channels = [brightness, t, p]
        case 1: channels = [q, brightness, p]
        case 2: channels = [p, brightness, t]
        case 3: channels = [p, q, brightness]
        case 4: channels = [t, p, brightness]
        default: channels = [brightness, p, q]
        }
        return channels.map { CGFloat($0) } + [1]
    }
}

#endif
