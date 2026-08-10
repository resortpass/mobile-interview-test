//
//  RenderCheck.swift
//  DesignSystem
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

#if DEBUG
import SwiftUI

/// Draws a view and reports what came out, so a test can catch the failure that no compiler and no
/// unit test will: a screen that renders blank. Both real cases this caught — colours that resolved
/// to nothing, and a view drawn on a background of the same colour — produce a perfectly valid
/// build and an empty screen.
///
/// Not a snapshot comparison: no reference images, so nothing here breaks when a font ships a new
/// version. It asserts that something was drawn, and how much of it.
public enum RenderCheck {

    /// Renders at 1x and returns the distinct colours it produced, or `nil` if rendering failed.
    /// `ImageRenderer` draws a `ScrollView` as an empty box, so pass the content, not the scroller.
    @MainActor
    public static func colours(of view: some View, width: CGFloat, height: CGFloat? = nil) -> Set<UInt32>? {
        let renderer = ImageRenderer(content: view.frame(width: width, height: height))
        renderer.scale = 1

        #if canImport(UIKit)
        guard let cgImage = renderer.uiImage?.cgImage else {
            return nil
        }
        #else
        var rect = CGRect(x: 0, y: 0, width: width, height: height ?? 0)
        guard let cgImage = renderer.nsImage?.cgImage(forProposedRect: &rect, context: nil, hints: nil) else {
            return nil
        }
        #endif
        return palette(of: cgImage)
    }

    private static func palette(of image: CGImage) -> Set<UInt32>? {
        let width = image.width
        let height = image.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)

        guard let context = CGContext(
            data: &pixels,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return nil
        }
        context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))

        var colours = Set<UInt32>()
        for offset in stride(from: 0, to: pixels.count, by: 4) {
            let rgb = UInt32(pixels[offset]) << 16 | UInt32(pixels[offset + 1]) << 8 | UInt32(pixels[offset + 2])
            colours.insert(rgb)
        }
        return colours
    }
}

#endif
