import SwiftUI

struct PlaceSearchView: View {
    @Bindable var viewModel: PlaceSearchViewModel
    let onSelect: (Place) -> Void

    @FocusState private var isSearchFieldFocused: Bool
    @State private var hasAppearedBefore = false

    var body: some View {
        VStack(spacing: 0) {
            searchField
                .padding(.horizontal, RPSpacing.l)
                .padding(.vertical, RPSpacing.s)
            content
        }
        .background(RPColor.background)
        .toolbar(.hidden, for: .navigationBar)
        .task {
            // Focusing immediately races the field's installation on first
            // launch and the pop transition when returning from Screen 2.
            try? await Task.sleep(for: .milliseconds(hasAppearedBefore ? 250 : 500))
            guard !Task.isCancelled else { return }
            hasAppearedBefore = true
            isSearchFieldFocused = true
        }
    }

    // MARK: Search field

    private var searchField: some View {
        HStack(spacing: RPSpacing.s) {
            leadingIcon
            TextField("Search destinations", text: $viewModel.searchTerm)
                .font(RPTypography.searchField)
                .autocorrectionDisabled()
                .focused($isSearchFieldFocused)
                .submitLabel(.search)
                .accessibilityLabel("Search for a city or hotel")
                .accessibilityIdentifier("searchField")

            if !viewModel.searchTerm.isEmpty {
                Button {
                    viewModel.searchTerm = ""
                } label: {
                    RPIcon.clear
                        .resizable()
                        .scaledToFit()
                        .frame(width: 16, height: 16)
                        .foregroundStyle(RPColor.textSecondary)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Clear search text")
            }
        }
        .padding(.leading, RPSpacing.m)
        // The 44pt clear button brings its own trailing inset when shown.
        .padding(.trailing, viewModel.searchTerm.isEmpty ? RPSpacing.m : 0)
        .frame(minHeight: 44)
        .background(
            RoundedRectangle(cornerRadius: RPRadius.field)
                .fill(RPColor.background)
                .overlay(
                    RoundedRectangle(cornerRadius: RPRadius.field)
                        .strokeBorder(RPColor.fieldBorder)
                )
        )
    }

    @ViewBuilder
    private var leadingIcon: some View {
        if viewModel.isSearching {
            ProgressView()
                .accessibilityLabel("Searching")
        } else {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(RPColor.textSecondary)
                .accessibilityHidden(true)
        }
    }

    // MARK: Body states

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle:
            EmptyStateView(
                systemImage: "magnifyingglass",
                title: "Where to?",
                message: "Search for a city or hotel\nto find day passes."
            )
            .padding(.bottom, Self.stateCenteringInset)
        case .loading:
            ProgressView("Searching…")
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.bottom, Self.stateCenteringInset)
        case .loaded(let places):
            resultsList(places)
        case .empty:
            // completedSearchTerm, not searchTerm — the live binding may
            // already hold newer keystrokes this message would misquote.
            EmptyStateView(
                systemImage: "mappin.slash",
                title: "No results",
                message: "We couldn't find anything matching \"\(viewModel.completedSearchTerm)\"."
            )
            .padding(.bottom, Self.stateCenteringInset)
        case .failed(let message):
            ErrorStateView(message: message, retry: viewModel.retry)
                .padding(.bottom, Self.stateCenteringInset)
        }
    }

    // Optically centers the full-screen states: 8pt mirrors the search
    // bar's bottom padding, 12pt offsets icon headroom and descenders.
    private static let stateCenteringInset: CGFloat = RPSpacing.s + RPSpacing.m

    // Not a List: List draws its own selection highlight on tap and the
    // design calls for none.
    private func resultsList(_ places: [Place]) -> some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(places) { place in
                    Button {
                        onSelect(place)
                    } label: {
                        PlaceRow(place: place, highlightedTerm: viewModel.searchTerm)
                    }
                    .buttonStyle(.noHighlight)
                    .padding(.horizontal, RPSpacing.l)
                    .padding(.vertical, RPSpacing.s)
                }
            }
            .padding(.top, RPSpacing.s)
        }
        .scrollDismissesKeyboard(.immediately)
    }
}

#Preview {
    PlaceSearchView(
        viewModel: PlaceSearchViewModel(placeSearcher: PreviewPlaceSearcher()),
        onSelect: { _ in }
    )
}

private struct PreviewPlaceSearcher: PlaceSearching {
    func places(matching term: String) async throws -> [Place] {
        [
            Place(numericID: 14, name: "Miami, Florida", kind: .city,
                  coordinate: Coordinate(latitude: 25.76, longitude: -80.19)),
            Place(numericID: 1818, name: "Miami Airport Marriott", kind: .hotel,
                  coordinate: Coordinate(latitude: 25.78, longitude: -80.26)),
        ]
    }
}
