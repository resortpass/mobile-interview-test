import Foundation

nonisolated enum APIError: Error, Equatable {
    case invalidRequest
    case transport
    case server(statusCode: Int)
    case decoding

    var userMessage: String {
        switch self {
        case .invalidRequest, .decoding:
            return "Something went wrong on our end. Please try again."
        case .transport:
            return "Unable to connect. Check your connection and try again."
        case .server:
            return "The server had a problem. Please try again."
        }
    }

    /// Returns the user-presentable message for a real failure, or nil
    /// when the task was superseded by newer work that now owns the UI.
    /// Reads `Task.isCancelled` from the calling task, so it must be
    /// called directly inside the catch block.
    static func failureMessage(for error: Error) -> String? {
        guard !Task.isCancelled else { return nil }
        return ((error as? APIError) ?? .transport).userMessage
    }
}
