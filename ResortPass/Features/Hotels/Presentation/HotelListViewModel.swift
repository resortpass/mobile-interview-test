import Foundation
import Observation

/// Drives the hotel listings screen (Screen 2).
@Observable @MainActor
final class HotelListViewModel {
    /// The place selected on Screen 1; drives the title and the query.
    let place: Place

    /// UI state. Read-only to the view.
    private(set) var state: LoadState<[Hotel]> = .idle

    /// Bumped by `retry()`. The view runs `load()` in `.task(id: loadAttempt)`,
    /// so the request's lifetime is tied to the view: popping the screen
    /// cancels the in-flight call via structured concurrency.
    private(set) var loadAttempt = 0

    private let repository: any HotelsRepository
    private let cache: HotelsCache

    init(place: Place, repository: any HotelsRepository, cache: HotelsCache) {
        self.place = place
        self.repository = repository
        self.cache = cache
    }

    func load() async {
        // A place that was already fetched this session renders instantly —
        // no skeleton, no network. Only successful loads are cached, so
        // failures (and retry) still go back to the repository.
        if let cached = cache.hotels(near: place.coordinate) {
            state = .loaded(cached)
            return
        }

        state = .loading(previous: state.value)
        do {
            let hotels = try await repository.hotels(near: place.coordinate)
            cache.store(hotels, near: place.coordinate)
            state = .loaded(hotels)
        } catch is CancellationError {
            // The screen was popped mid-request; nothing left to render.
        } catch {
            state = .failed(message: error.presentableMessage)
        }
    }

    func retry() {
        loadAttempt += 1
    }
}
