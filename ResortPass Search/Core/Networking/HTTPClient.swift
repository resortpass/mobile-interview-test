import Foundation

protocol HTTPClient: Sendable {
    /// Implementations should surface `CancellationError` when the
    /// surrounding task is cancelled, not report a failure.
    func send(_ endpoint: Endpoint) async throws -> Data
}

extension HTTPClient {
    // @concurrent because hotel search payloads run to hundreds of
    // kilobytes — decoding on the main actor would drop frames during
    // the push animation.
    @concurrent
    nonisolated func send<Response: Decodable & Sendable>(
        _ endpoint: Endpoint
    ) async throws -> Response {
        let data = try await send(endpoint)
        do {
            return try JSONDecoder.api.decode(Response.self, from: data)
        } catch {
            throw APIError.decoding
        }
    }
}

extension JSONDecoder {
    // A fresh instance per call: JSONDecoder isn't Sendable and these run
    // off the main actor.
    nonisolated static var api: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }
}
