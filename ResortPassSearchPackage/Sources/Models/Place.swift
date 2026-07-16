/// Autocomplete result containing only fields used by the app.
public struct Place: Equatable, Hashable, Identifiable, Sendable {
    public enum PlaceType: String, Equatable, Hashable, Sendable {
        case alias
        case city
        case country
        case hotel
        case state
        case unknown
    }

    public let id: Int
    public let name: String
    public let type: PlaceType
    public let latitude: Double
    public let longitude: Double

    public init(
        id: Int,
        name: String,
        type: PlaceType,
        latitude: Double,
        longitude: Double,
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.latitude = latitude
        self.longitude = longitude
    }
}
