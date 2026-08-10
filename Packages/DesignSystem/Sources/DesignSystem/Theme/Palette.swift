//
//  Palette.swift
//  DesignSystem
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import SwiftUI

/// The colours of the design, named for their role rather than their hue, each with a light and a
/// dark value so the app follows the system appearance for free.
///
/// Defined in code rather than in an asset catalogue on purpose: `swift build` does not run
/// `actool`, so a catalogue is copied unprocessed into the bundle and every lookup silently
/// resolves to nothing outside an Xcode build. A palette that only exists in some builds is worse
/// than one that is a few more lines.
public enum Palette {

    /// Behind the content — the grey the cards sit on.
    public static let background = Color(light: 0xF2F2F4, dark: 0x000000)

    /// A card, a row, a sheet: anything that sits on `background`.
    public static let surface = Color(light: 0xFFFFFF, dark: 0x1C1C1E)

    public static let textPrimary = Color(light: 0x1A1A1A, dark: 0xFFFFFF)
    public static let textSecondary = Color(light: 0x6B6B70, dark: 0x9E9EA4)
    public static let separator = Color(light: 0xD8D8DC, dark: 0x38383A)

    /// Stars, filled and empty alike.
    public static let rating = Color(light: 0x1A1A1A, dark: 0xFFFFFF)

    public static let accent = Color(light: 0x1A6BFF, dark: 0x4C94FF)

    /// A control drawn on top of a photo: a translucent dark body under a white outline, so it
    /// reads against a pale sky and a dark building alike. Fixed rather than appearance-dependent —
    /// what it sits on is the photo, not the app's background.
    public static let overlayFill = Color.black.opacity(0.35)
    public static let overlayBezel = Color.white

    /// A saved hotel.
    public static let favorite = Color(light: 0xE23744, dark: 0xFF5C68)

    /// Stands in for an image that has not loaded yet.
    public static let placeholder = Color(light: 0xE8E8EB, dark: 0x2C2C2E)
}

extension Color {

    /// A colour that resolves against the current appearance, built the way each platform builds
    /// one so there is no third rendering path to keep in sync.
    init(light: UInt32, dark: UInt32) {
        #if canImport(UIKit)
        self.init(uiColor: UIColor { traits in
            UIColor(rgb: traits.userInterfaceStyle == .dark ? dark : light)
        })
        #else
        self.init(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            return NSColor(rgb: isDark ? dark : light)
        })
        #endif
    }
}

#if canImport(UIKit)
import UIKit

private extension UIColor {

    convenience init(rgb: UInt32) {
        self.init(
            red: CGFloat((rgb >> 16) & 0xFF) / 255,
            green: CGFloat((rgb >> 8) & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255,
            alpha: 1
        )
    }
}
#else
import AppKit

private extension NSColor {

    convenience init(rgb: UInt32) {
        self.init(
            srgbRed: CGFloat((rgb >> 16) & 0xFF) / 255,
            green: CGFloat((rgb >> 8) & 0xFF) / 255,
            blue: CGFloat(rgb & 0xFF) / 255,
            alpha: 1
        )
    }
}

#endif
