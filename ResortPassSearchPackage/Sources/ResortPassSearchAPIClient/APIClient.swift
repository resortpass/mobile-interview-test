import Dependencies
import DependenciesMacros
import Foundation
import OpenAPIRuntime

public typealias Place = Components.Schemas.Place
public typealias Coordinate = Components.Schemas.Coordinate
public typealias Hotel = Components.Schemas.Hotel
public typealias HotelSearchResponse = Components.Schemas.HotelSearchResponse

/// Injectable facade that keeps generated transport types behind operation-level closures.
@DependencyClient
public struct APIClient: Sendable {
    /// `GET /api/search/places/autocomplete` — locations matching the search terms.
    public var autocompletePlaces: @Sendable (_ terms: String) async throws -> [Place]
    /// `POST /api/search/algolia_hotels_v7` — hotels near a latitude/longitude.
    public var searchHotels: @Sendable (_ latitude: Double, _ longitude: Double) async throws -> HotelSearchResponse
}

extension APIClient: DependencyKey {
    public static var liveValue: APIClient {
        // The default URL comes from openapi.yaml and can be overridden at launch.
        guard let serverURL = try? Servers.Server1.url() else { return APIClient() }
        return .live(serverURL: serverURL)
    }

    public static var testValue: APIClient {
        APIClient()
    }
}

public extension DependencyValues {
    var apiClient: APIClient {
        get { self[APIClient.self] }
        set { self[APIClient.self] = newValue }
    }
}

public extension APIClient {
    static func live(serverURL: URL) -> APIClient {
        let client = Client.live(serverURL: serverURL)
        return APIClient(
            autocompletePlaces: { terms in
                let response = try await client.autocompletePlaces(
                    query: .init(terms: terms, limit: 10, offset: 0),
                )
                return try response.ok.body.json
            },
            searchHotels: { latitude, longitude in
                let response = try await client.searchHotels(
                    body: .json(.init(
                        location: .init(latitude: latitude, longitude: longitude),
                        limit: 30,
                        offset: 0,
                    )),
                )
                return try response.ok.body.json
            },
        )
    }
}
