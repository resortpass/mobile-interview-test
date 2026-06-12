import Foundation

/// `PlacesRepository` backed by the ResortPass autocomplete endpoint.
nonisolated struct LivePlacesRepository: PlacesRepository {
    private let client: any APIClient
    /// Page size specified by the task brief.
    private let pageSize = 10

    init(client: any APIClient) {
        self.client = client
    }

    func places(matching term: String) async throws -> [Place] {
        let endpoint = Endpoint(
            path: "search/places/autocomplete",
            queryItems: [
                URLQueryItem(name: "terms", value: term),
                URLQueryItem(name: "limit", value: String(pageSize)),
                URLQueryItem(name: "offset", value: "0"),
            ]
        )
        let results: LossyArray<PlaceDTO> = try await client.send(endpoint)
        return results.elements.compactMap { $0.toDomain() }
    }
}
