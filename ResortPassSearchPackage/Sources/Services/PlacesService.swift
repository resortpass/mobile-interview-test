import Dependencies
import DependenciesMacros
import Models
import ResortPassSearchAPIClient

@DependencyClient
public struct PlacesService: Sendable {
    public var autocomplete: @Sendable (_ terms: String) async throws -> [Models.Place]
}

extension PlacesService: DependencyKey {
    public static let liveValue = PlacesService(
        autocomplete: { terms in
            @Dependency(\.apiClient) var apiClient
            let places = try await apiClient.autocompletePlaces(terms: terms)
            return places.compactMap(Models.Place.init(apiPlace:))
        },
    )

    public static var testValue: PlacesService {
        PlacesService()
    }
}

public extension DependencyValues {
    var placesService: PlacesService {
        get { self[PlacesService.self] }
        set { self[PlacesService.self] = newValue }
    }
}

private extension Models.Place {
    /// Drops places without coordinates because they cannot drive hotel search.
    init?(apiPlace: ResortPassSearchAPIClient.Place) {
        guard
            let latitude = apiPlace.latitude?.doubleValue,
            let longitude = apiPlace.longitude?.doubleValue
        else { return nil }
        self.init(
            id: apiPlace.id,
            name: apiPlace.name,
            type: PlaceType(rawValue: apiPlace._type) ?? .unknown,
            latitude: latitude,
            longitude: longitude,
        )
    }
}

private extension ResortPassSearchAPIClient.Coordinate {
    /// Converts the API's number-or-string coordinate union.
    var doubleValue: Double? {
        switch self {
        case .case1(let number): number
        case .case2(let string): Double(string)
        }
    }
}
