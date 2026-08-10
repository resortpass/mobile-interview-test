//
//  RepositoriesTests.swift
//  RepositoriesTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import XCTest
import os
import Storage
import StorageSwiftData
import Models
import SearchClient
import HotelsClient

@testable import HotelsRepository
@testable import HotelsRepositoryLive
@testable import SearchRepository
@testable import SearchRepositoryLive

private func place(_ id: Int) -> Place { Place(id: id, name: "P\(id)", latitude: 1, longitude: 2) }
private func hotel(_ id: Int) -> Hotel { Hotel(id: id, name: "H\(id)") }
private func placeHotel(_ id: Int, _ dist: Double, at place: Place) -> PlaceHotel {
    PlaceHotel(place: place, hotel: hotel(id), distance: Distance(miles: dist, text: "\(dist) mi"))
}

private func listing(_ hotels: [PlaceHotel], at place: Place, total: Int) -> PlaceHotels {
    PlaceHotels(place: place, hotels: hotels, total: total, currency: Currency(symbol: "$", isoCode: "USD"))
}

/// Runs a test body against both backends the app can be handed: the plain in-memory store that
/// iOS 16 falls back to, and SwiftData's in-memory container used from 17 on. They persist a
/// listing very differently — one keeps the value as given, the other shreds it into rows and
/// rebuilds it — and a repository must not be able to tell which one it got.
private func eachStore(_ body: (any Store, String) async throws -> Void) async throws {
    try await body(InMemoryStore(), "InMemoryStore")

    if #available(iOS 17, macOS 14, *) {
        try await body(try SwiftDataStore.inMemory(), "SwiftDataStore")
    }
}

final class SearchRepositoryTests: XCTestCase {

    func testSearch_returnsClientResults() async throws {
        try await eachStore { store, backend in
            let repo = SearchRepository.live(client: SearchClient(autocomplete: { _ in
                [place(1), place(2)]
            }), store: store)

            let results = try await repo.search("mia")
            XCTAssertEqual(results.map(\.id), [1, 2], "\(backend)")
        }
    }

    func testRecents_lru_moveToFront_dedup_cap() async throws {
        try await eachStore { store, backend in
            let repo = SearchRepository.live(client: SearchClient(autocomplete: { _ in
                []
            }), store: store, recentsLimit: 3)

            for id in [1, 2, 3] {
                try await repo.recordSelection(place(id))
            }
            try await repo.recordSelection(place(1))
            try await repo.recordSelection(place(4))

            let record = try await store.element(RecentSearches.self, id: RecentSearches.recordID)
            XCTAssertEqual(record?.places.map(\.id), [4, 1, 3], "\(backend): selecting 1 again moved it up, 2 aged out")
        }
    }

    func testRecents_observeReemitsOnSelection() async throws {
        try await eachStore { store, backend in
            let repo = SearchRepository.live(client: SearchClient(autocomplete: { _ in
                []
            }), store: store)
            var iterator = repo.recents().makeAsyncIterator()

            let initial = await iterator.next()
            XCTAssertEqual(initial, [], "\(backend)")

            try await repo.recordSelection(place(5))
            let afterSelect = await iterator.next()
            XCTAssertEqual(afterSelect?.map(\.id), [5], "\(backend)")
        }
    }
}

final class HotelsRepositoryTests: XCTestCase {

    func testRefresh_storesThePage_andObserveEmitsIt() async throws {
        try await eachStore { store, backend in
            let client = pagingClient()
            let repo = HotelsRepository.live(client: client.client, store: store)
            var iterator = repo.observe(place(100)).makeAsyncIterator()

            let empty = await iterator.next()
            XCTAssertNil(empty ?? nil, "\(backend): nothing stored yet")

            try await repo.refresh(place(100))
            let stored = await iterator.next() ?? nil

            XCTAssertEqual(stored?.hotels.map(\.hotel.id), [10, 11], "\(backend)")
            XCTAssertEqual(stored?.hotels.first?.distance?.miles, 1, "\(backend): distance came back with the pairing")
            XCTAssertEqual(stored?.total, 4, "\(backend)")
            XCTAssertEqual(stored?.hasMore, true, "\(backend): 2 of 4")
        }
    }

    func testLoadNextPage_appendsToWhatIsStored() async throws {
        try await eachStore { store, backend in
            let client = pagingClient()
            let repo = HotelsRepository.live(client: client.client, store: store)
            var iterator = repo.observe(place(100)).makeAsyncIterator()
            _ = await iterator.next()

            try await repo.refresh(place(100))
            _ = await iterator.next()
            try await repo.loadNextPage(place(100))
            let full = await iterator.next() ?? nil

            XCTAssertEqual(full?.hotels.map(\.hotel.id), [10, 11, 12, 13], "\(backend): page 2 appended in order")
            XCTAssertEqual(full?.hasMore, false, "\(backend): 4 of 4")
            XCTAssertEqual(client.offsets, [0, 2], "\(backend): paged from what is stored, not an assumed page size")
        }
    }

    /// The guard that stops a runaway pager: once everything is stored there is nothing to ask for.
    func testLoadNextPage_doesNotCallTheClient_whenEverythingIsStored() async throws {
        try await eachStore { store, backend in
            let client = pagingClient()
            let repo = HotelsRepository.live(client: client.client, store: store)

            try await repo.refresh(place(100))
            try await repo.loadNextPage(place(100))
            try await repo.loadNextPage(place(100))

            XCTAssertEqual(client.offsets, [0, 2], "\(backend): the third call never reached the client")
        }
    }

    /// Reconciliation, end to end: a refresh that agrees with what is stored must not throw away a
    /// second page the user already scrolled to.
    func testRefreshAfterPaging_keepsTheLoadedTail_whenTheHeadIsUnchanged() async throws {
        try await eachStore { store, backend in
            let client = pagingClient()
            let repo = HotelsRepository.live(client: client.client, store: store)

            try await repo.refresh(place(100))
            try await repo.loadNextPage(place(100))
            try await repo.refresh(place(100))

            let stored = try await store.element(PlaceHotels.self, id: 100)
            XCTAssertEqual(stored?.hotels.map(\.hotel.id), [10, 11, 12, 13], "\(backend): the tail survived the refresh")
        }
    }

    /// And the other half of it: when the ranking moved, the stale tail cannot be trusted, so the
    /// fresh page replaces the listing outright.
    func testRefreshAfterPaging_dropsTheTail_whenTheRankingMoved() async throws {
        try await eachStore { store, backend in
            let client = pagingClient(headAfterReranking: [placeHotel(99, 0.5, at: place(100))])
            let repo = HotelsRepository.live(client: client.client, store: store)

            try await repo.refresh(place(100))
            try await repo.loadNextPage(place(100))
            try await repo.refresh(place(100))

            let stored = try await store.element(PlaceHotels.self, id: 100)
            XCTAssertEqual(stored?.hotels.map(\.hotel.id), [99], "\(backend): the whole listing was replaced")
            XCTAssertEqual(stored?.hasMore, true, "\(backend): 1 of 4, so paging starts again")
        }
    }

    /// Distance belongs to the pairing, not the hotel: the same hotel sits at two distances at once.
    func testSameHotelInTwoPlaces_isStoredOnce_atTwoDistances() async throws {
        try await eachStore { store, backend in
            let client = HotelsClient(hotels: { place, _ in
                place.id == 100
                    ? listing([placeHotel(10, 1, at: place), placeHotel(11, 2, at: place)], at: place, total: 2)
                    : listing([placeHotel(10, 9, at: place), placeHotel(20, 5, at: place)], at: place, total: 2)
            })
            let repo = HotelsRepository.live(client: client, store: store)

            try await repo.refresh(place(100))
            try await repo.refresh(place(200))

            let hotels = try await store.fetch(Hotel.self)
            let here = try await store.element(PlaceHotels.self, id: 100)
            let there = try await store.element(PlaceHotels.self, id: 200)

            XCTAssertEqual(Set(hotels.map(\.id)), [10, 11, 20], "\(backend): hotel 10 is one row, shared")
            XCTAssertEqual(here?.hotels.first?.distance?.miles, 1, "\(backend)")
            XCTAssertEqual(there?.hotels.first?.distance?.miles, 9, "\(backend): same hotel, other place")
        }
    }

    func testClientFailure_propagates_andLeavesTheStoreAsItWas() async throws {
        try await eachStore { store, backend in
            let client = pagingClient()
            let repo = HotelsRepository.live(client: client.client, store: store)
            try await repo.refresh(place(100))

            let failing = HotelsRepository.live(client: .failing, store: store)
            do {
                try await failing.refresh(place(100))
                XCTFail("\(backend): the client's error should surface")
            } catch {
            }

            let stored = try await store.element(PlaceHotels.self, id: 100)
            XCTAssertEqual(stored?.hotels.map(\.hotel.id), [10, 11], "\(backend): the failed refresh wrote nothing")
        }
    }

    func testReconcile_keepsWhenHeadUnchanged_replacesWhenChanged() {
        let here = place(1)
        let hotels = (1...3).map { PlaceHotel(place: here, hotel: hotel($0)) }
        let existing = listing(hotels, at: here, total: 3)

        let kept = reconcile(existing: existing, fresh: listing([hotels[0]], at: here, total: 3), offset: 0)
        XCTAssertEqual(kept.hotels.map(\.hotel.id), [1, 2, 3], "unchanged head keeps the tail")

        let replaced = reconcile(existing: existing, fresh: listing([hotels[1]], at: here, total: 3), offset: 0)
        XCTAssertEqual(replaced.hotels.map(\.hotel.id), [2], "changed head replaces")
    }
}

/// Serves two pages of four hotels and records the offsets it was asked for. Pass
/// `headAfterReranking` to have the second and later refreshes answer with a different first page,
/// which is what the API does when the ranking moves under us.
private func pagingClient(headAfterReranking: [PlaceHotel]? = nil) -> HotelsSpy {
    let refreshes = OSAllocatedUnfairLock(initialState: 0)

    return HotelsSpy { place, offset in
        guard offset == 0 else {
            return listing([placeHotel(12, 3, at: place), placeHotel(13, 4, at: place)], at: place, total: 4)
        }
        let seen = refreshes.withLock { count in
            count += 1
            return count
        }
        if let headAfterReranking, seen > 1 {
            return listing(headAfterReranking, at: place, total: 4)
        }
        return listing([placeHotel(10, 1, at: place), placeHotel(11, 2, at: place)], at: place, total: 4)
    }
}

/// A `HotelsClient` that answers from a closure and remembers which offsets it was asked for.
private final class HotelsSpy: Sendable {

    let client: HotelsClient

    private let recorded = OSAllocatedUnfairLock(initialState: [Int]())

    var offsets: [Int] { recorded.withLock { $0 } }

    init(_ answer: @escaping @Sendable (Place, Int) -> PlaceHotels) {
        let recorded = recorded
        client = HotelsClient { place, offset in
            recorded.withLock { $0.append(offset) }
            return answer(place, offset)
        }
    }
}
