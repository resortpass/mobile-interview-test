//
//  SearchRenderTests.swift
//  SearchFeatureTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import XCTest
import SwiftUI
import DesignSystem
import Models

@testable import SearchFeature

/// Draws each state and checks something came out — the check a state assertion cannot make.
@MainActor
final class SearchRenderTests: XCTestCase {

    /// The states that fill the screen without scrolling, rendered whole.
    func testTheStandingStatesDraw() throws {
        let states: [(String, SearchModel.State)] = [
            ("idle", .recents([])),
            ("no matches", .empty),
            ("offline", .failed(.offline)),
            ("timed out", .failed(.timedOut)),
            ("server", .failed(.server)),
            ("unknown", .failed(.unknown)),
        ]

        for (name, state) in states {
            let content = SearchContent(state: state, matching: "miami", onSelect: { _ in }, onRetry: {})
            let colours = try XCTUnwrap(RenderCheck.colours(of: content, width: 390, height: 700), name)

            XCTAssertGreaterThan(colours.count, 16, "\(name) drew a blank screen")
        }
    }

    /// The scrolling states are rendered through their inner stack: `ImageRenderer` draws a
    /// `ScrollView` as an empty box, so asserting on the whole screen would assert on nothing.
    func testTheScrollingStatesDraw() throws {
        let recents = Suggestions(places: Array(Fixtures.places.prefix(3)), matching: "",
                                  header: "search.recents.header", onSelect: { _ in })
        let results = Suggestions(places: Fixtures.places, matching: "miami", header: nil, onSelect: { _ in })

        let drawnRecents = try XCTUnwrap(RenderCheck.colours(of: recents, width: 390, height: 300))
        let drawnResults = try XCTUnwrap(RenderCheck.colours(of: results, width: 390, height: 400))

        XCTAssertGreaterThan(drawnRecents.count, 16, "the recents list drew nothing")
        XCTAssertGreaterThan(drawnResults.count, 16, "the results list drew nothing")
    }

    /// The emphasis is the point of the row, so it has to survive: bolding a match must change
    /// what gets drawn.
    func testTheMatchedTermIsDrawnDifferentlyFromTheRest() throws {
        let rows = { (matching: String) in
            Suggestions(places: [Fixtures.miami], matching: matching, header: nil, onSelect: { _ in })
                .background(Palette.surface)
        }
        let plain = try XCTUnwrap(RenderCheck.colours(of: rows(""), width: 390, height: 80))
        let emphasised = try XCTUnwrap(RenderCheck.colours(of: rows("Miami"), width: 390, height: 80))

        XCTAssertNotEqual(plain, emphasised, "the match was not emphasised")
    }

    func testARowSurvivesTheLargestAccessibilityTextSize() throws {
        let row = PlaceRow(place: Fixtures.saintGeorges, matching: "St")
            .background(Palette.surface)
            .environment(\.sizeCategory, .accessibilityExtraExtraExtraLarge)
        let colours = try XCTUnwrap(RenderCheck.colours(of: row, width: 390, height: 200))

        XCTAssertGreaterThan(colours.count, 8, "the row collapsed at the largest text size")
    }
}
