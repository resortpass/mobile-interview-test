import Foundation

/// Backend environment configuration.
///
/// Only staging exists for this exercise, but modeling the base URL explicitly
/// (instead of burying string literals in repositories) keeps the door open for
/// dev/prod build schemes later.
nonisolated struct APIEnvironment: Sendable {
    let baseURL: URL

    static let staging = APIEnvironment(
        baseURL: URL(string: "https://staging-app.resortpass.com/api")!
    )
}
