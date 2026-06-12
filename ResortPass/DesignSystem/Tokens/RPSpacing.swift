import CoreGraphics

/// Spacing scale (4pt grid). Features compose layouts exclusively from these
/// steps so spacing stays consistent across screens.
nonisolated enum RPSpacing {
    /// 4pt
    static let xxs: CGFloat = 4
    /// 8pt
    static let xs: CGFloat = 8
    /// 12pt
    static let sm: CGFloat = 12
    /// 16pt
    static let md: CGFloat = 16
    /// 24pt
    static let lg: CGFloat = 24
    /// 32pt
    static let xl: CGFloat = 32
}

/// Corner radius scale.
nonisolated enum RPRadius {
    /// Small inline elements: chips, badges.
    static let chip: CGFloat = 6
    /// Controls: text fields, buttons.
    static let control: CGFloat = 12
    /// Surfaces: cards, sheets.
    static let card: CGFloat = 16
}
