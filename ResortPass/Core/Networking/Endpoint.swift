import Foundation

/// A declarative description of a single API call, decoupled from `URLSession`.
///
/// Repositories build values of this type; the `APIClient` turns them into
/// requests. This keeps feature code free of transport details and makes
/// request construction trivially unit-testable.
nonisolated struct Endpoint: Sendable {
    enum Method: String, Sendable {
        case get = "GET"
        case post = "POST"
    }

    var method: Method = .get
    /// Path relative to the environment's base URL, e.g. `"search/places/autocomplete"`.
    var path: String
    var queryItems: [URLQueryItem] = []
    var body: Data?

    /// Convenience for endpoints with a JSON body, encoded with snake_case keys
    /// to match the ResortPass API conventions.
    static func post(_ path: String, json body: some Encodable) throws -> Endpoint {
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        return Endpoint(method: .post, path: path, body: try encoder.encode(body))
    }
}
