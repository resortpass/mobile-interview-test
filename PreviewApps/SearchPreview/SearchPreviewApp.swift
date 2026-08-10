//
//  SearchPreviewApp.swift
//  SearchPreview
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import SwiftUI
import DesignSystem
import Models
import SearchFeature
import SearchRepository

/// Boots straight into the search screen, on a stubbed repository.
///
/// The counterpart to `DetailsPreview`: it links `SearchFeature` alone, so selecting a place logs
/// rather than navigating — there is no second screen in this target to navigate to, which is the
/// point. Debouncing, cancellation and the keyboard are all live here in a way a preview canvas
/// cannot reproduce.
@main
struct SearchPreviewApp: App {

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                SearchView(repo: Self.repository) { place in
                    print("selected \(place.name)")
                }
            }
        }
    }

    /// Answers from fixtures after a short delay, so the loading state is visible on the way past.
    private static var repository: SearchRepository {
        SearchRepository(
            search: { terms in
                try await Task.sleep(for: .milliseconds(400))
                return Fixtures.places.filter { $0.name.localizedCaseInsensitiveContains(terms) }
            },
            recordSelection: { _ in
            },
            recents: {
                AsyncStream {
                    $0.yield([Fixtures.miami, Fixtures.newport])
                    $0.finish()
                }
            }
        )
    }
}
