import SwiftUI

/// Semantic typography.
///
/// Every token is derived from a system text style, so the whole app scales
/// with Dynamic Type for free. Features reference roles ("price", "card title"),
/// never raw sizes.
extension Font {
    /// Screen-level titles ("Find your daycation").
    static let rpScreenTitle = Font.title.weight(.bold)
    /// Section / card titles (hotel name).
    static let rpCardTitle = Font.headline
    /// Primary row text (place name).
    static let rpRowTitle = Font.body.weight(.medium)
    /// Standard body copy.
    static let rpBody = Font.body
    /// Supporting copy under titles.
    static let rpSubheadline = Font.subheadline
    /// Small annotations: ratings, locations, chips.
    static let rpCaption = Font.caption
    /// Prominent price display; monospaced digits keep columns stable.
    static let rpPrice = Font.title3.weight(.bold).monospacedDigit()
}
