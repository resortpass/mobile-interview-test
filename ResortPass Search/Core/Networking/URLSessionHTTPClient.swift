import Foundation

struct URLSessionHTTPClient: HTTPClient {
    let baseURL: URL
    var session: URLSession = .shared

    func send(_ endpoint: Endpoint) async throws -> Data {
        let request = try endpoint.urlRequest(baseURL: baseURL)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch let error as URLError where error.code == .cancelled && Task.isCancelled {
            // Our own task was cancelled — a newer request took over.
            throw CancellationError()
        } catch {
            // Includes URLError(.cancelled) when our task was NOT
            // cancelled (the connection died externally) — a real failure.
            throw APIError.transport
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.transport
        }
        guard (200..<300).contains(httpResponse.statusCode) else {
            throw APIError.server(statusCode: httpResponse.statusCode)
        }
        return data
    }
}
