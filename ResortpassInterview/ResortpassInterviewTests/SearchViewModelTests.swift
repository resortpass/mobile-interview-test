import XCTest
@testable import ResortpassInterview

final class SearchViewModelTests: XCTestCase {
    var mockSearchService = MockSearchService()
    var mockLogger = MockLogger()
    
    var searchViewModel: SearchViewModel!

    override func setUpWithError() throws {
        let mockInjector = ServiceMockInjector(searchService: mockSearchService, loggerService: mockLogger)
        searchViewModel = SearchViewModel(serviceInjector: mockInjector)
    }

    override func tearDownWithError() throws {
        searchViewModel = nil
    }
    /**
     testing that the search function short circuits when an empty search is input
     */
    func testSearchEmptySearchShortCircuit() throws {
        var closureCalled = false
        mockSearchService.getSearchResultsClosure = { closureCalled = true }
        searchViewModel.search("")
        XCTAssertFalse(closureCalled)
    }
    /**
     testing that the search function short circuits when the search input matches the previous search input
     */
    func testSearchMatchSearchShortCircuit() throws {
        var closureCalled = false
        mockSearchService.getSearchResultsClosure = { closureCalled = true }
        searchViewModel.lastSearchText = "foo"
        searchViewModel.search("foo")
        XCTAssertFalse(closureCalled)
    }
    /**
     testing that the search function runs the repository function if a new search is input
     */
    func testSearchUnmatched() throws {
        var closureCalled = false
        mockSearchService.getSearchResultsClosure = { closureCalled = true }
        searchViewModel.lastSearchText = ""
        searchViewModel.showInitialView = true
        searchViewModel.search("foo")
        XCTAssertEqual("foo", searchViewModel.lastSearchText)
        XCTAssertFalse(searchViewModel.showInitialView)
        XCTAssertTrue(closureCalled)
    }

}
