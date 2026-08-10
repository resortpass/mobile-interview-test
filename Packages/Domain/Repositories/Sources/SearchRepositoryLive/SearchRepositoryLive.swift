//
//  SearchRepositoryLive.swift
//  SearchRepositoryLive
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import Models
import SearchClient
import SearchRepository
import Storage

public extension SearchRepository {

    static func live(
        client: SearchClient,
        store: any Store,
        recentsLimit: Int = RecentSearches.limit
    ) -> SearchRepository {
        SearchRepository(
            search: { terms in
                try await client.autocomplete(terms)
            },
            recordSelection: { place in
                let current = try await store.element(RecentSearches.self, id: RecentSearches.recordID)
                    ?? RecentSearches(id: RecentSearches.recordID, places: [])
                try await store.save([current.adding(place, limit: recentsLimit)])
            },
            recents: {
                store.observe(RecentSearches.self).mapped { records in
                    records.first?.places ?? []
                }
            }
        )
    }
}
