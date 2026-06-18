import Foundation
import Observation

@MainActor
@Observable
final class HotelsViewModel {
    enum ViewState: Equatable {
        case loading
        case results([Hotel])
        case empty
        case error(String)
    }

    private(set) var state: ViewState = .loading

    private let service: HotelsService
    private let latitude: Double
    private let longitude: Double
    /// Exposed `private(set)` so tests can `await` the in-flight load.
    private(set) var loadTask: Task<Void, Never>?

    init(service: HotelsService, latitude: Double, longitude: Double) {
        self.service = service
        self.latitude = latitude
        self.longitude = longitude
    }

    func load() {
        loadTask?.cancel()
        state = .loading
        loadTask = Task { [service, latitude, longitude] in
            do {
                let response = try await service.hotels(
                    near: latitude,
                    longitude: longitude,
                    limit: 30,
                    offset: 0
                )
                try Task.checkCancellation()
                await MainActor.run {
                    self.state = response.hotels.isEmpty ? .empty : .results(response.hotels)
                }
            } catch is CancellationError {
                // Replaced by a newer load — ignore.
            } catch {
                let apiError = APIError.from(error)
                if apiError == .cancelled { return }
                await MainActor.run {
                    self.state = .error(apiError.localizedDescription)
                }
            }
        }
    }
}
