//
//  HotelsRenderTests.swift
//  DetailsFeatureTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import XCTest
import SwiftUI
import DesignSystem
import Models

@testable import DetailsFeature

/// Draws the screen and checks something came out. These exist because of two bugs that shipped a
/// clean build and a blank screen: a palette that resolved to nothing, and a localised string that
/// rendered as its own key. Neither is visible to a unit test that only asserts on state.
@MainActor
final class HotelsRenderTests: XCTestCase {

    func testCardDraws() throws {
        let colours = try XCTUnwrap(RenderCheck.colours(of: card(Fixtures.listing.hotels[0]), width: 390, height: 420))

        XCTAssertGreaterThan(colours.count, 32, "the card drew almost nothing")
        XCTAssertTrue(colours.contains(0x1A1A1A) || colours.contains(0x000000), "no text was drawn")
    }

    /// A hotel with every optional missing still has to draw its name rather than collapse.
    func testCardWithNothingOptionalStillDraws() throws {
        let sparse = PlaceHotel(place: Fixtures.miami, hotel: Fixtures.sparse)
        let colours = try XCTUnwrap(RenderCheck.colours(of: card(sparse), width: 390, height: 420))

        XCTAssertGreaterThan(colours.count, 16)
    }

    func testTheListDrawsEveryCard() throws {
        let one = try XCTUnwrap(RenderCheck.colours(of: cards(Fixtures.singleHotelListing), width: 390, height: 1400))
        let many = try XCTUnwrap(RenderCheck.colours(of: cards(Fixtures.listing), width: 390, height: 1400))

        XCTAssertGreaterThan(many.count, one.count, "four cards drew no more than one")
    }

    func testEveryFailureStateDraws() throws {
        for failure in [HotelsModel.Failure.offline, .timedOut, .server, .unknown] {
            let state = HotelsContent(state: .failed(failure), isLoadingMore: false, onReachEnd: {}, onRetry: {})
            let colours = try XCTUnwrap(RenderCheck.colours(of: state, width: 390, height: 600), "\(failure)")

            XCTAssertGreaterThan(colours.count, 16, "\(failure) drew a blank screen")
        }
    }

    func testEmptyStateDraws() throws {
        let empty = HotelsContent(state: .empty, isLoadingMore: false, onReachEnd: {}, onRetry: {})
        let colours = try XCTUnwrap(RenderCheck.colours(of: empty, width: 390, height: 600))

        XCTAssertGreaterThan(colours.count, 16)
    }

    private func card(_ placeHotel: PlaceHotel) -> some View {
        HotelCard(placeHotel: placeHotel, currency: Currency(symbol: "$", isoCode: "USD"))
            .padding(Spacing.large)
            .background(Palette.background)
            .environment(\.imageLoader, PreviewImageLoader())
    }

    private func cards(_ listing: PlaceHotels) -> some View {
        HotelCards(listing: listing, isLoadingMore: false, onReachEnd: {})
            .background(Palette.background)
            .environment(\.imageLoader, PreviewImageLoader())
    }
}
