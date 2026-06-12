import Foundation

/// `HotelsRepository` backed by the ResortPass hotel search endpoint.
nonisolated struct LiveHotelsRepository: HotelsRepository {
    private let client: any APIClient
    /// Page size specified by the task brief.
    private let pageSize = 30

    init(client: any APIClient) {
        self.client = client
    }

    func hotels(near coordinate: Coordinate) async throws -> [Hotel] {
        let request = HotelSearchRequest(
            location: .init(latitude: coordinate.latitude, longitude: coordinate.longitude),
            limit: pageSize,
            offset: 0
        )
        let endpoint = try Endpoint.post("search/algolia_hotels_v7", json: request)
        let response: HotelSearchResponseDTO = try await client.send(endpoint)

        // Currency arrives once at the top level; bake it into each price so
        // the domain model is self-contained.
        let symbol = response.currency?.symbol ?? "$"
        return (response.hotels?.elements ?? []).compactMap {
            $0.toDomain(currencySymbol: symbol)
        }
    }
}
