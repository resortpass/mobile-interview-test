import Foundation

struct HotelPage: Hashable {
    let hotels: [Hotel]
    /// nil when this page is the last one.
    let nextOffset: Int?
}

protocol HotelSearching: Sendable {
    func hotels(near coordinate: Coordinate, offset: Int) async throws -> HotelPage
}
