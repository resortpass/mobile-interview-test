//
//  HotelsModelTests.swift
//  DetailsFeatureTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import XCTest
import Models
import HotelsRepository

@testable import DetailsFeature

@MainActor
final class HotelsModelTests: XCTestCase {

    func testOnAppear_loadsListing() async throws {
        let place = Place(id: 1, name: "Miami", latitude: 25, longitude: -80)
        let hotel = Hotel(id: 1, name: "Eden Roc", rating: 4.7)
        let listing = PlaceHotels(
            place: place,
            hotels: [PlaceHotel(place: place, hotel: hotel, distance: Distance(miles: 2.1))],
            total: 1,
            currency: Currency(symbol: "$")
        )
        let model = HotelsModel(place: place, repo: .stub(listing))

        model.onAppear()
        try await Task.sleep(nanoseconds: 300_000_000)

        XCTAssertEqual(model.state, .loaded(listing))
    }

    func testEmptyListing_showsEmptyState() async throws {
        let place = Place(id: 1, name: "Nowhere", latitude: 0, longitude: 0)
        let empty = PlaceHotels(place: place, hotels: [], total: 0, currency: Currency(symbol: "$"))
        let model = HotelsModel(place: place, repo: .stub(empty))

        model.onAppear()
        try await Task.sleep(nanoseconds: 300_000_000)

        XCTAssertEqual(model.state, .empty)
    }
}
