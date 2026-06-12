import Foundation

/// The app's composition root.
///
/// All concrete implementations are created exactly once, here, and handed to
/// features through initializers (manual constructor injection). With two
/// screens this is simpler and more transparent than a DI framework, while the
/// factory methods already give features a single seam to receive new
/// dependencies as the app grows.
@MainActor
final class AppDependencies {
    let imageLoader: ImageLoader

    private let placesRepository: any PlacesRepository
    private let hotelsRepository: any HotelsRepository
    /// Shared across hotel-list view models so revisiting a place is instant.
    private let hotelsCache = HotelsCache()

    init() {
        let client = URLSessionAPIClient(environment: .staging)
        placesRepository = LivePlacesRepository(client: client)
        hotelsRepository = LiveHotelsRepository(client: client)
        imageLoader = ImageLoader()
    }

    func makeSearchViewModel() -> SearchViewModel {
        SearchViewModel(repository: placesRepository)
    }

    func makeHotelListViewModel(place: Place) -> HotelListViewModel {
        HotelListViewModel(place: place, repository: hotelsRepository, cache: hotelsCache)
    }
}
