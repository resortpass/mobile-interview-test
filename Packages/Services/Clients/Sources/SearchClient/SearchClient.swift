//
//  SearchClient.swift
//  SearchClient
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Models
import Networking

/// Screen 1 — autocomplete. Feature-facing closure client.
public struct SearchClient: Sendable {

    public enum Error: Swift.Error, Sendable {

        case unimplemented
    }

    public var autocomplete: @Sendable (_ terms: String) async throws -> [Place]

    public init(autocomplete: @escaping @Sendable (_ terms: String) async throws -> [Place]) {
        self.autocomplete = autocomplete
    }

    /// Preview/test double — no transport, no network.
    public static func stub(_ places: [Place]) -> SearchClient {
        SearchClient { _ in
            places
        }
    }

    public static let failing = SearchClient { _ in
        throw Error.unimplemented
    }
}
