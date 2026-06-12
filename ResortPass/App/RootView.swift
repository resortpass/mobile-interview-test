import SwiftUI

/// Hosts the navigation stack and maps type-safe routes to screens.
///
/// This is the only place that knows how to build a screen for a route, which
/// keeps navigation decisions out of feature views.
struct RootView: View {
    private let dependencies: AppDependencies
    @State private var router = AppRouter()
    @State private var searchViewModel: SearchViewModel

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
        _searchViewModel = State(initialValue: dependencies.makeSearchViewModel())
    }

    var body: some View {
        NavigationStack(path: $router.path) {
            SearchView(viewModel: searchViewModel)
                .navigationDestination(for: AppRoute.self) { route in
                    switch route {
                    case .hotels(let place):
                        HotelListView(
                            viewModel: dependencies.makeHotelListViewModel(place: place)
                        )
                    }
                }
        }
        .environment(router)
        .tint(Color.rpBrand)
    }
}
