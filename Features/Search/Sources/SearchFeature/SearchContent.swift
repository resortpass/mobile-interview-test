//
//  SearchContent.swift
//  SearchFeature
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import SwiftUI
import DesignSystem
import Models

/// The screen's body as a plain function of its state — no model, no clock, no repository. That is
/// what lets every state below be previewed and snapshotted directly.
struct SearchContent: View {

    let state: SearchModel.State
    let matching: String
    let onSelect: (Place) -> Void
    let onRetry: () -> Void

    var body: some View {
        switch state {
        case let .recents(places) where places.isEmpty:
            EmptyState(
                title: String(localized: "search.idle.title", bundle: .module),
                systemImage: "magnifyingglass",
                description: String(localized: "search.idle.description", bundle: .module)
            )

        case let .recents(places):
            SuggestionList(places: places, matching: "", header: "search.recents.header", onSelect: onSelect)

        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Palette.background)
                .accessibilityLabel(Text("search.loading", bundle: .module))

        case let .results(places):
            SuggestionList(places: places, matching: matching, header: nil, onSelect: onSelect)

        case .empty:
            EmptyState(
                title: String(localized: "search.empty.title", bundle: .module),
                systemImage: "mappin.slash",
                description: String(localized: "search.empty.description", bundle: .module)
            )

        case let .failed(failure):
            EmptyState(
                title: String(localized: "search.failed.title", bundle: .module),
                systemImage: failure.systemImage,
                description: failure.message,
                retry: onRetry
            )
        }
    }
}

extension SearchModel.Failure {

    var systemImage: String {
        switch self {
        case .offline: "wifi.slash"
        case .timedOut: "clock.arrow.circlepath"
        case .server, .unknown: "exclamationmark.triangle"
        }
    }

    /// The user-facing wording. The model says what went wrong; this decides how to put it.
    var message: String {
        switch self {
        case .offline: String(localized: "search.failed.offline", bundle: .module)
        case .timedOut: String(localized: "search.failed.timedOut", bundle: .module)
        case .server: String(localized: "search.failed.server", bundle: .module)
        case .unknown: String(localized: "search.failed.unknown", bundle: .module)
        }
    }
}

#if DEBUG
/// Every state of the screen, each as its own canvas entry. `PreviewProvider` rather than the
/// `#Preview` macro, which needs an iOS 17 deployment target — this package ships to 16.
struct SearchStates_Previews: PreviewProvider {

    static var previews: some View {
        content(.recents([]))
            .previewDisplayName("Idle — no recents")

        content(.recents(Array(Fixtures.places.prefix(3))))
            .previewDisplayName("Recents")

        content(.loading)
            .previewDisplayName("Loading")

        content(.results(Fixtures.places), matching: "miami")
            .previewDisplayName("Results")

        content(.empty)
            .previewDisplayName("No matches")

        content(.failed(.offline))
            .previewDisplayName("Failed — offline")

        content(.failed(.server))
            .previewDisplayName("Failed — server")
    }

    private static func content(_ state: SearchModel.State, matching: String = "") -> some View {
        SearchContent(state: state, matching: matching, onSelect: { _ in }, onRetry: {})
    }
}

#endif
