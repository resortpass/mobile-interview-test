/// Wire representation of an autocomplete result.
///
/// Only identity fields are required; everything else is optional so a partial
/// payload degrades during mapping instead of failing the whole response.
/// Keys are converted from snake_case by the client's decoder.
nonisolated struct PlaceDTO: Decodable, Sendable {
    let id: Int
    let name: String
    let type: String?
    let countryCode: String?
    let latitude: Double?
    let longitude: Double?
}

nonisolated extension PlaceDTO {
    /// Maps to the domain model.
    ///
    /// Returns `nil` when the entry has no coordinate: such a row could not
    /// drive the hotel search and would dead-end on tap, so it's dropped.
    func toDomain() -> Place? {
        guard let latitude, let longitude else { return nil }
        return Place(
            id: id,
            name: name,
            kind: type.flatMap(Place.Kind.init(rawValue:)) ?? .unknown,
            countryCode: countryCode,
            coordinate: Coordinate(latitude: latitude, longitude: longitude)
        )
    }
}
