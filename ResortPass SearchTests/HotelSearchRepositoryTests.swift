import Foundation
import Testing
@testable import ResortPass_Search

struct HotelSearchRepositoryTests {
    private let client = HTTPClientStub()

    private var repository: HotelSearchRepository {
        HotelSearchRepository(client: client)
    }

    private let miami = Coordinate(latitude: 25.7616798, longitude: -80.1917902)

    @Test func postsTheSpecifiedRequestBody() async throws {
        client.result = .success(Data(#"{"hotels": []}"#.utf8))

        _ = try await repository.hotels(near: miami, offset: 0)

        let endpoint = try #require(client.sentEndpoints.first)
        #expect(endpoint.path == "search/algolia_hotels_v7")
        #expect(endpoint.method == .post)

        let body = try #require(endpoint.body)
        let json = try #require(
            try JSONSerialization.jsonObject(with: body) as? [String: Any]
        )
        let location = try #require(json["location"] as? [String: Any])
        #expect(location["latitude"] as? Double == 25.7616798)
        #expect(location["longitude"] as? Double == -80.1917902)
        #expect(json["limit"] as? Int == 30)
        #expect(json["offset"] as? Int == 0)
    }

    @Test func mapsHotelsUsingTheResponseCurrency() async throws {
        client.result = .success(Data("""
        {"currency": {"iso_code": "EUR"},
         "hotels": [{"id": 1, "objectID": "1:2", "name": "Hotel Uno",
                     "products": [{"name": "Day Pass", "price": 45.0,
                                   "product_type_name": "Day Pass"}]}]}
        """.utf8))

        let hotels = try await repository.hotels(near: miami, offset: 0).hotels

        #expect(hotels.count == 1)
        #expect(hotels[0].priceInfo?.currencyCode == "EUR")
    }

    @Test func emptyHotelsArrayMeansGenuinelyNoResults() async throws {
        client.result = .success(Data(#"{"hotels": []}"#.utf8))

        let hotels = try await repository.hotels(near: miami, offset: 0).hotels

        #expect(hotels.isEmpty)
    }

    @Test func fullRawPageYieldsNextOffsetShortPageEndsPaging() async throws {
        let rows = (1...30)
            .map { #"{"id": \#($0), "name": "Hotel \#($0)"}"# }
            .joined(separator: ",")
        client.result = .success(Data(#"{"hotels": [\#(rows)]}"#.utf8))

        let fullPage = try await repository.hotels(near: miami, offset: 30)

        let body = try #require(client.sentEndpoints.last?.body)
        let json = try #require(
            try JSONSerialization.jsonObject(with: body) as? [String: Any]
        )
        #expect(json["offset"] as? Int == 30)
        #expect(fullPage.hotels.count == 30)
        #expect(fullPage.nextOffset == 60)

        client.result = .success(Data(#"{"hotels": [{"id": 1, "name": "Solo"}]}"#.utf8))
        let shortPage = try await repository.hotels(near: miami, offset: 60)

        #expect(shortPage.nextOffset == nil)
    }

    @Test func fullyUnusablePayloadThrowsInsteadOfReturningEmpty() async {
        client.result = .success(Data("""
        {"hotels": [{"id": 1, "name": ""}, {"id": "wrong-type"}]}
        """.utf8))

        await #expect(throws: APIError.decoding) {
            _ = try await repository.hotels(near: miami, offset: 0)
        }
    }
}
