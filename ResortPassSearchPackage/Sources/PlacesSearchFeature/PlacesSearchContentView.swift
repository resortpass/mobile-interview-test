import ComposableArchitecture
import DesignSystem
import Models
import Services
import SwiftUI

/// Keeps result-state updates from rebuilding `.searchable` and dropping keyboard focus.
struct PlacesSearchContentView: View {
    let store: StoreOf<PlacesSearchFeature>

    var body: some View {
        WithPerceptionTracking {
            ZStack {
                switch store.loadingState {
                case .idle:
                    EmptyView()

                case .loading:
                    ProgressView()
                        .controlSize(.large)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .accessibilityLabel("Searching")

                case .loaded(let places):
                    List(places) { place in
                        Button {
                            store.send(.placeTapped(place))
                        } label: {
                            PlaceRowView(place: place)
                        }
                        .buttonStyle(.plain)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(
                            place.id == places.first?.id ? .hidden : .visible,
                            edges: .top,
                        )
                        .listRowInsets(
                            EdgeInsets(
                                top: Padding.sm,
                                leading: Padding.xl,
                                bottom: Padding.sm,
                                trailing: Padding.xl,
                            ),
                        )
                    }
                    .listStyle(.plain)
                    .listRowSeparatorTint(Color.resortPass.separator)
                    .scrollContentBackground(.hidden)

                case .empty:
                    UnavailableView(
                        title: "No Places Found",
                        systemImage: "mappin.slash",
                        description: "Try a different city, region, or landmark.",
                    )

                case .error(let message):
                    UnavailableView(
                        title: "Search Failed",
                        systemImage: "exclamationmark.triangle",
                        description: message,
                    ) {
                        Button("Try Again") {
                            store.send(.retryTapped)
                        }
                        .buttonStyle(.borderedProminent)
                        .padding(.top, Padding.sm)
                    }
                }
            }
            // Idle content is empty, so fill the proposal explicitly.
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.resortPass.backgroundPrimary)
            .accessibilityAnnouncement(searchOutcomeAnnouncement)
        }
    }

    /// Announces settled outcomes; idle/loading stay silent while the user types.
    private var searchOutcomeAnnouncement: String? {
        switch store.loadingState {
        case .idle, .loading:
            nil
        case .loaded(let places):
            places.count == 1 ? "1 place found" : "\(places.count) places found"
        case .empty:
            "No places found"
        case .error:
            "Search failed"
        }
    }
}

private let previewPlaces = [
    Place(id: 1, name: "Miami Beach", type: .city, latitude: 25.790654, longitude: -80.130045),
    Place(id: 2, name: "San Diego", type: .city, latitude: 32.715736, longitude: -117.161087),
]

#Preview("Idle") {
    PlacesSearchContentView(
        store: Store(initialState: PlacesSearchFeature.State()) {
            PlacesSearchFeature()
        },
    )
}

#Preview("Loading") {
    PlacesSearchContentView(
        store: Store(
            initialState: PlacesSearchFeature.State(loadingState: .loading, searchQuery: "beach"),
        ) {
            PlacesSearchFeature()
        },
    )
}

#Preview("Loaded") {
    PlacesSearchContentView(
        store: Store(
            initialState: PlacesSearchFeature.State(loadingState: .loaded(previewPlaces), searchQuery: "beach"),
        ) {
            PlacesSearchFeature()
        },
    )
}

#Preview("Empty") {
    PlacesSearchContentView(
        store: Store(
            initialState: PlacesSearchFeature.State(loadingState: .empty, searchQuery: "zzzzz"),
        ) {
            PlacesSearchFeature()
        },
    )
}

#Preview("Error") {
    PlacesSearchContentView(
        store: Store(
            initialState: PlacesSearchFeature.State(
                loadingState: .error("We couldn't complete your search. Please check your connection and try again."),
                searchQuery: "beach",
            ),
        ) {
            PlacesSearchFeature()
        } withDependencies: {
            $0.placesService.autocomplete = { _ in previewPlaces }
        },
    )
}
