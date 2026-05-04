import SwiftUI

struct HotelListingsView: View {
    @StateObject private var store: Store<HotelListings>

    init(place: Place, serviceManager: RPServiceManager = .shared) {
        _store = StateObject(
            wrappedValue: Store(
                initialState: HotelListings.State(place: place),
                feature: HotelListings(serviceManager: serviceManager)
            )
        )
    }

    var body: some View {
        VStack(spacing: 24) {
            content
        }
        .padding(.horizontal, 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(background)
        .navigationTitle(store.state.place.name)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            store.send(.viewAppeared)
        }
    }

    @ViewBuilder
    private var content: some View {
        switch store.state.status {
        case .idle:
            HotelStatusView(
                title: "Preparing search",
                message: "Fetching hotels around your selected destination.",
                systemImage: "building.2.crop.circle"
            )

        case .loading where store.state.hotels.isEmpty:
            HotelStatusView(
                title: "Loading hotels",
                message: "Fetching hotels around your selected destination.",
                systemImage: "building.2.crop.circle"
            )

        case .empty:
            HotelStatusView(
                title: "No hotels available",
                message: "Try another destination or come back later for updated inventory.",
                systemImage: "bed.double.circle"
            )

        case let .failed(message):
            HotelErrorView(message: message) {
                store.send(.retryTapped)
            }

        case .loaded, .loading:
            hotelsList
        }
    }

    private var hotelsList: some View {
        ScrollView {
            LazyVStack(spacing: 28) {
                ForEach(store.state.hotels) { hotel in
                    HotelCard(hotel: hotel, currencySymbol: store.state.currencySymbol)
                }
            }
            .padding(.top, 20)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .ignoresSafeArea(edges: .bottom)
    }

    private var background: some View {
        LinearGradient(
            colors: [
                Color(red: 0.95, green: 0.92, blue: 0.86),
                Color(red: 0.88, green: 0.94, blue: 0.95),
                Color(.systemBackground)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

private struct HotelStatusView: View {
    let title: String
    let message: String
    let systemImage: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: systemImage)
                .font(.system(size: 38, weight: .semibold))
                .foregroundStyle(Color(red: 0.12, green: 0.45, blue: 0.60))

            Text(title)
                .font(.title3.weight(.semibold))

            Text(message)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(32)
    }
}

private struct HotelErrorView: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            HotelStatusView(
                title: "We couldn’t load hotels",
                message: message,
                systemImage: "wifi.exclamationmark"
            )
            .frame(maxHeight: 260)

            Button("Retry", action: retry)
                .buttonStyle(.borderedProminent)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    NavigationStack {
        HotelListingsView(
            place: Place(
                id: 236,
                name: "Newport Beach, California",
                type: "city",
                detailedType: "city",
                url: nil,
                parentID: nil,
                parentType: nil,
                stateCode: "CA",
                countryCode: "US",
                cityName: "Newport Beach",
                latitude: 33.6189,
                longitude: -117.9298,
                distanceSearchOnly: false,
                indexName: nil,
                objectID: nil,
                queryID: nil
            )
        )
    }
}
