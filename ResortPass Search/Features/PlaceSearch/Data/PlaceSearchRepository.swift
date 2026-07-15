import Foundation

struct PlaceSearchRepository: PlaceSearching {
    let client: HTTPClient

    // The product spec fixes this at 10 suggestions, first page only.
    private static let resultLimit = 10

    func places(matching term: String) async throws -> [Place] {
        let endpoint = Endpoint(
            path: "search/places/autocomplete",
            queryItems: [
                URLQueryItem(name: "terms", value: term),
                URLQueryItem(name: "limit", value: String(Self.resultLimit)),
                URLQueryItem(name: "offset", value: "0"),
            ]
        )
        let response: LossyDecodableArray<PlaceDTO> = try await client.send(endpoint)
        let places = response.elements.compactMap(Place.init(dto:))

        // A non-empty payload yielding zero usable places is a broken API
        // contract, not "no results".
        guard !places.isEmpty || response.totalCount == 0 else {
            throw APIError.decoding
        }
        return places
    }
}
