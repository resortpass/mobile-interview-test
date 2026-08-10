//
//  HotelsRepositoryLive.swift
//  HotelsRepositoryLive
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import HotelsClient
import HotelsRepository
import Models
import Storage

public extension HotelsRepository {

    static func live(client: HotelsClient, store: any Store) -> HotelsRepository {
        /// Fetches a page and reconciles it with the stored listing. Hotels are saved on their own
        /// as well: a store need not normalise the listing's graph, and the write is idempotent for
        /// one that does.
        @Sendable func load(_ place: Place, offset: Int) async throws {
            let fresh = try await client.hotels(place, offset)

            try await store.save(fresh.hotels.map(\.hotel))

            let existing = try await store.element(PlaceHotels.self, id: place.id)
            try await store.save([reconcile(existing: existing, fresh: fresh, offset: offset)])
        }

        return HotelsRepository(
            observe: { place in
                store.observe(PlaceHotels.self, id: place.id)
            },
            refresh: { place in
                try await load(place, offset: 0)
            },
            loadNextPage: { place in
                guard let existing = try await store.element(PlaceHotels.self, id: place.id), existing.hasMore else {
                    return
                }
                try await load(place, offset: existing.nextOffset)
            }
        )
    }
}
