//
//  Metrics.swift
//  DesignSystem
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import SwiftUI

/// The spacing scale. Everything in the design lands on one of these, so layouts stay on a
/// rhythm instead of accumulating one-off paddings.
public enum Spacing {

    public static let xSmall: CGFloat = 4
    public static let small: CGFloat = 8
    public static let medium: CGFloat = 12
    public static let large: CGFloat = 16
    public static let xLarge: CGFloat = 24
    public static let xxLarge: CGFloat = 32
}

/// Corner radii, named for what they round.
public enum Radius {

    public static let image: CGFloat = 12
    public static let card: CGFloat = 12
    public static let control: CGFloat = 10
}

/// Fixed sizes the design calls for.
public enum Size {

    /// The hotel photo's aspect ratio in the listing — a wide 4:3.
    public static let cardImageAspect: CGFloat = 4 / 3

    /// Row icons, so text and glyph share a baseline.
    public static let rowIcon: CGFloat = 22

    /// The smallest comfortable touch target, from the Human Interface Guidelines.
    public static let tapTarget: CGFloat = 44
}
