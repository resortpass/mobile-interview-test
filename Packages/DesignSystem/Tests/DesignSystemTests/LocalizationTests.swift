//
//  LocalizationTests.swift
//  DesignSystemTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import XCTest

@testable import DesignSystem

final class LocalizationTests: XCTestCase {

    func testEveryKeyTheComponentsUseIsTranslated() {
        let keys = ["rating.accessibility %@", "empty.retry"]

        for key in keys {
            let translated = Bundle.module.localizedString(forKey: key, value: nil, table: nil)
            XCTAssertNotEqual(translated, key, "\(key) is missing from Localizable.strings")
        }
    }
}
