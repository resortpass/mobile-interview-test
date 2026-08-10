//
//  PlaceRow.swift
//  SearchFeature
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import SwiftUI
import DesignSystem
import Models

/// One suggestion: a pin for a place, a building for a hotel, and the name with the matched part
/// emphasised.
struct PlaceRow: View {

    let place: Place
    let matching: String

    /// Scales with the reader's text size, so the glyph does not shrink beside the name.
    @ScaledMetric(relativeTo: .body) private var iconSize = Size.rowIcon

    var body: some View {
        HStack(spacing: Spacing.medium) {
            Image(systemName: place.type == "hotel" ? "building" : "mappin.and.ellipse")
                .font(.system(size: iconSize * 0.8))
                .foregroundStyle(Palette.textPrimary)
                .frame(width: iconSize)
                /// Decorative: the name that follows says everything the pin does.
                .accessibilityHidden(true)

            HighlightedText(place.name, match: matching)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, Spacing.large)
        .padding(.vertical, Spacing.medium)
        .contentShape(Rectangle())
    }
}

#if DEBUG
/// The row on its own, including what breaks it: a long name, no match to emphasise, a hotel
/// rather than a city, and the largest text size.
struct PlaceRow_Previews: PreviewProvider {

    static var previews: some View {
        rows
            .previewDisplayName("Rows")

        rows
            .environment(\.sizeCategory, .accessibilityExtraLarge)
            .previewDisplayName("Rows — largest text size")
    }

    private static var rows: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            PlaceRow(place: Fixtures.miami, matching: "miami")
            PlaceRow(place: Fixtures.miamiAirportMarriott, matching: "miami")
            PlaceRow(place: Fixtures.saintGeorges, matching: "")
            PlaceRow(place: longNamed, matching: "beach")
        }
        .background(Palette.surface)
        .previewLayout(.sizeThatFits)
    }

    private static let longNamed = Place(
        id: 999,
        name: "Sunny Isles Beach and the Very Long Municipality Name, Florida",
        latitude: 25.94,
        longitude: -80.12,
        type: "city"
    )
}

#endif
