import SwiftUI
import UIKit

enum RPTypography {
    static let screenTitle = Font.headline
    static let rowTitle = Font.body

    // MARK: Brand text styles (Basetica)

    static var brandBody: Font {
        brandFont(named: "Basetica-Regular", size: 14, fallbackWeight: .regular)
    }

    static var brandBodyMedium: Font {
        brandFont(named: "Basetica-Medium", size: 14, fallbackWeight: .medium)
    }

    static var brandTitle: Font {
        brandFont(named: "Basetica-Medium", size: 16, fallbackWeight: .medium, relativeTo: .callout)
    }

    static var brandCaption: Font {
        brandFont(named: "Basetica-Regular", size: 12, fallbackWeight: .regular, relativeTo: .caption)
    }

    // MARK: Semantic aliases

    static var searchField: Font { brandBody }
    static var suggestion: Font { brandBody }
    static var suggestionMatch: Font { brandBodyMedium }
    static var hotelCardTitle: Font { brandTitle }
    static var hotelRating: Font { brandBody }
    static var hotelLocation: Font { brandBody }
    static var hotelPrice: Font { brandBodyMedium }

    // Uses the licensed brand font when its files are bundled (see
    // BrandFonts), otherwise the closest system style at a matching
    // weight. `relativeTo` keeps Dynamic Type scaling either way.
    private static func brandFont(
        named name: String,
        size: CGFloat,
        fallbackWeight: Font.Weight,
        relativeTo textStyle: Font.TextStyle = .subheadline
    ) -> Font {
        if UIFont(name: name, size: size) != nil {
            return .custom(name, size: size, relativeTo: textStyle)
        }
        return .system(textStyle).weight(fallbackWeight)
    }

    static let metadata = Font.subheadline
    static let stateTitle = Font.headline
    static let stateBody = Font.subheadline
}
