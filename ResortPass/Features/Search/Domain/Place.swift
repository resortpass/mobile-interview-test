/// A geographic autocomplete suggestion — typically a city, but the API can
/// also return states, regions, or individual hotels.
nonisolated struct Place: Identifiable, Hashable, Sendable {
    enum Kind: String, Sendable {
        case city
        case state
        case region
        case country
        case hotel
        /// Forward-compatible bucket for types the API adds later.
        case unknown
    }

    let id: Int
    /// Display name, e.g. "Newport Beach, California".
    let name: String
    let kind: Kind
    let countryCode: String?
    /// Drives the hotel search on Screen 2.
    let coordinate: Coordinate
}

/// Minimal geographic coordinate. Defined in the domain layer so features
/// don't need CoreLocation for what is plain data.
nonisolated struct Coordinate: Hashable, Sendable {
    let latitude: Double
    let longitude: Double
}
