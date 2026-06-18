import Foundation
import SwiftUI

/// Lightweight dependency container. Constructed once at app launch and
/// passed via the SwiftUI environment so views can build feature view-models
/// with concrete service implementations injected.
final class AppDependencies {
    let apiClient: APIClient
    let imageLoader: ImageLoader
    let searchService: SearchService
    let hotelsService: HotelsService

    init(
        apiClient: APIClient,
        imageLoader: ImageLoader,
        searchService: SearchService,
        hotelsService: HotelsService
    ) {
        self.apiClient = apiClient
        self.imageLoader = imageLoader
        self.searchService = searchService
        self.hotelsService = hotelsService
    }

    static func live() -> AppDependencies {
        let baseURL = URL(string: "https://staging-app.resortpass.com")!
        let apiClient = URLSessionAPIClient(baseURL: baseURL)
        let imageLoader = ImageLoader()
        let searchService = LiveSearchService(client: apiClient)
        let hotelsService = LiveHotelsService(client: apiClient)
        return AppDependencies(
            apiClient: apiClient,
            imageLoader: imageLoader,
            searchService: searchService,
            hotelsService: hotelsService
        )
    }
}

private struct AppDependenciesKey: EnvironmentKey {
    static let defaultValue: AppDependencies = AppDependencies.live()
}

extension EnvironmentValues {
    var appDependencies: AppDependencies {
        get { self[AppDependenciesKey.self] }
        set { self[AppDependenciesKey.self] = newValue }
    }
}
