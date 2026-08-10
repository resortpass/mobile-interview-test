//
//  PaletteTests.swift
//  DesignSystemTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import XCTest
import SwiftUI

@testable import DesignSystem

final class PaletteTests: XCTestCase {

    /// A colour that fails to resolve renders as nothing rather than failing to build, which is how
    /// a whole screen goes blank without a single error — so resolve them.
    func testEveryColourResolves_andDiffersBetweenAppearances() throws {
        let colours: [(String, Color)] = [
            ("background", Palette.background),
            ("surface", Palette.surface),
            ("textPrimary", Palette.textPrimary),
            ("textSecondary", Palette.textSecondary),
            ("separator", Palette.separator),
            ("rating", Palette.rating),
            ("accent", Palette.accent),
            ("placeholder", Palette.placeholder),
            ("favorite", Palette.favorite),
        ]

        for (name, colour) in colours {
            let light = try XCTUnwrap(colour.components(dark: false), name)
            let dark = try XCTUnwrap(colour.components(dark: true), name)
            XCTAssertNotEqual(light, dark, "\(name) is the same in both appearances")
        }
    }

    /// Text on its background has to stay legible; this catches a palette edit that inverts one
    /// side and not the other.
    func testTextContrastsWithItsBackground_inBothAppearances() throws {
        for dark in [false, true] {
            let text = try XCTUnwrap(Palette.textPrimary.components(dark: dark))
            let surface = try XCTUnwrap(Palette.surface.components(dark: dark))
            let difference = zip(text, surface).map { abs($0 - $1) }.reduce(0, +)
            XCTAssertGreaterThan(difference, 1.5, "text and surface are too close in \(dark ? "dark" : "light")")
        }
    }
}

private extension Color {

    /// Resolves the colour for one appearance, as red/green/blue.
    func components(dark: Bool) -> [CGFloat]? {
        #if canImport(UIKit)
        let traits = UITraitCollection(userInterfaceStyle: dark ? .dark : .light)
        var (r, g, b, a): (CGFloat, CGFloat, CGFloat, CGFloat) = (0, 0, 0, 0)
        guard UIColor(self).resolvedColor(with: traits).getRed(&r, green: &g, blue: &b, alpha: &a) else {
            return nil
        }
        return [r, g, b]
        #else
        let appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
        var components: [CGFloat]?
        appearance?.performAsCurrentDrawingAppearance {
            components = NSColor(self).usingColorSpace(.sRGB).map {
                [$0.redComponent, $0.greenComponent, $0.blueComponent]
            }
        }
        return components
        #endif
    }
}
