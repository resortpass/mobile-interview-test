//
//  SearchRepository.swift
//  SearchRepository
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import Models

/// Screen 1's data source. Autocomplete is deliberately simple — a straight fetch; the
/// view model debounces and cancels. The only persistence here is **recent searches**
/// (LRU, capped, stored) so the idle screen can offer quick re-access across launches.
public struct SearchRepository: Sendable {

    /// Autocomplete — no cache on the path; the VM cancels the previous call.
    public var search: @Sendable (_ terms: String) async throws -> [Place]

    /// Record that the user selected `place` (moves it to the front of the LRU list).
    public var recordSelection: @Sendable (_ place: Place) async throws -> Void

    /// Live recent-searches list — re-emits whenever it changes.
    public var recents: @Sendable () -> AsyncStream<[Place]>

    public init(
        search: @escaping @Sendable (_ terms: String) async throws -> [Place],
        recordSelection: @escaping @Sendable (_ place: Place) async throws -> Void,
        recents: @escaping @Sendable () -> AsyncStream<[Place]>
    ) {
        self.search = search
        self.recordSelection = recordSelection
        self.recents = recents
    }
}

public extension SearchRepository {

    /// No store, no network — canned places for previews/tests.
    static func stub(_ places: [Place]) -> SearchRepository {
        SearchRepository(
            search: { _ in
                places
            },
            recordSelection: { _ in },
            recents: { AsyncStream { $0.finish() } }
        )
    }
}
