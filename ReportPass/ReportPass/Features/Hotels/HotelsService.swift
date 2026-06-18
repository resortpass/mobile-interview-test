import Foundation

struct HotelsRequest: Encodable {
    struct Location: Encodable {
        let latitude: Double
        let longitude: Double
    }
    let location: Location
    let limit: Int
    let offset: Int
}

protocol HotelsService: Sendable {
    func hotels(near latitude: Double, longitude: Double, limit: Int, offset: Int) async throws -> HotelsResponse
}

final class LiveHotelsService: HotelsService {
    private let client: APIClient
    private let encoder: JSONEncoder

    init(client: APIClient, encoder: JSONEncoder = JSONEncoder()) {
        self.client = client
        self.encoder = encoder
    }

    func hotels(
        near latitude: Double,
        longitude: Double,
        limit: Int = 30,
        offset: Int = 0
    ) async throws -> HotelsResponse {
        let body = HotelsRequest(
            location: .init(latitude: latitude, longitude: longitude),
            limit: limit,
            offset: offset
        )
        let data: Data
        do {
            data = try encoder.encode(body)
        } catch {
            throw APIError.from(error)
        }
        let endpoint = Endpoint(
            path: "api/search/algolia_hotels_v7",
            method: .post,
            body: data
        )
        return try await client.send(endpoint, as: HotelsResponse.self)
    }
}
