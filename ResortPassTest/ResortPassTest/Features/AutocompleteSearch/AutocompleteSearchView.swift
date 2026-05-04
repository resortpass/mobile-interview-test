import SwiftUI

struct AutocompleteSearchView: View {
    @ObservedObject var store: Store<AutocompleteSearch>

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                searchField
                content
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .background(background)
            .navigationTitle("Search")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(item: selectedPlaceBinding) { place in
                HotelListingsView(place: place)
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: 12) {
            if store.state.isLoading {
                ProgressView()
                    .controlSize(.small)
                    .frame(width: 18, height: 18)
            } else {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                    .frame(width: 18, height: 18)
            }

            TextField(
                "Search cities, neighborhoods, and destinations",
                text: store.binding(
                    get: { $0.query },
                    send: AutocompleteSearch.Action.queryChanged
                )
            )
            .textInputAutocapitalization(.words)
            .autocorrectionDisabled()
            .submitLabel(.search)
            .accessibilityLabel("Search places")

            if !store.state.query.isEmpty {
                Button {
                    store.send(.queryChanged(""))
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.black.opacity(0.06), lineWidth: 1)
        }
        .shadow(color: Color.black.opacity(0.06), radius: 16, y: 8)
    }

    @ViewBuilder
    private var content: some View {
        switch store.state.status {
        case .idle:
            SearchStatusView(
                title: "Start with a destination",
                message: "Type a city or region to get instant suggestions.",
                systemImage: "sparkles.magnifyingglass"
            )

        case .loading where store.state.places.isEmpty:
            SearchStatusView(
                title: "Searching",
                message: "Fetching autocomplete results for your latest query.",
                systemImage: "hourglass"
            )

        case .empty:
            SearchStatusView(
                title: "No matches found",
                message: "Try a broader term or check for spelling mistakes.",
                systemImage: "mappin.slash"
            )

        case let .failed(message):
            SearchErrorView(message: message) {
                store.send(.retryTapped)
            }

        case .loaded, .loading:
            placesList
        }
    }

    private var placesList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(store.state.places) { place in
                    Button {
                        store.send(.placeTapped(place))
                    } label: {
                        PlaceRow(place: place)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .ignoresSafeArea(edges: .bottom)
    }

    private var selectedPlaceBinding: Binding<Place?> {
        Binding(
            get: { store.state.selectedPlace },
            set: { newValue in
                if newValue == nil {
                    store.send(.destinationDismissed)
                }
            }
        )
    }

    private var background: some View {
        LinearGradient(
            colors: [
                Color(red: 0.98, green: 0.95, blue: 0.90),
                Color(red: 0.90, green: 0.95, blue: 0.98),
                Color(.systemBackground)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

private struct SearchStatusView: View {
    let title: String
    let message: String
    let systemImage: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: systemImage)
                .font(.system(size: 36, weight: .semibold))
                .foregroundStyle(Color(red: 0.07, green: 0.46, blue: 0.65))

            Text(title)
                .font(.title3.weight(.semibold))

            Text(message)
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(32)
    }
}

private struct SearchErrorView: View {
    let message: String
    let retry: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            SearchStatusView(
                title: "We couldn’t load suggestions",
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
    let store = Store(
        initialState: AutocompleteSearch.State(
            query: "New",
            places: [
                Place(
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
            ],
            status: .loaded,
            selectedPlace: nil
        ),
        feature: AutocompleteSearch(serviceManager: .shared)
    )

    return AutocompleteSearchView(store: store)
}
