import SwiftUI

struct SearchView: View {
    @Environment(\.appDependencies) private var dependencies
    @State private var viewModel: SearchViewModel?

    var body: some View {
        Group {
            if let viewModel {
                content(viewModel: viewModel)
            } else {
                Color.clear.onAppear {
                    viewModel = SearchViewModel(service: dependencies.searchService)
                }
            }
        }
        .navigationTitle("Find a Day Pass")
        .navigationBarTitleDisplayMode(.large)
    }

    @ViewBuilder
    private func content(viewModel: SearchViewModel) -> some View {
        @Bindable var vm = viewModel
        VStack(spacing: 0) {
            SearchBar(
                text: $vm.query,
                isLoading: viewModel.state == .loading
            )
            .padding(.horizontal, AppSpacing.md)
            .padding(.vertical, AppSpacing.sm)

            Divider()

            switch viewModel.state {
            case .idle:
                EmptyStateView(
                    title: "Search for a place",
                    message: "Start typing a city or hotel name to see suggestions.",
                    systemImage: "magnifyingglass"
                )
            case .loading:
                LoadingView()
            case .empty:
                EmptyStateView(
                    title: "No matches",
                    message: "We couldn't find any places for \"\(viewModel.query)\".",
                    systemImage: "mappin.slash"
                )
            case .error(let message):
                ErrorStateView(message: message) {
                    viewModel.retry()
                }
            case .results(let places):
                List(places) { place in
                    NavigationLink(value: place) {
                        PlaceRow(place: place)
                    }
                    .listRowInsets(EdgeInsets(top: AppSpacing.xs, leading: AppSpacing.md, bottom: AppSpacing.xs, trailing: AppSpacing.md))
                }
                .listStyle(.plain)
            }
        }
        .onChange(of: viewModel.query) { _, newValue in
            viewModel.search(for: newValue)
        }
    }
}
