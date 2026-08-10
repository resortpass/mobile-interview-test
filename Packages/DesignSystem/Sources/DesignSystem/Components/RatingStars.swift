//
//  RatingStars.swift
//  DesignSystem
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import SwiftUI

/// Five stars, filled to the nearest half — `4.7` reads as four filled and one half, the way the
/// design draws it. Presented as one accessibility element, because five separate stars announced
/// one by one is noise.
public struct RatingStars: View {

    private let rating: Double
    private let outOf = 5

    /// Stars grow with the reader's text size, but only to a point: five of them share a line with
    /// the rating, the review count and the location, and at accessibility sizes an uncapped star
    /// crowds all three off the screen.
    @ScaledMetric(relativeTo: .subheadline) private var scaled: CGFloat = 13

    private var size: CGFloat {
        min(scaled, 20)
    }

    public init(rating: Double) {
        self.rating = rating
    }

    public var body: some View {
        HStack(spacing: 1) {
            ForEach(0 ..< outOf, id: \.self) { index in
                Image(systemName: symbol(at: index))
                    .foregroundStyle(Palette.rating)
            }
        }
        .font(.system(size: size))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("rating.accessibility \(formatted)", bundle: .module))
    }

    /// Rounds to the nearest half so a star is never a sliver away from full.
    private func symbol(at index: Int) -> String {
        let filled = (rating * 2).rounded() / 2 - Double(index)
        if filled >= 1 {
            return "star.fill"
        }
        return filled >= 0.5 ? "star.leadinghalf.filled" : "star"
    }

    private var formatted: String {
        rating.formatted(.number.precision(.fractionLength(0 ... 1)))
    }
}

#if DEBUG
struct RatingStars_Previews: PreviewProvider {

    static var previews: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            ForEach([0, 0.4, 0.5, 2.5, 3.7, 4.2, 4.7, 5], id: \.self) { rating in
                HStack(spacing: Spacing.small) {
                    RatingStars(rating: rating)
                    Text(rating.formatted())
                        .font(Typography.detail)
                        .foregroundStyle(Palette.textSecondary)
                }
            }
        }
        .padding(Spacing.large)
        .previewLayout(.sizeThatFits)
        .previewDisplayName("Every half step")

        VStack(alignment: .leading, spacing: Spacing.medium) {
            RatingStars(rating: 4.7)
            RatingStars(rating: 4.7)
                .environment(\.sizeCategory, .accessibilityExtraExtraExtraLarge)
        }
        .padding(Spacing.large)
        .previewLayout(.sizeThatFits)
        .previewDisplayName("Capped at the largest text size")
    }
}

#endif
