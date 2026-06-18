import Foundation

enum APIError: Error, LocalizedError, Equatable {
    case invalidURL
    case invalidResponse
    case statusCode(Int)
    case decoding(String)
    case transport(String)
    case cancelled

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL is invalid."
        case .invalidResponse:
            return "Received an invalid response from the server."
        case .statusCode(let code):
            return "Server returned status code \(code)."
        case .decoding(let detail):
            return "Failed to parse the server response. \(detail)"
        case .transport(let detail):
            return "Network error: \(detail)"
        case .cancelled:
            return "The request was cancelled."
        }
    }

    static func from(_ error: Error) -> APIError {
        if let apiError = error as? APIError { return apiError }
        if error is CancellationError { return .cancelled }
        let nsError = error as NSError
        if nsError.domain == NSURLErrorDomain && nsError.code == NSURLErrorCancelled {
            return .cancelled
        }
        return .transport(nsError.localizedDescription)
    }
}
