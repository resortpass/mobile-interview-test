import SwiftUI

/// Semantic ResortPass colors backed by light/dark asset variants.
public struct ResortPassPalette: Sendable {
    // MARK: Backgrounds

    public var backgroundPrimary: Color {
        color("backgroundPrimary")
    }

    public var backgroundSecondary: Color {
        color("backgroundSecondary")
    }

    public var surface: Color {
        color("surface")
    }

    // MARK: Text

    public var textPrimary: Color {
        color("textPrimary")
    }

    public var textSecondary: Color {
        color("textSecondary")
    }

    /// Decorative text only; the light variant is a 3:1-contrast color.
    public var textTertiary: Color {
        color("textTertiary")
    }

    public var textOnBrand: Color {
        color("textOnBrand")
    }

    // MARK: Brand & accents

    public var brandPrimary: Color {
        color("brandPrimary")
    }

    /// Foreground-only promotional accent; do not place white text over it.
    public var accent: Color {
        color("accent")
    }

    public var accentSoft: Color {
        color("accentSoft")
    }

    /// Premium badge text paired with `premiumBackground`.
    public var premiumText: Color {
        color("premiumText")
    }

    /// Premium badge fill paired with `premiumText`.
    public var premiumBackground: Color {
        color("premiumBackground")
    }

    public var rating: Color {
        color("rating")
    }

    // MARK: Lines & fills

    public var border: Color {
        color("border")
    }

    public var separator: Color {
        color("separator")
    }

    public var fillSubtle: Color {
        color("fillSubtle")
    }

    private func color(_ name: String) -> Color {
        Color(name, bundle: .module)
    }
}

public extension Color {
    /// Concrete Color namespace for ResortPass tokens.
    static var resortPass: ResortPassPalette {
        ResortPassPalette()
    }
}

public extension ShapeStyle where Self == Color {
    /// ShapeStyle namespace for ResortPass color tokens.
    static var resortPass: ResortPassPalette {
        ResortPassPalette()
    }
}
