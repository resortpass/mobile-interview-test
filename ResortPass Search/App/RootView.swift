import SwiftUI

struct RootView: View {
    @State private var coordinator = AppCoordinator()
    @State private var searchViewModel: PlaceSearchViewModel
    private let dependencies: AppDependencies

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
        _searchViewModel = State(initialValue: dependencies.makePlaceSearchViewModel())
    }

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            PlaceSearchView(
                viewModel: searchViewModel,
                onSelect: coordinator.showHotels(for:)
            )
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .hotelList(let place):
                    HotelListView(viewModel: dependencies.makeHotelListViewModel(place: place))
                }
            }
        }
        .tint(RPColor.accent)
        .environment(\.imageLoader, dependencies.imageLoader)
        .environment(dependencies.favoritesStore)
    }
}
