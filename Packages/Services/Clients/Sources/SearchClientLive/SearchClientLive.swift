//
//  SearchClientLive.swift
//  SearchClientLive
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import ResilientDecoding
import Networking
import Models
import SearchClient

private enum SearchResource {

    /// How many suggestions the autocomplete endpoint is asked for.
    static let pageSize = 10

    /// Top-level array → Resilient<Place>, so one malformed place drops instead of failing the list.
    static func autocomplete(terms: String, limit: Int = pageSize, offset: Int = 0) -> Request<Resilient<Place>> {
        Request(
            path: "/api/search/places/autocomplete",
            query: ["terms": terms, "limit": "\(limit)", "offset": "\(offset)"]
        )
    }
}

public extension SearchClient {

    static func live(_ transport: any Transport) -> SearchClient {
        SearchClient { terms in
            try await transport.send(SearchResource.autocomplete(terms: terms)).wrappedValue
        }
    }
}
