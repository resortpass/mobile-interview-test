import ComposableArchitecture
import Models
import Services
import SwiftUI

public struct PlacesSearchView: View {
    @Perception.Bindable var store: StoreOf<PlacesSearchFeature>

    public init(store: StoreOf<PlacesSearchFeature>) {
        self.store = store
    }

    public var body: some View {
        WithPerceptionTracking {
            PlacesSearchContentView(store: store)
                .navigationTitle("Places")
                .navigationBarTitleDisplayMode(.inline)
                .searchable(
                    text: $store.searchQuery,
                    // Keep the search bar visible when non-list states have no scroll view.
                    placement: .navigationBarDrawer(displayMode: .always),
                    prompt: "Search places",
                )
                // Query changes restart this task, providing the view-owned debounce and cancellation.
                .task(id: store.searchQuery) {
                    do {
                        try await Task.sleep(for: .milliseconds(500))
                        await store.send(.searchQueryDebounced).finish()
                    } catch {}
                }
        }
    }
}

#Preview {
    NavigationStack {
        PlacesSearchView(
            store: Store(
                initialState: PlacesSearchFeature.State(searchQuery: "beach"),
            ) {
                PlacesSearchFeature()
            } withDependencies: {
                $0.placesService.autocomplete = { _ in
                    [
                        Place(id: 1, name: "Miami Beach", type: .city, latitude: 25.790654, longitude: -80.130045),
                        Place(id: 2, name: "San Diego", type: .city, latitude: 32.715736, longitude: -117.161087),
                        Place(id: 3, name: "Scottsdale", type: .city, latitude: 33.494170, longitude: -111.926052),
                    ]
                }
            },
        )
    }
}
