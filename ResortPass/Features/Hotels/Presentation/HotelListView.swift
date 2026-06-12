import SwiftUI

/// Screen 2 — hotels offering day passes near the selected place.
struct HotelListView: View {
    @State private var viewModel: HotelListViewModel

    init(viewModel: HotelListViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        content
            // Crossfade between skeleton / list / message states instead of
            // swapping them in a single frame.
            .animation(.easeInOut(duration: 0.3), value: viewModel.state)
            .background(Color.rpBackground)
            .navigationTitle(viewModel.place.name)
            .navigationBarTitleDisplayMode(.inline)
            // Tying the load to the view's task means popping the screen
            // cancels the request; bumping `loadAttempt` re-runs it (retry).
            .task(id: viewModel.loadAttempt) {
                await viewModel.load()
            }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            skeletonList

        case .loaded(let hotels) where hotels.isEmpty:
            StateMessageView(
                systemImage: "building.2.crop.circle",
                title: "No hotels here yet",
                message: "There are no day passes available around \(viewModel.place.name) right now. Try a nearby destination."
            )

        case .loaded(let hotels):
            hotelList(hotels)

        case .failed(let message):
            StateMessageView(
                systemImage: "wifi.exclamationmark",
                title: "Couldn't load hotels",
                message: message,
                actionTitle: "Try Again",
                action: { viewModel.retry() }
            )
        }
    }

    private func hotelList(_ hotels: [Hotel]) -> some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: RPSpacing.md) {
                Text("^[\(hotels.count) hotel](inflect: true) with day passes")
                    .font(.rpSubheadline)
                    .foregroundStyle(Color.rpTextSecondary)
                    .padding(.horizontal, RPSpacing.xxs)
                    .accessibilityAddTraits(.isHeader)

                ForEach(hotels) { hotel in
                    HotelCardView(hotel: hotel)
                }
            }
            .padding(.horizontal, RPSpacing.md)
            .padding(.vertical, RPSpacing.sm)
            // Keep cards a comfortable width in landscape.
            .frame(maxWidth: 640)
            .frame(maxWidth: .infinity)
        }
    }

    /// Placeholder cards shown while the first load is in flight; redaction
    /// reuses the real card so the layout doesn't jump when content lands.
    private var skeletonList: some View {
        ScrollView {
            LazyVStack(spacing: RPSpacing.md) {
                ForEach(Hotel.skeletons) { hotel in
                    HotelCardView(hotel: hotel)
                }
            }
            .padding(.horizontal, RPSpacing.md)
            .padding(.vertical, RPSpacing.sm)
            .frame(maxWidth: 640)
            .frame(maxWidth: .infinity)
        }
        .skeleton(label: "Loading hotels")
    }
}

private extension Hotel {
    /// Stand-in content that gives the redacted skeleton realistic proportions.
    static let skeletons: [Hotel] = (0..<3).map { index in
        Hotel(
            id: "skeleton-\(index)",
            name: "Placeholder Hotel Name",
            imageURL: nil,
            rating: 4.5,
            reviewCount: 120,
            starCount: 4,
            locationText: "City, ST",
            vibe: "Relaxed",
            shortDescription: "Two lines of placeholder copy that size the skeleton card while hotels load.",
            featuredProductName: "Day Pass",
            startingPrice: Money(amount: 50, currencySymbol: "$")
        )
    }
}
