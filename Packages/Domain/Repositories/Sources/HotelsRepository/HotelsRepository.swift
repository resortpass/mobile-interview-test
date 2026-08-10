//
//  HotelsRepository.swift
//  HotelsRepository
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import Models

/// Screen 2's data source: the store is the source of truth, the client refills it.
public struct HotelsRepository: Sendable {

    /// The stored listing for a place, re-emitted after every write.
    public var observe: @Sendable (_ place: Place) -> AsyncStream<PlaceHotels?>

    /// Fetches the first page and reconciles it with what is stored.
    public var refresh: @Sendable (_ place: Place) async throws -> Void

    /// Fetches the next page, if there is one, and appends it.
    public var loadNextPage: @Sendable (_ place: Place) async throws -> Void

    public init(
        observe: @escaping @Sendable (_ place: Place) -> AsyncStream<PlaceHotels?>,
        refresh: @escaping @Sendable (_ place: Place) async throws -> Void,
        loadNextPage: @escaping @Sendable (_ place: Place) async throws -> Void
    ) {
        self.observe = observe
        self.refresh = refresh
        self.loadNextPage = loadNextPage
    }
}

public extension HotelsRepository {

    /// No store, no network — a canned listing for previews and tests.
    static func stub(_ listing: PlaceHotels? = nil) -> HotelsRepository {
        HotelsRepository(
            observe: { _ in
                AsyncStream {
                    $0.yield(listing)
                    $0.finish()
                }
            },
            refresh: { _ in
            },
            loadNextPage: { _ in
            }
        )
    }
}
