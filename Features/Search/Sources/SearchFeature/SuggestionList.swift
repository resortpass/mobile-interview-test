//
//  SuggestionList.swift
//  SearchFeature
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import SwiftUI
import DesignSystem
import Models

/// The suggestion list — recents and results are the same list with a different header and a
/// different thing to emphasise. `LazyVStack` in a `ScrollView` rather than `List`, which the brief
/// allows: the design's row has no separators or insets to override.
struct SuggestionList: View {

    let places: [Place]
    let matching: String
    let header: LocalizedStringKey?
    let onSelect: (Place) -> Void

    var body: some View {
        ScrollView {
            Suggestions(places: places, matching: matching, header: header, onSelect: onSelect)
        }
        .background(Palette.background)
    }
}

/// The rows outside the `ScrollView`, so a render test has something to draw — `ImageRenderer`
/// renders a `ScrollView` as an empty box.
struct Suggestions: View {

    let places: [Place]
    let matching: String
    let header: LocalizedStringKey?
    let onSelect: (Place) -> Void

    var body: some View {
        LazyVStack(alignment: .leading, spacing: 0) {
                if let header {
                    Text(header, bundle: .module)
                        .font(Typography.sectionHeader)
                        .foregroundStyle(Palette.textSecondary)
                        .padding(.horizontal, Spacing.large)
                        .padding(.top, Spacing.medium)
                        .padding(.bottom, Spacing.small)
                        .accessibilityAddTraits(.isHeader)
                }

                ForEach(places) { place in
                    Button {
                        onSelect(place)
                    } label: {
                        PlaceRow(place: place, matching: matching)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(place.name)
                    .accessibilityHint(Text("search.row.hint", bundle: .module))

                    if place.id != places.last?.id {
                        Divider()
                            .overlay(Palette.separator)
                            .padding(.leading, Spacing.large + Size.rowIcon + Spacing.medium)
                    }
                }
        }
        .background(Palette.surface)
    }
}

#if DEBUG
struct SuggestionList_Previews: PreviewProvider {

    static var previews: some View {
        SuggestionList(places: Fixtures.places, matching: "miami", header: nil, onSelect: { _ in })
            .previewDisplayName("Results")

        SuggestionList(
            places: Array(Fixtures.places.prefix(3)),
            matching: "",
            header: "search.recents.header",
            onSelect: { _ in }
        )
        .previewDisplayName("Recents, with a header")

        SuggestionList(places: [Fixtures.miami], matching: "mia", header: nil, onSelect: { _ in })
            .previewDisplayName("A single row")

        /// Long names, the largest text size, and a scroll long enough to need one — the three
        /// things that push the row past its width.
        SuggestionList(places: crowded, matching: "beach", header: nil, onSelect: { _ in })
            .environment(\.sizeCategory, .accessibilityExtraLarge)
            .previewDisplayName("Long names, largest text size")
    }

    private static let crowded: [Place] = (1...8).map { index in
        Place(
            id: index,
            name: "Sunny Isles Beach and the Very Long Municipality Name \(index), Florida",
            latitude: 25.94,
            longitude: -80.12,
            type: index.isMultiple(of: 3) ? "hotel" : "city"
        )
    }
}
#endif
