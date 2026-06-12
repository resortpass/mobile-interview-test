import Foundation

/// Abstraction over HTTP transport.
///
/// Repositories depend on this protocol rather than `URLSession`, so they can be
/// tested against a stub and the transport can grow capabilities (auth, retry,
/// logging) without touching feature code.
nonisolated protocol APIClient: Sendable {
    func send<Response: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> Response
}

/// `URLSession`-backed client.
///
/// Implemented as an actor so request building and JSON decoding run off the
/// main actor without manual executor hopping; concurrent requests still make
/// progress because the actor is released at every `await`.
actor URLSessionAPIClient: APIClient {
    private let environment: APIEnvironment
    private let session: URLSession
    private let decoder: JSONDecoder

    init(environment: APIEnvironment, session: URLSession = .shared) {
        self.environment = environment
        self.session = session
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        self.decoder = decoder
    }

    func send<Response: Decodable & Sendable>(_ endpoint: Endpoint) async throws -> Response {
        let request = try makeRequest(for: endpoint)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch let urlError as URLError where urlError.code == .cancelled {
            // Normalize URLSession's cancellation into Swift Concurrency's so
            // callers handle "superseded request" through a single code path.
            throw CancellationError()
        } catch is CancellationError {
            throw CancellationError()
        } catch let urlError as URLError {
            throw APIError.transport(urlError)
        } catch {
            throw APIError.unexpectedResponse
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.unexpectedResponse
        }
        guard (200..<300).contains(http.statusCode) else {
            throw APIError.server(statusCode: http.statusCode)
        }

        do {
            return try decoder.decode(Response.self, from: data)
        } catch {
            throw APIError.decoding(error)
        }
    }

    private func makeRequest(for endpoint: Endpoint) throws -> URLRequest {
        guard var components = URLComponents(
            url: environment.baseURL.appendingPathComponent(endpoint.path),
            resolvingAgainstBaseURL: false
        ) else { throw APIError.invalidRequest }

        if !endpoint.queryItems.isEmpty {
            components.queryItems = endpoint.queryItems
        }
        guard let url = components.url else { throw APIError.invalidRequest }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        request.httpBody = endpoint.body
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if endpoint.body != nil {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        return request
    }
}
