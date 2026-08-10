//
//  DownsamplingTests.swift
//  DesignSystemTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import XCTest
import ImageIO
import CoreGraphics

@testable import DesignSystem

/// A decoded bitmap costs width × height × 4 bytes no matter how well the JPEG compressed. The
/// listing's photos are ~1111×740 — 3.3 MB each once decoded — and a page holds thirty of them.
final class DownsamplingTests: XCTestCase {

    private let fullSize = CGSize(width: 1111, height: 740)

    /// Where the saving actually is. A full-width card is 358pt, so at 2x it needs 716px and at 3x
    /// it needs 1074px — and the listing's photos are only 1111px wide to begin with. Downsampling
    /// halves the cost on a 2x phone and does nothing on a 3x one, where the source is already
    /// smaller than the card wants. Worth knowing before claiming it as an optimisation.
    func testDownsamplingHalvesTheCostOnA2xScreen_andIsANoOpOn3x() throws {
        let card = CGSize(width: 358, height: 268)
        let whole = bitmapBytes(fullSize)

        let atTwoX = bitmapBytes(CGSize(width: card.width * 2, height: card.height * 2))
        XCTAssertLessThan(atTwoX, whole / 2, "2x should be under half the full decode")

        let atThreeX = bitmapBytes(CGSize(width: card.width * 3, height: card.height * 3))
        XCTAssertGreaterThan(atThreeX, whole, "3x wants more pixels than the source has")
    }

    /// Which is why the decoder is the right place for the cap: it never upscales, so the cost is
    /// whichever is smaller of the source and the box. On 3x that is the source, unchanged; on 2x
    /// it is the box, halved. One code path, correct on both.
    func testTheDecodeNeverCostsMoreThanTheSource() throws {
        let source = try XCTUnwrap(CGImageSourceCreateWithData(jpeg(fullSize) as CFData, nil))
        let options = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceThumbnailMaxPixelSize: 4000,
        ] as CFDictionary
        let thumbnail = try XCTUnwrap(CGImageSourceCreateThumbnailAtIndex(source, 0, options))

        XCTAssertEqual(thumbnail.width, Int(fullSize.width), "asking for more than the file has does not upscale")
    }

    /// The thumbnail decoder honours the cap it is given, which is what makes the saving real
    /// rather than theoretical.
    func testTheDecoderProducesAnImageNoLargerThanTheCap() throws {
        let source = try XCTUnwrap(CGImageSourceCreateWithData(jpeg(fullSize) as CFData, nil))
        let options = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceThumbnailMaxPixelSize: 716,
        ] as CFDictionary
        let thumbnail = try XCTUnwrap(CGImageSourceCreateThumbnailAtIndex(source, 0, options))

        XCTAssertLessThanOrEqual(max(thumbnail.width, thumbnail.height), 716)
        XCTAssertGreaterThan(max(thumbnail.width, thumbnail.height), 600, "it did not just give up and shrink")
    }

    private func bitmapBytes(_ size: CGSize) -> Int {
        Int(size.width) * Int(size.height) * 4
    }

    /// A real JPEG of the listing's dimensions, built rather than bundled.
    private func jpeg(_ size: CGSize) -> Data {
        let context = CGContext(
            data: nil,
            width: Int(size.width),
            height: Int(size.height),
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        )
        context?.setFillColor(CGColor(red: 0.2, green: 0.5, blue: 0.8, alpha: 1))
        context?.fill(CGRect(origin: .zero, size: size))

        let image = context?.makeImage()
        let data = NSMutableData()
        let destination = CGImageDestinationCreateWithData(data, "public.jpeg" as CFString, 1, nil)
        if let image, let destination {
            CGImageDestinationAddImage(destination, image, nil)
            CGImageDestinationFinalize(destination)
        }
        return data as Data
    }
}
