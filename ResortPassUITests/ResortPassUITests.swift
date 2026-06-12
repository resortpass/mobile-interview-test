import XCTest

/// End-to-end smoke test of the search → hotel listings flow.
///
/// Note: this drives the real staging API (the brief doesn't require UI tests,
/// so no launch-argument stubbing layer was added). It's a smoke check, not
/// part of the fast unit suite.
final class ResortPassUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testSearchingAndOpeningAPlaceShowsHotels() throws {
        let app = XCUIApplication()
        app.launch()

        let searchField = app.textFields["Search destinations"]
        XCTAssertTrue(searchField.waitForExistence(timeout: 5))
        searchField.tap()
        searchField.typeText("New York")

        // Debounce (500 ms) + network round trip.
        let firstResult = app.cells.firstMatch
        XCTAssertTrue(firstResult.waitForExistence(timeout: 15), "Expected autocomplete results")
        firstResult.tap()

        // Screen 2 should eventually render at least one hotel card or the empty state.
        let hotelsHeader = app.staticTexts.matching(
            NSPredicate(format: "label CONTAINS[c] 'hotel'")
        ).firstMatch
        XCTAssertTrue(hotelsHeader.waitForExistence(timeout: 20), "Expected hotel listings")
    }
}
