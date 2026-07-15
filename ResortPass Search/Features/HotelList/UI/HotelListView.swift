import SwiftUI

struct HotelListView: View {
    @State private var viewModel: HotelListViewModel

    // navigationDestination can evaluate its closure several times per
    // push; @State keeps only the first instance.
    init(viewModel: HotelListViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        content
            .background(RPColor.background)
            .navigationTitle("Search Results")
            .navigationBarTitleDisplayMode(.inline)
            .task { viewModel.loadIfNeeded() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView("Finding hotels…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .loaded(let hotels):
            hotelList(hotels)
        case .empty:
            EmptyStateView(
                systemImage: "building.2",
                title: "No hotels here yet",
                message: "We couldn't find any hotels near \(viewModel.place.name)."
            )
        case .failed(let message):
            ErrorStateView(message: message, retry: viewModel.retry)
        }
    }

    // Not a List: List's cells flash the system selection highlight on
    // tap (the heart button makes the whole cell tappable) and no button
    // style or row modifier reliably stops it.
    private func hotelList(_ hotels: [Hotel]) -> some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(hotels) { hotel in
                    HotelCard(hotel: hotel)
                        .frame(maxWidth: RPLayout.maxCardWidth)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(EdgeInsets(
                            top: RPSpacing.m,
                            leading: RPSpacing.l,
                            bottom: RPSpacing.m,
                            trailing: RPSpacing.l
                        ))
                        .accessibilityIdentifier("hotelCard")
                        .onAppear { viewModel.rowDidAppear(hotel) }
                        .onDisappear { viewModel.rowDidDisappear(hotel) }
                }

                if viewModel.isLoadingNextPage {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, RPSpacing.m)
                        .accessibilityIdentifier("nextPageSpinner")
                } else if viewModel.nextPageFailed {
                    // Explicit retry, no auto-retry — during an outage the
                    // footer would loop forever.
                    Button(action: viewModel.retryNextPage) {
                        Label("Couldn't load more hotels. Tap to retry.",
                              systemImage: "arrow.clockwise")
                            .font(RPTypography.stateBody)
                            .foregroundStyle(RPColor.accent)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, RPSpacing.m)
                    .accessibilityIdentifier("nextPageRetry")
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        HotelListView(viewModel: HotelListViewModel(
            place: Place(numericID: 14, name: "Miami, Florida", kind: .city,
                         coordinate: Coordinate(latitude: 25.76, longitude: -80.19)),
            hotelSearcher: PreviewHotelSearcher()
        ))
    }
    .environment(FavoritesStore())
}

private struct PreviewHotelSearcher: HotelSearching {
    func hotels(near coordinate: Coordinate, offset: Int) async throws -> HotelPage {
        HotelPage(
            hotels: [
                Hotel(id: "92:1", name: "The Savoy Hotel & Beach Club",
                      location: "Miami, FL", rating: 4.5, reviewCount: 692,
                      imageURL: nil,
                      priceInfo: .init(productTypeName: "Day Pass", amount: 30, currencyCode: "USD")),
                Hotel(id: "93:2", name: "Eden Roc Miami Beach",
                      location: "Miami, FL", rating: 4.7, reviewCount: 542,
                      imageURL: nil,
                      priceInfo: .init(productTypeName: "Beach Pass", amount: 50, currencyCode: "USD")),
            ],
            nextOffset: nil
        )
    }
}
