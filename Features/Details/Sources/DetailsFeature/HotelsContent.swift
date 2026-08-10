//
//  HotelsContent.swift
//  DetailsFeature
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import SwiftUI
import DesignSystem
import Models

/// The screen as a function of its state, so every state can be previewed and snapshotted without
/// a repository or a clock.
struct HotelsContent: View {

    let state: HotelsModel.State
    let isLoadingMore: Bool
    let onReachEnd: () -> Void
    let onRetry: () -> Void

    var body: some View {
        content
            .background(Palette.background)
    }

    @ViewBuilder private var content: some View {
        switch state {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .accessibilityLabel(Text("hotels.loading", bundle: .module))

        case .empty:
            EmptyState(
                title: String(localized: "hotels.empty.title", bundle: .module),
                systemImage: "bed.double",
                description: String(localized: "hotels.empty.description", bundle: .module)
            )

        case let .failed(failure):
            EmptyState(
                title: String(localized: "hotels.failed.title", bundle: .module),
                systemImage: failure.systemImage,
                description: failure.message,
                retry: onRetry
            )

        case let .loaded(listing):
            listingList(listing)
        }
    }

    /// `LazyVStack` in a `ScrollView` rather than a `List`, which the brief allows: the design has
    /// no separators, no cell insets and no default background to fight.
    private func listingList(_ listing: PlaceHotels) -> some View {
        ScrollView {
            HotelCards(listing: listing, isLoadingMore: isLoadingMore, onReachEnd: onReachEnd)
        }
    }
}

/// The cards themselves, outside the `ScrollView` so they can be rendered on their own —
/// `ImageRenderer` draws a `ScrollView` as an empty box, which would make a render test of the
/// whole screen assert nothing at all.
struct HotelCards: View {

    let listing: PlaceHotels
    let isLoadingMore: Bool
    let onReachEnd: () -> Void

    var body: some View {
        LazyVStack(spacing: Spacing.large) {
            ForEach(listing.hotels) { placeHotel in
                HotelCard(placeHotel: placeHotel, currency: listing.currency)
                    .onAppear {
                        if placeHotel.id == listing.hotels.last?.id {
                            onReachEnd()
                        }
                    }
            }

            if isLoadingMore {
                ProgressView()
                    .padding(.vertical, Spacing.large)
                    .accessibilityLabel(Text("hotels.loadingMore", bundle: .module))
            }
        }
        .padding(.horizontal, Spacing.large)
        .padding(.vertical, Spacing.medium)
    }
}

extension HotelsModel.Failure {

    var systemImage: String {
        switch self {
        case .offline: "wifi.slash"
        case .timedOut: "clock.arrow.circlepath"
        case .server, .unknown: "exclamationmark.triangle"
        }
    }

    /// The wording lives with the view: the model classifies, the view speaks.
    var message: String {
        switch self {
        case .offline: String(localized: "hotels.failed.offline", bundle: .module)
        case .timedOut: String(localized: "hotels.failed.timedOut", bundle: .module)
        case .server: String(localized: "hotels.failed.server", bundle: .module)
        case .unknown: String(localized: "hotels.failed.unknown", bundle: .module)
        }
    }
}

#if DEBUG
/// Every state of the listing screen, each as its own canvas entry.
struct HotelsStates_Previews: PreviewProvider {

    static var previews: some View {
        content(.loaded(Fixtures.listing))
            .previewDisplayName("Loaded")

        content(.loading)
            .previewDisplayName("Loading")

        content(.loaded(Fixtures.listing), isLoadingMore: true)
            .previewDisplayName("Loading more")

        content(.empty)
            .previewDisplayName("No hotels")

        content(.failed(.offline))
            .previewDisplayName("Failed — offline")

        content(.failed(.server))
            .previewDisplayName("Failed — server")
    }

    private static func content(_ state: HotelsModel.State, isLoadingMore: Bool = false) -> some View {
        HotelsContent(state: state, isLoadingMore: isLoadingMore, onReachEnd: {}, onRetry: {})
            .environment(\.imageLoader, PreviewImageLoader())
    }
}

#endif
