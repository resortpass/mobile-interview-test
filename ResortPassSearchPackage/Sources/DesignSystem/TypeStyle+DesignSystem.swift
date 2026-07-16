import SwiftUI

// MARK: - Type styles

/// Semantic ResortPass typography token; apply it with `.typeStyle(_:)` to preserve Dynamic Type.
public struct TypeStyle: Sendable, Equatable {
    /// How a style's glyphs are sourced.
    public enum Face: Sendable, Equatable {
        /// A Dynamic Type-scaled system font.
        case system(Font.TextStyle)
        /// A Dynamic Type-scaled bundled brand font.
        case brand(BrandFont, size: CGFloat, relativeTo: Font.TextStyle)
        /// A Dynamic Type-scaled registered font.
        case custom(name: String, size: CGFloat, relativeTo: Font.TextStyle)
    }

    /// Font source.
    public var face: Face
    /// Requested weight, or the face's natural weight when `nil`.
    public var weight: Font.Weight?
    /// Letter spacing in points, or `nil` for the default.
    public var tracking: CGFloat?
    /// Extra line spacing, or `nil` for the default.
    public var lineSpacing: CGFloat?

    /// Creates a type style.
    public init(
        face: Face,
        weight: Font.Weight? = nil,
        tracking: CGFloat? = nil,
        lineSpacing: CGFloat? = nil,
    ) {
        self.face = face
        self.weight = weight
        self.tracking = tracking
        self.lineSpacing = lineSpacing
    }
}

// MARK: - Resolution

public extension TypeStyle {
    /// Resolves the font; the view modifier applies tracking and line spacing separately.
    var resolvedFont: Font {
        switch face {
        case .system(let textStyle):
            let font = Font.system(textStyle)
            return weight.map(font.weight) ?? font
        case .brand(let family, let size, let relativeTo):
            _ = BrandFontRegistration.token
            return .custom(family.postScriptName(for: weight), size: size, relativeTo: relativeTo)
        case .custom(let name, let size, let relativeTo):
            _ = BrandFontRegistration.token
            let font = Font.custom(name, size: size, relativeTo: relativeTo)
            return weight.map(font.weight) ?? font
        }
    }
}

// MARK: - Modifiers

public extension TypeStyle {
    /// Returns a copy with the given font weight.
    func weight(_ weight: Font.Weight) -> TypeStyle {
        var copy = self
        copy.weight = weight
        return copy
    }

    /// Returns a copy with bold weight.
    func bold() -> TypeStyle {
        weight(.bold)
    }

    /// Returns a copy with the given letter spacing, in points.
    func tracking(_ tracking: CGFloat) -> TypeStyle {
        var copy = self
        copy.tracking = tracking
        return copy
    }

    /// Returns a copy with the given line spacing.
    func lineSpacing(_ lineSpacing: CGFloat) -> TypeStyle {
        var copy = self
        copy.lineSpacing = lineSpacing
        return copy
    }
}

// MARK: - Semantic styles

/// Brand styles use Apple's base sizes so they follow the same Dynamic Type ramp.
public extension TypeStyle {
    /// Largest title text using Moulin.
    static var largeTitle: TypeStyle {
        TypeStyle(face: .brand(.moulin, size: 34, relativeTo: .largeTitle), tracking: -0.68)
    }

    /// Primary title text using Moulin.
    static var title: TypeStyle {
        TypeStyle(face: .brand(.moulin, size: 28, relativeTo: .title), tracking: -0.56)
    }

    /// Secondary title text using Basetica Medium.
    static var title2: TypeStyle {
        TypeStyle(face: .brand(.basetica, size: 22, relativeTo: .title2), weight: .medium, tracking: -0.44)
    }

    /// Tertiary title text using Basetica Medium.
    static var title3: TypeStyle {
        TypeStyle(face: .brand(.basetica, size: 20, relativeTo: .title3), weight: .medium, tracking: -0.4)
    }

    /// Emphasized section text using Basetica Medium.
    static var headline: TypeStyle {
        TypeStyle(face: .brand(.basetica, size: 17, relativeTo: .headline), weight: .medium)
    }

    /// Secondary text using Basetica.
    static var subheadline: TypeStyle {
        TypeStyle(face: .brand(.basetica, size: 15, relativeTo: .subheadline))
    }

    /// Body copy using Basetica.
    static var body: TypeStyle {
        TypeStyle(face: .brand(.basetica, size: 16, relativeTo: .body))
    }

    /// Callout text using Basetica.
    static var callout: TypeStyle {
        TypeStyle(face: .brand(.basetica, size: 16, relativeTo: .callout))
    }

    /// Footnote text using Basetica.
    static var footnote: TypeStyle {
        TypeStyle(face: .brand(.basetica, size: 13, relativeTo: .footnote))
    }

    /// Caption text using Basetica.
    static var caption: TypeStyle {
        TypeStyle(face: .brand(.basetica, size: 12, relativeTo: .caption))
    }

    /// Smallest caption text using Basetica.
    static var caption2: TypeStyle {
        TypeStyle(face: .brand(.basetica, size: 11, relativeTo: .caption2))
    }
}
