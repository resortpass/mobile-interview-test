//
//  LocalizationTests.swift
//  SearchFeatureTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import XCTest

@testable import SearchFeature

/// A missing key renders as the key itself, with no build error and no crash.
final class LocalizationTests: XCTestCase {

    func testEveryKeyTheScreenUsesIsTranslated() {
        let keys = [
            "search.title",
            "search.prompt",
            "search.recents.header",
            "search.row.hint",
            "search.loading",
            "search.idle.title",
            "search.idle.description",
            "search.empty.title",
            "search.empty.description",
            "search.failed.title",
            "search.failed.offline",
            "search.failed.timedOut",
            "search.failed.server",
            "search.failed.unknown",
        ]

        for key in keys {
            let translated = Bundle.module.localizedString(forKey: key, value: nil, table: nil)
            XCTAssertNotEqual(translated, key, "\(key) is missing from Localizable.strings")
        }
    }
}
