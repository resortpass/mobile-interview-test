import Foundation

final class RPServiceManager {
    static let shared = RPServiceManager()

    private let session: URLSession
    private let decoder: JSONDecoder

    init(
        session: URLSession = .shared,
        decoder: JSONDecoder = JSONDecoder()
    ) {
        self.session = session
        self.decoder = decoder
    }
    
    // MARK: List of Requests

    func searchPlacesAutocomplete(terms: String) async throws -> [Place] {
        let request = try RPService.searchPlacesAutocomplete(terms: terms).makeRequest()
        return try await performRequest([Place].self, with: request)
    }

    func searchHotels(
        latitude: Double,
        longitude: Double
    ) async throws -> HotelSearchResponse {
        let request = try RPService.searchHotels(
            latitude: latitude,
            longitude: longitude
        ).makeRequest()
        return try await performRequest(HotelSearchResponse.self, with: request)
    }

    // MARK: Main Generic Request

    private func performRequest<Response: Decodable>(
        _ responseType: Response.Type,
        with request: URLRequest
    ) async throws -> Response {
        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw RPServiceError.invalidResponse
        }

        guard (200 ..< 300).contains(httpResponse.statusCode) else {
            throw RPServiceError.badStatusCode(httpResponse.statusCode)
        }

        return try decoder.decode(responseType, from: data)
    }
}
