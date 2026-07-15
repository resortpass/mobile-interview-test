import Observation

/// In-memory only — the spec defines no persistence or accounts yet.
@MainActor
@Observable
final class FavoritesStore {
    private(set) var favoritesByHotelID: [Hotel.ID: Bool] = [:]

    func isFavorite(_ hotelID: Hotel.ID) -> Bool {
        favoritesByHotelID[hotelID] ?? false
    }

    func toggleFavorite(_ hotelID: Hotel.ID) {
        favoritesByHotelID[hotelID] = !isFavorite(hotelID)
    }
}
