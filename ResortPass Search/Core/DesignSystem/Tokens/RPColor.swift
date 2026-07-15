import SwiftUI
import UIKit

/// Semantic color tokens. Dark-mode values for the spec's fixed colors
/// are RGB inversions, per design direction.
enum RPColor {
    // MARK: Text

    /// Spec "Text-primary" #22272A.
    static let textPrimary = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0xDD / 255, green: 0xD8 / 255, blue: 0xD5 / 255, alpha: 1)
            : UIColor(red: 0x22 / 255, green: 0x27 / 255, blue: 0x2A / 255, alpha: 1)
    })

    // Slightly darker than system .secondary, which lands at 4.48:1 on
    // white — just under WCAG AA's 4.5:1.
    static let textSecondary = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0xA2 / 255, green: 0xA9 / 255, blue: 0xB8 / 255, alpha: 1)
            : UIColor(red: 0x5E / 255, green: 0x66 / 255, blue: 0x73 / 255, alpha: 1)
    })

    /// Spec "Text-disabled" #AEB1BA.
    static let textDisabled = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0x51 / 255, green: 0x4E / 255, blue: 0x45 / 255, alpha: 1)
            : UIColor(red: 0xAE / 255, green: 0xB1 / 255, blue: 0xBA / 255, alpha: 1)
    })

    // MARK: Surfaces

    static let background = Color(uiColor: .systemBackground)
    static let surface = Color(uiColor: .secondarySystemBackground)
    static let fieldBorder = Color(uiColor: .separator)

    // MARK: Brand

    // ResortPass navy; dark mode lifts it to periwinkle because a
    // near-black tint vanishes on dark backgrounds.
    static let accent = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.71, green: 0.75, blue: 0.95, alpha: 1)
            : UIColor(red: 0.10, green: 0.12, blue: 0.24, alpha: 1)
    })

    static let rating = Color(uiColor: .label)

    // MARK: Favorite heart

    // Fixed rather than adaptive — the heart sits on photos, not on a
    // themed surface.
    static let heartFill = Color(
        red: 0x05 / 255, green: 0x10 / 255, blue: 0x2E / 255, opacity: 0x80 / 255
    )
    static let heartSelected = Color(
        red: 0xCC / 255, green: 0x08 / 255, blue: 0x08 / 255
    )
}
