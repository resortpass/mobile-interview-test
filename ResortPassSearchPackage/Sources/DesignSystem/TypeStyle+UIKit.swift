import SwiftUI

#if canImport(UIKit)
import UIKit

// MARK: - UIKit bridging

public extension TypeStyle {
    /// UIKit attributes used to brand APIs such as the iOS 16 navigation-bar appearance.
    var textAttributes: [NSAttributedString.Key: Any] {
        var attributes: [NSAttributedString.Key: Any] = [.font: resolvedUIFont]
        if let tracking {
            attributes[.kern] = tracking
        }
        if let lineSpacing {
            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.lineSpacing = lineSpacing
            attributes[.paragraphStyle] = paragraphStyle
        }
        return attributes
    }

    /// Resolves a Dynamic Type-scaled UIKit font; appearance proxies do not live-rescale existing bars.
    var resolvedUIFont: UIFont {
        switch face {
        case .system(let textStyle):
            let font = UIFont.preferredFont(forTextStyle: textStyle.uiKitTextStyle)
            guard let weight else { return font }
            // The preferred font is already scaled; apply weight at its resolved size.
            return .systemFont(ofSize: font.pointSize, weight: weight.uiKitWeight)
        case .brand(let family, let size, let relativeTo):
            _ = BrandFontRegistration.token
            let font = UIFont(name: family.postScriptName(for: weight), size: size)
            return scaled(font, relativeTo: relativeTo)
        case .custom(let name, let size, let relativeTo):
            _ = BrandFontRegistration.token
            return scaled(weighted(UIFont(name: name, size: size), size: size), relativeTo: relativeTo)
        }
    }

    /// Scales a registered font or falls back to the preferred system font.
    private func scaled(_ font: UIFont?, relativeTo textStyle: Font.TextStyle) -> UIFont {
        let uiTextStyle = textStyle.uiKitTextStyle
        guard let font else { return .preferredFont(forTextStyle: uiTextStyle) }
        return UIFontMetrics(forTextStyle: uiTextStyle).scaledFont(for: font)
    }

    /// Applies the style's weight as a descriptor trait to custom fonts.
    private func weighted(_ font: UIFont?, size: CGFloat) -> UIFont? {
        guard let font, let weight else { return font }
        let descriptor = font.fontDescriptor.addingAttributes([
            .traits: [UIFontDescriptor.TraitKey.weight: weight.uiKitWeight],
        ])
        return UIFont(descriptor: descriptor, size: size)
    }
}

private extension Font.TextStyle {
    /// UIKit counterpart for this SwiftUI text style.
    var uiKitTextStyle: UIFont.TextStyle {
        switch self {
        case .largeTitle: .largeTitle
        case .title: .title1
        case .title2: .title2
        case .title3: .title3
        case .headline: .headline
        case .subheadline: .subheadline
        case .body: .body
        case .callout: .callout
        case .footnote: .footnote
        case .caption: .caption1
        case .caption2: .caption2
        default: .body
        }
    }
}

private extension Font.Weight {
    /// UIKit counterpart for this SwiftUI weight.
    var uiKitWeight: UIFont.Weight {
        switch self {
        case .ultraLight: .ultraLight
        case .thin: .thin
        case .light: .light
        case .regular: .regular
        case .medium: .medium
        case .semibold: .semibold
        case .bold: .bold
        case .heavy: .heavy
        case .black: .black
        default: .regular
        }
    }
}
#endif
