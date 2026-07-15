import Foundation

/// Caches hotel result pages per coordinate + offset. Prices and
/// availability drift, so entries expire after `maxAge` instead of living
/// for the session. Main-actor alongside its callers, so no locking.
final class CachingHotelSearcher: HotelSearching {
    private struct Key: Hashable {
        let coordinate: Coordinate
        let offset: Int
    }

    private struct Entry {
        let page: HotelPage
        let expiresAt: ContinuousClock.Instant
    }

    private let wrapped: any HotelSearching
    private let maxAge: Duration
    private let clock: ContinuousClock
    private var cache: [Key: Entry] = [:]

    init(
        wrapping wrapped: any HotelSearching,
        maxAge: Duration = .seconds(10 * 60),
        clock: ContinuousClock = ContinuousClock()
    ) {
        self.wrapped = wrapped
        self.maxAge = maxAge
        self.clock = clock
    }

    func hotels(near coordinate: Coordinate, offset: Int) async throws -> HotelPage {
        let key = Key(coordinate: coordinate, offset: offset)
        if let entry = cache[key], entry.expiresAt > clock.now {
            return entry.page
        }

        let page = try await wrapped.hotels(near: coordinate, offset: offset)
        // Only successes get cached — failures (including cancellation)
        // stay retryable.
        cache[key] = Entry(page: page, expiresAt: clock.now + maxAge)
        cache = cache.filter { $0.value.expiresAt > clock.now }
        return page
    }
}
