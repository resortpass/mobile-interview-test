import SwiftUI

struct SearchView: View {
    @State private var viewModel: SearchViewModel
    @FocusState private var isSearchFieldFocused: Bool

    init(viewModel: SearchViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            content
        }
        .background(Color.rpBackground)
        .toolbar(.hidden, for: .navigationBar)
        .animation(.default, value: viewModel.state)
        .onAppear { isSearchFieldFocused = true }
    }

    // MARK: Header

    private var header: some View {
        VStack(alignment: .leading, spacing: RPSpacing.xs) {
            Text("Find your daycation")
                .font(.rpScreenTitle)
                .foregroundStyle(Color.rpTextPrimary)
                .accessibilityAddTraits(.isHeader)

            Text("Search a city or destination to browse hotel day passes.")
                .font(.rpSubheadline)
                .foregroundStyle(Color.rpTextSecondary)

            RPSearchField(
                text: $viewModel.searchTerm,
                prompt: "City, state, or hotel",
                isLoading: viewModel.state.isLoading,
                focus: $isSearchFieldFocused
            )
            .padding(.top, RPSpacing.xs)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, RPSpacing.md)
        .padding(.bottom, RPSpacing.sm)
    }

    // MARK: Content

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle:
            StateMessageView(
                systemImage: "beach.umbrella",
                title: "Where to?",
                message: "Start typing to see suggestions — try \u{201C}Miami\u{201D} or \u{201C}Scottsdale\u{201D}."
            )

        case .loading(let previous):
            if let previous, !previous.isEmpty {
                // Keep stale results visible (dimmed) while the next search runs;
                // the search field's spinner signals progress.
                placeList(previous)
                    .opacity(0.45)
                    .disabled(true)
            } else {
                skeletonList
            }

        case .loaded(let places) where places.isEmpty:
            StateMessageView(
                systemImage: "mappin.slash",
                title: "No matches",
                message: "We couldn't find any places for \u{201C}\(viewModel.searchTerm)\u{201D}. Try a different spelling or a nearby city."
            )

        case .loaded(let places):
            placeList(places)

        case .failed(let message):
            StateMessageView(
                systemImage: "wifi.exclamationmark",
                title: "Search failed",
                message: message,
                actionTitle: "Try Again",
                action: { viewModel.retry() }
            )
        }
    }

    private func placeList(_ places: [Place]) -> some View {
        List(places) { place in
            NavigationLink(value: AppRoute.hotels(near: place)) {
                PlaceRowView(place: place)
            }
            .listRowBackground(Color.rpSurface)
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .scrollDismissesKeyboard(.immediately)
    }

    /// Placeholder rows shown while the first search is in flight; redaction
    /// reuses the real row so results land without the layout jumping.
    private var skeletonList: some View {
        List(Place.skeletons) { place in
            PlaceRowView(place: place)
                .listRowBackground(Color.rpSurface)
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .skeleton(label: "Searching")
    }
}

private extension Place {
    /// Stand-in content that gives the redacted skeleton realistic proportions.
    static let skeletons: [Place] = (1...6).map { index in
        Place(
            id: -index,
            name: "Placeholder City Name",
            kind: .city,
            countryCode: "US",
            coordinate: Coordinate(latitude: 0, longitude: 0)
        )
    }
}
