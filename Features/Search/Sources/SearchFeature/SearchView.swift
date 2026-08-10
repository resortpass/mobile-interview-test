//
//  SearchView.swift
//  SearchFeature
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import SwiftUI
import DesignSystem
import Models
import SearchRepository

/// Screen 1 — search. Recent searches while the field is empty, live suggestions while typing,
/// and loading / empty / error states. The App layer embeds it and handles `onSelect`.
public struct SearchView: View {

    @StateObject private var model: SearchModel
    private let onSelect: (Place) -> Void

    public init(repo: SearchRepository, onSelect: @escaping (Place) -> Void) {
        _model = StateObject(wrappedValue: SearchModel(repo: repo))
        self.onSelect = onSelect
    }

    public var body: some View {
        SearchContent(state: model.state, matching: model.matchedTerms, onSelect: select, onRetry: model.retry)
            .background(Palette.background)
            .navigationTitle(Text("search.title", bundle: .module))
            .searchable(text: $model.query, prompt: Text("search.prompt", bundle: .module))
            .onChange(of: model.query) { _ in
                model.queryChanged()
            }
    }

    private func select(_ place: Place) {
        model.select(place)
        onSelect(place)
    }
}

#if DEBUG
/// The whole screen, driven by a stubbed repository — the search bar and the debounce are live
/// here, which the state previews above deliberately skip.
struct SearchView_Previews: PreviewProvider {

    static var previews: some View {
        NavigationView {
            SearchView(repo: .preview(places: Fixtures.places, recents: [Fixtures.miami]), onSelect: { _ in })
        }
        .previewDisplayName("Live, stubbed repo")
    }
}

private extension SearchRepository {

    /// A repository that answers from fixtures. Optionally fails, or never returns, so the live
    /// preview can be pushed into its error and loading states too.
    static func preview(
        places: [Place] = [],
        recents: [Place] = [],
        failure: (any Error)? = nil,
        hangs: Bool = false
    ) -> SearchRepository {
        SearchRepository(
            search: { terms in
                if hangs {
                    try await Task.sleep(for: .seconds(60))
                }
                if let failure {
                    throw failure
                }
                return places.filter { $0.name.localizedCaseInsensitiveContains(terms) }
            },
            recordSelection: { _ in
            },
            recents: {
                AsyncStream {
                    $0.yield(recents)
                    $0.finish()
                }
            }
        )
    }
}

#endif
