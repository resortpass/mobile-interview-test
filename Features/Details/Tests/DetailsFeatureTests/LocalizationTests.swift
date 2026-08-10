//
//  LocalizationTests.swift
//  DetailsFeatureTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import XCTest

@testable import DetailsFeature

/// A missing key renders as the key itself — "hotels.card.from %@" in front of the user, with no
/// build error and no crash. That shipped once already, so it is a test now.
final class LocalizationTests: XCTestCase {

    func testEveryKeyTheScreenUsesIsTranslated() {
        let keys = [
            "hotels.title",
            "favorite.add",
            "favorite.remove",
            "hotels.card.from %@",
            "hotels.card.reviews %@",
            "hotels.loading",
            "hotels.loadingMore",
            "hotels.empty.title",
            "hotels.empty.description",
            "hotels.failed.title",
            "hotels.failed.offline",
            "hotels.failed.timedOut",
            "hotels.failed.server",
            "hotels.failed.unknown",
        ]

        for key in keys {
            let translated = Bundle.module.localizedString(forKey: key, value: nil, table: nil)
            XCTAssertNotEqual(translated, key, "\(key) is missing from Localizable.strings")
        }
    }
}
