//
//  AppView.swift
//  AppFeature
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import SwiftUI
import DesignSystem
import DetailsFeature
import Models
import SearchFeature

/// The app's root — the coordinator. It owns the `NavigationStack` and wires the two
/// otherwise-independent features together: AutoComplete emits a selected `Place` via its
/// `onSelect` output, and the coordinator pushes Details for it. Neither feature depends
/// on the other. The `@main` app target is a thin shell: `WindowGroup { AppView() }`.
public struct AppView: View {

    @State private var path: [Place] = []
    private let composition: Composition
    private let imageLoader: any ImageLoading

    public init(composition: Composition = Composition(), imageLoader: any ImageLoading = Composition.imageLoader()) {
        self.composition = composition
        self.imageLoader = imageLoader
    }

    public var body: some View {
        NavigationStack(path: $path) {
            SearchView(repo: composition.search) { place in
                path.append(place)
            }
            .navigationDestination(for: Place.self) { place in
                HotelsView(place: place, repo: composition.hotels)
            }
        }
        .environment(\.imageLoader, imageLoader)
        .tint(Palette.accent)
    }
}

#if DEBUG
struct AppView_Previews: PreviewProvider {

    /// The whole app on stubbed repositories: search, select a place, land on its listing — the one
    /// place the two features are seen wired together, since neither knows about the other.
    static var previews: some View {
        AppView(
            composition: Composition(
                search: .stub(Fixtures.places),
                hotels: .stub(Fixtures.listing)
            ),
            imageLoader: PreviewImageLoader()
        )
        .previewDisplayName("Whole app, stubbed")
    }
}
#endif
