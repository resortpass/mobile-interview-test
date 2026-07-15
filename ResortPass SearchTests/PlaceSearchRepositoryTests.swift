import Foundation
import Testing
@testable import ResortPass_Search

struct PlaceSearchRepositoryTests {
    private let client = HTTPClientStub()

    private var repository: PlaceSearchRepository {
        PlaceSearchRepository(client: client)
    }

    @Test func mapsWirePlacesToDomainPlaces() async throws {
        client.result = .success(Data("""
        [{"id": 14, "name": "Miami, Florida", "type": "city",
          "latitude": 25.76, "longitude": -80.19}]
        """.utf8))

        let places = try await repository.places(matching: "Miami")

        #expect(places == [
            Place(numericID: 14, name: "Miami, Florida", kind: .city,
                  coordinate: Coordinate(latitude: 25.76, longitude: -80.19))
        ])
    }

    @Test func sendsTermLimitAndOffsetAsQuery() async throws {
        client.result = .success(Data("[]".utf8))

        _ = try await repository.places(matching: "Miami")

        let endpoint = try #require(client.sentEndpoints.first)
        #expect(endpoint.path == "search/places/autocomplete")
        #expect(endpoint.queryItems == [
            URLQueryItem(name: "terms", value: "Miami"),
            URLQueryItem(name: "limit", value: "10"),
            URLQueryItem(name: "offset", value: "0"),
        ])
    }

    @Test func emptyPayloadMeansGenuinelyNoResults() async throws {
        client.result = .success(Data("[]".utf8))

        let places = try await repository.places(matching: "zzz")

        #expect(places.isEmpty)
    }

    @Test func fullyUnusablePayloadThrowsInsteadOfReturningEmpty() async {
        client.result = .success(Data("""
        [{"id": 1, "name": "Missing Coordinates", "type": "city"},
         {"id": "wrong-type", "name": "Broken"}]
        """.utf8))

        await #expect(throws: APIError.decoding) {
            _ = try await repository.places(matching: "Miami")
        }
    }

    @Test func partiallyUnusablePayloadKeepsTheGoodElements() async throws {
        client.result = .success(Data("""
        [{"id": 1, "name": "Valid", "type": "city", "latitude": 1, "longitude": 2},
         {"id": "wrong-type", "name": "Broken"}]
        """.utf8))

        let places = try await repository.places(matching: "Miami")

        #expect(places.map(\.name) == ["Valid"])
    }
}
