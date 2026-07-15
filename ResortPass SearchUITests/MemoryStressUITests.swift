import XCTest

/// Diagnostic loop for reproducing the on-device "Terminated due to
/// memory issue" report; delete once the leak is found and fixed.
final class MemoryStressUITests: XCTestCase {

    override func setUpWithError() throws {
        // ~7-minute run. Opt in with TEST_RUNNER_MEMORY_STRESS=1 via
        // xcodebuild (the TEST_RUNNER_ prefix is required there; Xcode
        // scheme env vars need no prefix).
        try XCTSkipUnless(
            ProcessInfo.processInfo.environment["MEMORY_STRESS"] == "1",
            "Diagnostic stress test; set MEMORY_STRESS=1 to run."
        )
        continueAfterFailure = true
    }

    @MainActor
    func testRepeatedSearchAndBrowseLoop() throws {
        let app = XCUIApplication()
        app.launch()

        let terms = ["Miami", "New York", "Austin", "San Diego",
                     "Cancun", "Phoenix", "Orlando", "Las Vegas"]

        let searchField = app.textFields["searchField"]
        XCTAssertTrue(searchField.waitForExistence(timeout: 5))

        for iteration in 0..<24 {
            let term = terms[iteration % terms.count]
            print("STRESS iteration \(iteration) term \(term)")

            if !searchField.hasKeyboardFocus {
                searchField.tap()
            }
            searchField.typeText(term)

            let firstResult = app.buttons
                .containing(NSPredicate(format: "identifier == %@ OR label != %@", "", ""))
                .matching(NSPredicate(format: "label CONTAINS[c] %@", term.split(separator: " ").first.map(String.init) ?? term))
                .firstMatch
            guard firstResult.waitForExistence(timeout: 15) else {
                print("STRESS no result for \(term); clearing and continuing")
                clear(app, searchField: searchField)
                continue
            }
            firstResult.tap()

            let firstCard = app.descendants(matching: .any)
                .matching(identifier: "hotelCard").firstMatch
            if firstCard.waitForExistence(timeout: 15) {
                app.swipeUp(velocity: .fast)
                app.swipeUp(velocity: .fast)
                app.swipeDown(velocity: .fast)
            }

            app.navigationBars.buttons.firstMatch.tap()
            XCTAssertTrue(searchField.waitForExistence(timeout: 5))
            // Wait out the auto-refocus delay so typing lands in the field.
            _ = searchField.wait(for: \.hasKeyboardFocus, toEqual: true, timeout: 5)
            clear(app, searchField: searchField)
        }
    }

    @MainActor
    private func clear(_ app: XCUIApplication, searchField: XCUIElement) {
        let clearButton = app.buttons["Clear search text"]
        if clearButton.exists {
            clearButton.tap()
        } else if let value = searchField.value as? String, !value.isEmpty {
            searchField.tap()
            searchField.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: value.count))
        }
    }
}

private extension XCUIElement {
    var hasKeyboardFocus: Bool {
        (value(forKey: "hasKeyboardFocus") as? Bool) ?? false
    }
}
