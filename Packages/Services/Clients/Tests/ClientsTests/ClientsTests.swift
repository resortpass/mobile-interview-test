//
//  ClientsTests.swift
//  ClientsTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import XCTest
import Foundation
import os
import Networking
import NetworkingTestSupport
import Models
import SearchClient
import SearchClientLive
import HotelsClient
import HotelsClientLive

private func url(_ path: String) -> URL {
    URL(string: "https://staging-app.resortpass.com\(path)") ?? URL(filePath: "/")
}

final class SearchClientTests: XCTestCase {

    private let autocompletePath = "/api/search/places/autocomplete"

    func testLive_dropsMalformedPlaces_keepsGood() async throws {
        let transport = try StubTransport.stubs([
            URLResponseBuilder(request: URLRequestBuilder().withURL(url("\(autocompletePath)?terms=new&limit=10&offset=0")))
                .withBody(Fixtures.placesWithMalformed),
        ])
        let places = try await SearchClient.live(transport).autocomplete("new")

        XCTAssertEqual(places.map(\.name), ["New York, NY", "St. George's, Grenada"])
        XCTAssertEqual(places.map(\.id), [1, 919])
        XCTAssertEqual(places[1].url, "")
    }

    func testLive_buildsTheAutocompleteRequest() async throws {
        final class Captured: Sendable {

            private let state = OSAllocatedUnfairLock(initialState: URLRequest?.none)

            func set(_ request: URLRequest) {
                state.withLock { $0 = request }
            }

            var request: URLRequest? {
                state.withLock { $0 }
            }
        }

        let captured = Captured()
        let transport = StubTransport.responding { request in
            captured.set(request)
            return try URLResponseBuilder(request: URLRequestBuilder(request)).withJSONBody("[]").cachedResponse()
        }

        _ = try await SearchClient.live(transport).autocomplete("miami")

        XCTAssertEqual(captured.request?.url?.path, autocompletePath)
        XCTAssertEqual(captured.request?.httpMethod, "GET")
        let query = URLComponents(string: captured.request?.url?.absoluteString ?? "")?.queryItems ?? []
        XCTAssertTrue(query.contains { $0.name == "terms" && $0.value == "miami" })
    }

    func testStub_returnsCannedPlaces() async throws {
        let places = [Place(id: 1, name: "NYC", latitude: 40.7, longitude: -74.0)]
        let result = try await SearchClient.stub(places).autocomplete("x")
        XCTAssertEqual(result, places)
    }
}

/// Mirrors the body `HotelsClient.live` sends, so a route can pin it exactly.
private struct HotelsPayload: Encodable {

    struct Location: Encodable {

        let latitude: Double
        let longitude: Double
    }

    let location: Location
    let limit: Int
    let offset: Int

    init(latitude: Double, longitude: Double, limit: Int = 30, offset: Int) {
        location = Location(latitude: latitude, longitude: longitude)
        self.limit = limit
        self.offset = offset
    }
}

final class HotelsClientTests: XCTestCase {

    private let hotelsPath = "/api/search/algolia_hotels_v7"
    private let place = Place(id: 100, name: "New York, NY", latitude: 40.71, longitude: -74.0)

    private func hotelsRequest(offset: Int) throws -> URLRequestBuilder {
        try URLRequestBuilder()
            .withURL(url(hotelsPath))
            .withHTTPMethod(.post)
            .withJSONBody(HotelsPayload(latitude: 40.71, longitude: -74.0, offset: offset))
    }

    func testLive_dropsMalformedHotel_keepsGood() async throws {
        let transport = try StubTransport.stubs([
            URLResponseBuilder(request: try hotelsRequest(offset: 0)).withBody(Fixtures.hotelsPageWithMalformed),
        ])
        let listing = try await HotelsClient.live(transport).hotels(place, 0)

        XCTAssertEqual(listing.hotels.map(\.hotel.name), ["good-first", "good-last"])
        XCTAssertEqual(listing.hotels.first?.distance?.miles, 2.5)
        XCTAssertEqual(listing.currency.symbol, "$")
    }

    /// Every entry carries the place the search was made from — that is what makes distance meaningful.
    func testLive_stampsTheSearchedPlaceOnEveryEntry() async throws {
        let transport = try StubTransport.stubs([
            URLResponseBuilder(request: try hotelsRequest(offset: 0)).withBody(Fixtures.hotelsPageWithMalformed),
        ])
        let listing = try await HotelsClient.live(transport).hotels(place, 0)

        XCTAssertEqual(listing.place, place)
        XCTAssertEqual(listing.hotels.map(\.place), [place, place])
        XCTAssertEqual(listing.hotels.map(\.id.placeID), [100, 100])
    }

    func testLive_paginatesByOffset() async throws {
        let transport = try StubTransport.stubs([
            URLResponseBuilder(request: try hotelsRequest(offset: 30)).withBody(Fixtures.hotelsPageWithMalformed),
        ])
        let listing = try await HotelsClient.live(transport).hotels(place, 30)
        XCTAssertEqual(listing.total, 2)
    }

    func testStub_returnsCannedListing() async throws {
        let canned = PlaceHotels(
            place: place,
            hotels: [PlaceHotel(place: place, hotel: Hotel(id: 1, name: "A", rating: 4.1))],
            total: 1,
            currency: Currency(symbol: "$")
        )
        let listing = try await HotelsClient.stub(canned).hotels(place, 0)
        XCTAssertEqual(listing.hotels.map(\.hotel.name), ["A"])
    }
}
