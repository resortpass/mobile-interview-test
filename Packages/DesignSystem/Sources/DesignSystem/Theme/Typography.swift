//
//  Typography.swift
//  DesignSystem
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import SwiftUI

/// The type scale, expressed in terms of the system text styles so every size still responds to
/// Dynamic Type. The design's weights are applied on top rather than hard-coded point sizes.
public enum Typography {

    /// A hotel's name on its card.
    public static let cardTitle = Font.system(.title3, design: .default).weight(.bold)

    /// A place's name in a suggestion row.
    public static let rowTitle = Font.system(.body, design: .default)

    /// The part of a suggestion that matched what was typed.
    public static let rowTitleMatched = Font.system(.body, design: .default).weight(.semibold)

    /// Rating, review count, location — the line under a title.
    public static let detail = Font.system(.subheadline, design: .default)

    public static let sectionHeader = Font.system(.footnote, design: .default).weight(.semibold)

    public static let emptyStateTitle = Font.system(.headline, design: .default)

    public static let price = Font.system(.headline, design: .default).weight(.semibold)
}
