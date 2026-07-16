import ComposableArchitecture
import DesignSystem
import Models
import SwiftUI

public struct HotelListingsView: View {
    let store: StoreOf<HotelListingsFeature>

    public init(store: StoreOf<HotelListingsFeature>) {
        self.store = store
    }

    public var body: some View {
        WithPerceptionTracking {
            Group {
                switch store.loadingState {
                case .loading:
                    ProgressView()
                        .controlSize(.large)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .accessibilityLabel("Loading hotels")

                case .loaded(let hotels):
                    ScrollView {
                        LazyVStack(spacing: Spacing.md) {
                            ForEach(hotels) { hotel in
                                HotelRowView(hotel: hotel)
                            }
                        }
                        .padding(Padding.md)
                    }
                    .background(.resortPass.backgroundSecondary)

                case .empty:
                    UnavailableView(
                        title: "No Hotels Found",
                        systemImage: "building.2.crop.circle",
                        description: "We couldn't find hotels near this location.",
                    )

                case .error(let message):
                    UnavailableView(
                        title: "Hotels Unavailable",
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
            .background(.resortPass.backgroundPrimary)
            .navigationTitle(store.place.name)
            .navigationBarTitleDisplayMode(.inline)
            .task { await store.send(.task).finish() }
            .accessibilityAnnouncement(loadOutcomeAnnouncement)
        }
    }

    /// Announces settled load outcomes; the progress view covers loading.
    private var loadOutcomeAnnouncement: String? {
        switch store.loadingState {
        case .loading:
            nil
        case .loaded(let hotels):
            hotels.count == 1 ? "1 hotel found" : "\(hotels.count) hotels found"
        case .empty:
            "No hotels found"
        case .error:
            "Hotels unavailable"
        }
    }
}

#Preview {
    NavigationStack {
        HotelListingsView(
            store: Store(
                initialState: HotelListingsFeature.State(
                    loadingState: .loaded([
                        Hotel(
                            id: 1,
                            name: "The Fontainebleau",
                            cityName: "Miami Beach",
                            stateCode: "FL",
                            images: [],
                            averageRating: 4.5,
                            reviews: 1200,
                            products: [
                                Product(name: "Day Pass", price: 25, isAvailable: true, currencyCode: "USD"),
                                Product(name: "Cabana", price: 100, isAvailable: false, currencyCode: "USD"),
                                Product(name: "Daybed", price: 150, isAvailable: true, currencyCode: "USD"),
                            ],
                        ),
                        Hotel(
                            id: 2,
                            name: "Eden Roc Miami Beach",
                            cityName: "Miami Beach",
                            stateCode: "FL",
                            images: [],
                            averageRating: 4.2,
                            reviews: 800,
                            products: [],
                        ),
                    ]),
                    place: Place(id: 1, name: "Miami Beach", type: .city, latitude: 25.790654, longitude: -80.130045),
                ),
            ) {
                HotelListingsFeature()
            } withDependencies: {
                $0.hotelsService.search = { _, _ in
                    [
                        Hotel(
                            id: 1,
                            name: "The Fontainebleau",
                            cityName: "Miami Beach",
                            stateCode: "FL",
                            images: [],
                            averageRating: 4.5,
                            reviews: 1200,
                            products: [
                                Product(name: "Day Pass", price: 25, isAvailable: true, currencyCode: "USD"),
                                Product(name: "Cabana", price: 100, isAvailable: false, currencyCode: "USD"),
                                Product(name: "Daybed", price: 150, isAvailable: true, currencyCode: "USD"),
                            ],
                        ),
                        Hotel(
                            id: 2,
                            name: "Eden Roc Miami Beach",
                            cityName: "Miami Beach",
                            stateCode: "FL",
                            images: [],
                            averageRating: 4.2,
                            reviews: 800,
                            products: [],
                        ),
                    ]
                }
            },
        )
    }
}
