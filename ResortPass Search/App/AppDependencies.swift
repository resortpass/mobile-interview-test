import Foundation

/// Builds and owns the app's object graph via plain constructor injection.
@MainActor
final class AppDependencies {
    private static let stagingBaseURL = URL(string: "https://staging-app.resortpass.com/api")!
    private static let imageHostURL =
        URL(string: "https://s3.us-west-2.amazonaws.com/assets-staging.resortpass.dev/")!

    let httpClient: any HTTPClient
    let imageLoader: ImageLoader
    let favoritesStore = FavoritesStore()

    // Shared for the whole session so repeated searches hit the cache.
    private let placeSearcher: any PlaceSearching
    private let hotelSearcher: any HotelSearching

    init(httpClient: (any HTTPClient)? = nil) {
        let client = httpClient ?? URLSessionHTTPClient(baseURL: Self.stagingBaseURL)
        self.httpClient = client
        self.imageLoader = ImageLoader()
        self.placeSearcher = CachingPlaceSearcher(
            wrapping: PlaceSearchRepository(client: client)
        )
        self.hotelSearcher = CachingHotelSearcher(
            wrapping: HotelSearchRepository(client: client)
        )
    }

    /// Opens connections to both hosts the first search will need, so its
    /// requests skip DNS + TCP + TLS setup.
    func prewarmConnections() {
        Task {
            var request = URLRequest(url: Self.stagingBaseURL)
            request.httpMethod = "HEAD"
            _ = try? await URLSession.shared.data(for: request)
        }
        imageLoader.prewarmConnection(to: Self.imageHostURL)
    }

    func makePlaceSearchViewModel() -> PlaceSearchViewModel {
        PlaceSearchViewModel(placeSearcher: placeSearcher)
    }

    func makeHotelListViewModel(place: Place) -> HotelListViewModel {
        HotelListViewModel(
            place: place,
            hotelSearcher: hotelSearcher,
            prefetchImages: { [imageLoader] in imageLoader.prefetch($0) },
            // Routing through the loader joins any request already in
            // flight for the same URL.
            loadImage: { [imageLoader] in _ = try? await imageLoader.image(from: $0) }
        )
    }
}
