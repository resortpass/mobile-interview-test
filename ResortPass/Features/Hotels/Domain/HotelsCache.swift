/// Session-scoped, in-memory cache of hotel results keyed by the searched
/// coordinate.
///
/// Created once by the composition root and shared across
/// `HotelListViewModel` instances, so re-selecting a place renders its
/// previous results instantly instead of refetching and re-showing skeletons.
/// Entries live for the app session; day-pass inventory churns slowly enough
/// that a TTL or eviction policy isn't worth the complexity at this scale.
@MainActor
final class HotelsCache {
    private var storage: [Coordinate: [Hotel]] = [:]

    func hotels(near coordinate: Coordinate) -> [Hotel]? {
        storage[coordinate]
    }

    func store(_ hotels: [Hotel], near coordinate: Coordinate) {
        storage[coordinate] = hotels
    }
}
