//
//  DetailsPreviewApp.swift
//  DetailsPreview
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import SwiftUI
import DesignSystem
import DetailsFeature
import HotelsRepository
import Models

/// Boots straight into the hotel listing, on a stubbed repository.
///
/// A feature is a package, so it can be run without the app around it. Xcode previews cover most
/// of that, but not everything: scrolling under a finger, paging as rows come into view, the
/// keyboard, VoiceOver, Dynamic Type changed in Settings while the screen is up, or attaching the
/// debugger. This target is the smallest thing that gets one screen onto a simulator — it links
/// `DetailsFeature` and nothing else, so `SearchFeature` and the composition root are never built.
///
/// Run it by picking the **DetailsPreview** scheme. Set `RP_LIVE=1` in the scheme's environment to
/// point it at the real API instead of the stub.
@main
struct DetailsPreviewApp: App {

    var body: some Scene {
        WindowGroup {
            PushedHarness(repo: Self.repository)
            .environment(\.imageLoader, PreviewImageLoader())
        }
    }

    private static var repository: HotelsRepository {
        HotelsRepository(
            observe: { _ in
                AsyncStream { continuation in
                    let task = Task {
                        try? await Task.sleep(for: .seconds(1))
                        continuation.yield(Fixtures.listing)
                        continuation.finish()
                    }
                    continuation.onTermination = { _ in
                        task.cancel()
                    }
                }
            },
            refresh: { _ in
                try await Task.sleep(for: .seconds(1))
            },
            loadNextPage: { _ in
            }
        )
    }
}

/// Mirrors the real app: the listing is *pushed* onto the stack rather than being its root.
///
/// Not incidental. On iOS 16.4 a `NavigationStack` whose **root** is this screen never re-renders
/// it — the model reaches `.loaded`, `body` runs with the new state, and the spinner stays on
/// screen forever. Pushing it through `navigationDestination` works, as does `NavigationView`.
/// Neither `.id()` per case, a static loading view, nor delaying the state change made any
/// difference, so it is the platform, not the view. The app only ever pushes this screen, which is
/// why it is unaffected — and why this harness pushes it too.
private struct PushedHarness: View {

    let repo: HotelsRepository

    @State private var path = [Fixtures.miami]

    var body: some View {
        NavigationStack(path: $path) {
            Text(verbatim: "root")
                .navigationDestination(for: Place.self) { place in
                    HotelsView(place: place, repo: repo)
                }
        }
    }
}
