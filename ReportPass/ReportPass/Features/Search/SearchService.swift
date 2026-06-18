import Foundation

protocol SearchService: Sendable {
    func autocomplete(terms: String, limit: Int, offset: Int) async throws -> [Place]
}

final class LiveSearchService: SearchService {
    private let client: APIClient

    init(client: APIClient) {
        self.client = client
    }

    func autocomplete(terms: String, limit: Int = 10, offset: Int = 0) async throws -> [Place] {
        let endpoint = Endpoint(
            path: "api/search/places/autocomplete",
            method: .get,
            queryItems: [
                URLQueryItem(name: "terms", value: terms),
                URLQueryItem(name: "limit", value: String(limit)),
                URLQueryItem(name: "offset", value: String(offset))
            ]
        )
        return try await client.send(endpoint, as: [Place].self)
    }
}
