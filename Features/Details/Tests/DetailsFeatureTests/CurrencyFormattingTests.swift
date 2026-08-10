//
//  CurrencyFormattingTests.swift
//  DetailsFeatureTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import XCTest
import Models

@testable import DetailsFeature

/// Gluing a symbol onto a number reads correctly in exactly one locale. These pin the cases where
/// it does not: the symbol trails the amount, the grouping separator changes, or both.
final class CurrencyFormattingTests: XCTestCase {

    private let dollars = Currency(symbol: "$", isoCode: "USD")

    func testAmericanDollarsInTheUnitedStates() {
        XCTAssertEqual(dollars.format(75, locale: Locale(identifier: "en_US")), "$75")
    }

    func testTheSymbolFollowsTheAmountWhereTheLocaleSaysSo() {
        let french = dollars.format(75, locale: Locale(identifier: "fr_FR"))

        XCTAssertTrue(french.hasSuffix("$US") || french.hasSuffix("$"), french)
        XCTAssertTrue(french.hasPrefix("75"), french)
    }

    /// Note the `\u{00A0}`: the formatter separates amount and symbol with a non-breaking space,
    /// so the price never wraps across two lines. A hand-built string uses a plain space and does.
    func testGroupingFollowsTheLocale() {
        let euros = Currency(symbol: "€", isoCode: "EUR")

        XCTAssertEqual(euros.format(1250, locale: Locale(identifier: "de_DE")), "1.250\u{00A0}€")
        XCTAssertEqual(euros.format(1250, locale: Locale(identifier: "en_US")), "€1,250")
    }

    /// The API sends a symbol and sometimes no code; that is the one case with nothing better.
    func testWithoutAnISOCodeItFallsBackToTheSymbolTheAPISent() {
        let unknown = Currency(symbol: "¤", isoCode: nil)

        XCTAssertEqual(unknown.format(75, locale: Locale(identifier: "en_US")), "¤75")
    }

    func testPricesAreShownWholeRatherThanToTheCent() {
        XCTAssertEqual(dollars.format(74.99, locale: Locale(identifier: "en_US")), "$75")
    }
}
