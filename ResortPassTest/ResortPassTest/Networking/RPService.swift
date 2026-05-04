import Foundation

enum RPService {
    case searchPlacesAutocomplete(terms: String, limit: Int = 10, offset: Int = 0)
    case searchHotels(latitude: Double, longitude: Double, limit: Int = 30, offset: Int = 0)

    var baseURL: URL {
        URL(string: "https://staging-app.resortpass.com")!
    }

    var path: String {
        switch self {
        case .searchPlacesAutocomplete:
            return "/api/search/places/autocomplete"
        case .searchHotels:
            return "/api/search/algolia_hotels_v7"
        }
    }

    var method: String {
        switch self {
        case .searchPlacesAutocomplete:
            return "GET"
        case .searchHotels:
            return "POST"
        }
    }

    var queryItems: [URLQueryItem] {
        switch self {
        case let .searchPlacesAutocomplete(terms, limit, offset):
            return [
                URLQueryItem(name: "terms", value: terms),
                URLQueryItem(name: "limit", value: String(limit)),
                URLQueryItem(name: "offset", value: String(offset))
            ]
        case .searchHotels:
            return []
        }
    }

    var body: Data? {
        switch self {
        case .searchPlacesAutocomplete:
            return nil
        case let .searchHotels(latitude, longitude, limit, offset):
            let payload = HotelSearchRequest(
                location: .init(latitude: latitude, longitude: longitude),
                limit: limit,
                offset: offset
            )
            return try? JSONEncoder().encode(payload)
        }
    }

    func makeRequest() throws -> URLRequest {
        guard var components = URLComponents(url: baseURL.appending(path: path), resolvingAgainstBaseURL: false) else {
            throw RPServiceError.invalidURL
        }

        components.queryItems = queryItems

        guard let url = components.url else {
            throw RPServiceError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.timeoutInterval = 30
        request.httpBody = body

        if body != nil {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        return request
    }
}

private struct HotelSearchRequest: Encodable {
    let location: Location
    let limit: Int
    let offset: Int

    struct Location: Encodable {
        let latitude: Double
        let longitude: Double
    }
}

enum RPServiceError: LocalizedError, Equatable {
    case invalidURL
    case invalidResponse
    case badStatusCode(Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request could not be created."
        case .invalidResponse:
            return "The server returned an invalid response."
        case let .badStatusCode(statusCode):
            return "The server returned status code \(statusCode)."
        }
    }
}
