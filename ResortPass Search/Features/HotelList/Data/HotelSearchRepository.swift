import Foundation

struct HotelSearchRepository: HotelSearching {
    let client: HTTPClient

    // The product spec fixes pages at 30 results.
    private static let pageSize = 30

    private struct RequestBody: Encodable {
        struct Location: Encodable {
            let latitude: Double
            let longitude: Double
        }

        let location: Location
        let limit: Int
        let offset: Int
    }

    func hotels(near coordinate: Coordinate, offset: Int) async throws -> HotelPage {
        let body = RequestBody(
            location: .init(
                latitude: coordinate.latitude,
                longitude: coordinate.longitude
            ),
            limit: Self.pageSize,
            offset: offset
        )
        let endpoint = Endpoint(
            path: "search/algolia_hotels_v7",
            method: .post,
            body: try JSONEncoder().encode(body)
        )

        let response: HotelsResponseDTO = try await client.send(endpoint)
        let currencyCode = response.currency?.isoCode ?? "USD"

        // A non-empty payload where nothing decodes is an error, not
        // "no results".
        guard !response.hotels.elements.isEmpty || response.hotels.totalCount == 0 else {
            throw APIError.decoding
        }

        let hotels = response.hotels.elements.compactMap {
            Hotel(dto: $0, currencyCode: currencyCode)
        }

        guard !hotels.isEmpty || response.hotels.elements.isEmpty else {
            throw APIError.decoding
        }

        return HotelPage(
            hotels: hotels,
            // Judged on the raw count, not the mapped one — decoding drops
            // can shrink a page without the index being exhausted.
            nextOffset: response.hotels.totalCount >= Self.pageSize
                ? offset + Self.pageSize
                : nil
        )
    }
}
