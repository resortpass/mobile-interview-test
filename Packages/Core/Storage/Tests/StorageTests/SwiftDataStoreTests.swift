//
//  SwiftDataStoreTests.swift
//  StorageTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

#if canImport(SwiftData)
import XCTest
import SwiftData
import Storage
import Models

@testable import StorageSwiftData

/// The SwiftData backend maps domain structs to typed `@Model` records and back. These
/// assert the mapping round-trips losslessly and that it satisfies the same `Store`
/// contract as `InMemoryStore` — so the two are interchangeable.
final class SwiftDataStoreTests: XCTestCase {

    private func makeStore() throws -> any Store {
        guard #available(iOS 17, macOS 14, *) else {
            throw XCTSkip("SwiftData requires iOS 17 / macOS 14")
        }
        return try SwiftDataStore.inMemory()
    }

    func testHotelRoundTrips() async throws {
        let store = try makeStore()
        let hotel = Hotel(
            id: 10,
            name: "Eden Roc",
            rating: 4.7,
            reviews: 542,
            hotelStar: 4,
            desktopImg: "https://img.example/eden.jpg",
            cityName: "Miami",
            stateCode: "FL",
            countryCode: "US",
            products: [.init(id: 1, name: "Day Pass", price: 50, productTypeName: "Day Pass")]
        )
        try await store.save([hotel])

        let fetched = try await store.fetch(Hotel.self)
        XCTAssertEqual(fetched, [hotel])
    }

    func testHotelUpsert_doesNotDuplicate() async throws {
        let store = try makeStore()
        try await store.save([Hotel(id: 1, name: "old")])
        try await store.save([Hotel(id: 1, name: "new")])

        let fetched = try await store.fetch(Hotel.self)
        XCTAssertEqual(fetched.map(\.name), ["new"])
    }

    func testPlaceHotelsRoundTrips_preservingOrderAndDistances() async throws {
        let store = try makeStore()
        let place = Place(id: 100, name: "Miami", latitude: 25.76, longitude: -80.19)
        let first = Hotel(id: 10, name: "first")
        let second = Hotel(id: 11, name: "second")
        let listing = PlaceHotels(
            place: place,
            hotels: [
                PlaceHotel(place: place, hotel: first, distance: Distance(miles: 2.5, text: "2.5 mi")),
                PlaceHotel(place: place, hotel: second, distance: nil),
            ],
            total: 42,
            currency: Currency(symbol: "$", isoCode: "USD")
        )

        try await store.save([first, second])
        try await store.save([listing])

        let fetched = try await store.element(PlaceHotels.self, id: 100)
        XCTAssertEqual(fetched, listing)
    }

    /// Saving a listing saves everything it carries — the place, the hotels and their day
    /// passes — so the caller does not have to save the pieces in dependency order.
    func testSavingAListing_persistsTheWholeGraph() async throws {
        let store = try makeStore()
        let place = Place(id: 100, name: "Miami", latitude: 25.76, longitude: -80.19)
        let hotel = Hotel(
            id: 10,
            name: "Eden Roc",
            products: [
                .init(id: 2, name: "Cabana", price: 199),
                .init(id: 1, name: "Day Pass", price: 50),
            ]
        )
        let listing = PlaceHotels(
            place: place,
            hotels: [PlaceHotel(place: place, hotel: hotel, distance: Distance(miles: 1.2, text: "1.2 mi"))],
            total: 1,
            currency: Currency(symbol: "$", isoCode: "USD")
        )
        try await store.save([listing])

        let hotels = try await store.fetch(Hotel.self)
        XCTAssertEqual(hotels, [hotel], "the hotel and its day passes came along, in order")
        let stored = try await store.element(PlaceHotels.self, id: 100)
        XCTAssertEqual(stored, listing)
    }

    /// A place reached from a listing and from recent searches is one record, not two.
    func testPlaceIsSharedBetweenItsListingAndRecentSearches() async throws {
        let store = try makeStore()
        let place = Place(id: 100, name: "Miami", latitude: 25.76, longitude: -80.19)
        let hotel = Hotel(id: 10, name: "Eden Roc")
        try await store.save([
            PlaceHotels(place: place, hotels: [PlaceHotel(place: place, hotel: hotel)],
                        total: 1, currency: Currency(symbol: "$")),
        ])
        try await store.save([RecentSearches(id: RecentSearches.recordID, places: [place])])

        let listing = try await store.element(PlaceHotels.self, id: 100)
        XCTAssertEqual(listing?.hotels.map(\.hotel.id), [10], "recording the search left the listing intact")
        let recents = try await store.element(RecentSearches.self, id: RecentSearches.recordID)
        XCTAssertEqual(recents?.places, [place])
    }

    /// Refetching a listing rewrites the rows in place: order and distance follow the new
    /// page, hotels that dropped out lose their row, and nothing is duplicated.
    func testResavingAListing_rewritesRowsWithoutDuplicating() async throws {
        let store = try makeStore()
        let place = Place(id: 100, name: "Miami", latitude: 25.76, longitude: -80.19)
        let kept = Hotel(id: 10, name: "kept")
        let dropped = Hotel(id: 11, name: "dropped")
        let added = Hotel(id: 12, name: "added")
        func listing(_ hotels: [PlaceHotel]) -> PlaceHotels {
            PlaceHotels(place: place, hotels: hotels, total: hotels.count, currency: Currency(symbol: "$"))
        }

        try await store.save([listing([
            PlaceHotel(place: place, hotel: kept, distance: Distance(miles: 1)),
            PlaceHotel(place: place, hotel: dropped, distance: Distance(miles: 2)),
        ])])
        try await store.save([listing([
            PlaceHotel(place: place, hotel: added, distance: Distance(miles: 3)),
            PlaceHotel(place: place, hotel: kept, distance: Distance(miles: 9)),
        ])])

        let fetched = try await store.element(PlaceHotels.self, id: 100)
        XCTAssertEqual(fetched?.hotels.map(\.hotel.id), [12, 10], "the new order wins")
        XCTAssertEqual(fetched?.hotels.last?.distance?.miles, 9, "and the new distance")
        let hotels = try await store.fetch(Hotel.self)
        XCTAssertEqual(Set(hotels.map(\.id)), [10, 11, 12], "the dropped hotel survives without a row")
    }

    /// Deleting a hotel cascades to the rows that placed it in a listing and to its day
    /// passes, leaving nothing orphaned behind.
    func testDeletingAHotel_cascadesToItsRowsAndProducts() async throws {
        guard #available(iOS 17, macOS 14, *) else {
            throw XCTSkip("SwiftData requires iOS 17 / macOS 14")
        }
        let store = try SwiftDataStore.inMemory()
        let place = Place(id: 100, name: "Miami", latitude: 25.76, longitude: -80.19)
        let doomed = Hotel(id: 10, name: "doomed", products: [.init(id: 1, name: "Day Pass", price: 50)])
        let other = Hotel(id: 11, name: "other")
        try await store.save([
            PlaceHotels(
                place: place,
                hotels: [PlaceHotel(place: place, hotel: doomed), PlaceHotel(place: place, hotel: other)],
                total: 2,
                currency: Currency(symbol: "$")
            ),
        ])

        try await store.delete(Hotel.self, id: 10)

        let context = ModelContext(store.modelContainer)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<ProductModel>()), 0, "its day passes went with it")
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<PlaceHotelModel>()), 1, "its row went with it")
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<PlaceModel>()), 1, "the place stayed")
        let listing = try await store.element(PlaceHotels.self, id: 100)
        XCTAssertEqual(listing?.hotels.map(\.hotel.id), [11])
    }

    /// Dropping a listing keeps its hotels, which other listings may still reference.
    func testDeletingAListingKeepsItsHotels() async throws {
        let store = try makeStore()
        let shared = Hotel(id: 10, name: "shared")
        let miami = Place(id: 100, name: "Miami", latitude: 25.76, longitude: -80.19)
        let beach = Place(id: 200, name: "Miami Beach", latitude: 25.79, longitude: -80.13)
        try await store.save([shared])
        try await store.save([
            PlaceHotels(place: miami, hotels: [PlaceHotel(place: miami, hotel: shared)],
                        total: 1, currency: Currency(symbol: "$")),
            PlaceHotels(place: beach, hotels: [PlaceHotel(place: beach, hotel: shared)],
                        total: 1, currency: Currency(symbol: "$")),
        ])

        try await store.delete(PlaceHotels.self, id: 100)

        let hotels = try await store.fetch(Hotel.self)
        let other = try await store.element(PlaceHotels.self, id: 200)
        XCTAssertEqual(hotels.map(\.id), [10], "the hotel survives")
        XCTAssertEqual(other?.hotels.map(\.hotel.id), [10], "the other listing still points at it")
    }

    /// Re-saving a hotel rewrites its day passes in place — reused rows are repriced and
    /// repositioned, and one the fresh copy dropped goes with it.
    func testResavingAHotel_rewritesItsProductsInPlace() async throws {
        let store = try makeStore()
        try await store.save([
            Hotel(id: 10, name: "Eden Roc", products: [
                .init(id: 1, name: "Day Pass", price: 50),
                .init(id: 2, name: "Cabana", price: 199),
            ]),
        ])
        try await store.save([
            Hotel(id: 10, name: "Eden Roc", products: [
                .init(id: 2, name: "Cabana", price: 249, productTypeName: "Cabana"),
                .init(id: 3, name: "Suite", price: 400),
            ]),
        ])

        let products = try await store.fetch(Hotel.self).first?.products
        XCTAssertEqual(products?.map(\.id), [2, 3], "the new order wins and the dropped pass is gone")
        XCTAssertEqual(products?.first?.price, 249, "the surviving pass was repriced in place")
        XCTAssertEqual(products?.first?.productTypeName, "Cabana")
    }

    /// Recent searches are a list, not a set of rows: saving replaces what was there.
    func testResavingRecentSearches_replacesTheList() async throws {
        let store = try makeStore()
        let miami = Place(id: 1, name: "Miami", latitude: 25.76, longitude: -80.19)
        let beach = Place(id: 2, name: "Miami Beach", latitude: 25.79, longitude: -80.13)
        try await store.save([RecentSearches(id: RecentSearches.recordID, places: [miami])])
        try await store.save([RecentSearches(id: RecentSearches.recordID, places: [beach, miami])])

        let recents = try await store.element(RecentSearches.self, id: RecentSearches.recordID)
        XCTAssertEqual(recents?.places.map(\.id), [2, 1])
    }

    func testRecentSearches_areAbsentUntilSomethingIsSearched() async throws {
        let store = try makeStore()
        let recents = try await store.fetch(RecentSearches.self)
        XCTAssertEqual(recents, [])
    }

    func testDeletingEveryHotel_leavesTheirListingRowsBehindNoLonger() async throws {
        let store = try makeStore()
        let place = Place(id: 100, name: "Miami", latitude: 25.76, longitude: -80.19)
        try await store.save([
            PlaceHotels(
                place: place,
                hotels: [
                    PlaceHotel(place: place, hotel: Hotel(id: 10, name: "a")),
                    PlaceHotel(place: place, hotel: Hotel(id: 11, name: "b")),
                ],
                total: 2,
                currency: Currency(symbol: "$")
            ),
        ])

        try await store.delete(Hotel.self)

        let listing = try await store.element(PlaceHotels.self, id: 100)
        let hotels = try await store.fetch(Hotel.self)
        XCTAssertEqual(hotels, [])
        XCTAssertEqual(listing?.hotels, [], "the place survives its hotels, with an empty listing")
    }

    func testRemoveAll_emptiesEveryTable() async throws {
        guard #available(iOS 17, macOS 14, *) else {
            throw XCTSkip("SwiftData requires iOS 17 / macOS 14")
        }
        let store = try SwiftDataStore.inMemory()
        let place = Place(id: 100, name: "Miami", latitude: 25.76, longitude: -80.19)
        let hotel = Hotel(id: 10, name: "Eden Roc", products: [.init(id: 1, name: "Day Pass", price: 50)])
        try await store.save([
            PlaceHotels(place: place, hotels: [PlaceHotel(place: place, hotel: hotel)],
                        total: 1, currency: Currency(symbol: "$")),
        ])
        try await store.save([RecentSearches(id: RecentSearches.recordID, places: [place])])

        try await store.removeAll()

        let context = ModelContext(store.modelContainer)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<PlaceModel>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<HotelModel>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<ProductModel>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<PlaceHotelModel>()), 0)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<RecentSearchModel>()), 0)
    }

    /// Deleting something that was never stored is a no-op, not an error.
    func testDeletingWhatIsNotStored_changesNothing() async throws {
        let store = try makeStore()
        try await store.save([Hotel(id: 10, name: "kept")])

        try await store.delete(Hotel.self, id: 999)
        try await store.delete(PlaceHotels.self, id: 999)
        try await store.delete(RecentSearches.self, id: RecentSearches.recordID)

        let hotels = try await store.fetch(Hotel.self)
        XCTAssertEqual(hotels.map(\.id), [10])
    }

    /// The store maps a fixed set of domain types; anything else is a programming error and
    /// says so rather than failing silently.
    func testUnknownType_throws() async throws {
        struct Unmapped: Codable, Sendable, Identifiable, Equatable {

            let id: Int
        }
        let store = try makeStore()

        await assertThrows { try await store.save([Unmapped(id: 1)]) }
        await assertThrows { _ = try await store.fetch(Unmapped.self) }
        await assertThrows { try await store.delete(Unmapped.self) }
        await assertThrows { try await store.delete(Unmapped.self, id: 1) }
    }

    private func assertThrows(
        _ work: () async throws -> Void,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async {
        do {
            try await work()
            XCTFail("expected an unsupportedType error", file: file, line: line)
        } catch {
        }
    }

    func testRecentSearchesRoundTrips() async throws {
        let store = try makeStore()
        let recents = RecentSearches(
            id: RecentSearches.recordID,
            places: [Place(id: 1, name: "Miami, FL", latitude: 25.76, longitude: -80.19)]
        )
        try await store.save([recents])

        let fetched = try await store.element(RecentSearches.self, id: RecentSearches.recordID)
        XCTAssertEqual(fetched, recents)
    }

    func testObserve_reemitsOnSave() async throws {
        let store = try makeStore()
        var iterator = store.observe(Hotel.self).makeAsyncIterator()

        let initial = await iterator.next()
        XCTAssertEqual(initial, [])

        try await store.save([Hotel(id: 5, name: "New")])
        let afterSave = await iterator.next()
        XCTAssertEqual(afterSave?.map(\.id), [5])
    }

    func testDelete() async throws {
        let store = try makeStore()
        try await store.save([Hotel(id: 1, name: "a"), Hotel(id: 2, name: "b")])
        try await store.delete(Hotel.self, id: 1)

        let remaining = try await store.fetch(Hotel.self)
        XCTAssertEqual(remaining.map(\.id), [2])
    }
}

#endif

