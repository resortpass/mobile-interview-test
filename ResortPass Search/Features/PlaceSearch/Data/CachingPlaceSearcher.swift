import Foundation

/// Session-lifetime LRU cache over place search. Runs on the main actor
/// alongside its view-model callers, so the dictionary needs no locking.
final class CachingPlaceSearcher: PlaceSearching {
    private let wrapped: any PlaceSearching
    private let capacity: Int

    private var cache: [String: [Place]] = [:]
    private var recency: [String] = []

    init(wrapping wrapped: any PlaceSearching, capacity: Int = 128) {
        precondition(capacity > 0)
        self.wrapped = wrapped
        self.capacity = capacity
    }

    func places(matching term: String) async throws -> [Place] {
        let key = term
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        if let hit = cache[key] {
            markUsed(key)
            return hit
        }

        let places = try await wrapped.places(matching: term)
        // Only successes get cached — failures (including cancellation)
        // stay retryable.
        cache[key] = places
        markUsed(key)
        if cache.count > capacity, let evicted = recency.first {
            recency.removeFirst()
            cache[evicted] = nil
        }
        return places
    }

    private func markUsed(_ key: String) {
        if let index = recency.firstIndex(of: key) {
            recency.remove(at: index)
        }
        recency.append(key)
    }
}
