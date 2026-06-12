import Foundation

/// Errors surfaced by the networking layer.
///
/// `CancellationError` is deliberately *not* represented here: cancelled requests
/// are rethrown as `CancellationError` so view models can tell "this request was
/// superseded" apart from genuine failures and avoid flashing error UI mid-typing.
nonisolated enum APIError: Error {
    /// The endpoint could not be turned into a valid `URLRequest`.
    case invalidRequest
    /// The request never produced an HTTP response (offline, DNS, timeout, ...).
    case transport(URLError)
    /// The server answered with a non-2xx status code.
    case server(statusCode: Int)
    /// The payload could not be decoded into the expected type.
    case decoding(Error)
    /// Anything else that should never happen (e.g. a non-HTTP response).
    case unexpectedResponse
}

nonisolated extension APIError {
    /// A short, user-presentable description used by error states in the UI.
    var userMessage: String {
        switch self {
        case .transport(let error) where error.code == .notConnectedToInternet:
            "You appear to be offline. Check your connection and try again."
        case .transport:
            "We couldn't reach ResortPass. Please try again."
        case .server:
            "The ResortPass service is having trouble right now. Please try again."
        case .invalidRequest, .decoding, .unexpectedResponse:
            "Something went wrong on our side. Please try again."
        }
    }
}

nonisolated extension Error {
    /// Maps any thrown error to a message suitable for an error state view.
    var presentableMessage: String {
        (self as? APIError)?.userMessage ?? "Something went wrong. Please try again."
    }
}
