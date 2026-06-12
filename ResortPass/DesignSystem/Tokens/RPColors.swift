import SwiftUI
import UIKit

/// Semantic color palette.
///
/// Every token adapts to light/dark automatically — either by wrapping a system
/// semantic color or via an explicit dynamic provider — so features never deal
/// with raw color values or appearance checks.
extension Color {
    // MARK: Surfaces

    static let rpBackground = Color(.systemGroupedBackground)
    static let rpSurface = Color(.secondarySystemGroupedBackground)
    static let rpImagePlaceholder = Color(.tertiarySystemFill)

    // MARK: Content

    static let rpTextPrimary = Color(.label)
    static let rpTextSecondary = Color(.secondaryLabel)
    static let rpTextTertiary = Color(.tertiaryLabel)
    static let rpSeparator = Color(.separator)

    // MARK: Brand

    /// ResortPass lagoon teal, tuned per appearance to keep AA contrast on
    /// both surfaces (darker in light mode, brighter in dark mode).
    static let rpBrand = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.38, green: 0.78, blue: 0.80, alpha: 1)
            : UIColor(red: 0.03, green: 0.40, blue: 0.43, alpha: 1)
    })

    /// Text/icons placed on top of `rpBrand` fills.
    static let rpOnBrand = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.04, green: 0.15, blue: 0.16, alpha: 1)
            : .white
    })

    /// Star rating accent.
    static let rpRating = Color(.systemOrange)
}
