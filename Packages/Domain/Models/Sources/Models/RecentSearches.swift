//
//  RecentSearches.swift
//  Models
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

public struct RecentSearches: Codable, Sendable, Equatable, Identifiable {

    public let id: String              // a single record — always "recents"
    public var places: [Place]

    public init(id: String, places: [Place]) {
        self.id = id
        self.places = places
    }

    public static let recordID = "recents"

    /// How many searches the idle screen offers back. From the brief.
    public static let limit = 5

    /// Move `place` to the front (dedup by id) and cap the list — the LRU update.
    public func adding(_ place: Place, limit: Int = RecentSearches.limit) -> RecentSearches {
        var next = places.filter { $0.id != place.id }
        next.insert(place, at: 0)
        if next.count > limit { next = Array(next.prefix(limit)) }
        return RecentSearches(id: id, places: next)
    }
}
