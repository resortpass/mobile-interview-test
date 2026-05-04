import Testing
@testable import ResortPassTest

@MainActor
struct AutocompleteSearchTests {
    @Test
    func emptyQueryResetsSearchState() {
        let reducer = AutocompleteSearch(serviceManager: .shared)
        var state = AutocompleteSearch.State(
            query: "New",
            places: [samplePlace],
            status: .loaded,
            selectedPlace: nil
        )

        _ = reducer.reduce(into: &state, action: .queryChanged("   "))

        #expect(state.query == "   ")
        #expect(state.places.isEmpty)
        #expect(state.status == .idle)
    }

    @Test
    func duplicateQueryDoesNotChangeState() {
        let reducer = AutocompleteSearch(serviceManager: .shared)
        let initialState = AutocompleteSearch.State(
            query: "New",
            places: [samplePlace],
            status: .loaded,
            selectedPlace: nil
        )
        var state = initialState

        _ = reducer.reduce(into: &state, action: .queryChanged("New"))

        #expect(state == initialState)
    }

    @Test
    func successResponsePopulatesResults() {
        let reducer = AutocompleteSearch(serviceManager: .shared)
        var state = AutocompleteSearch.State(query: "New", places: [], status: .loading, selectedPlace: nil)

        _ = reducer.reduce(
            into: &state,
            action: .searchSucceeded(query: "New", places: [samplePlace])
        )

        #expect(state.places == [samplePlace])
        #expect(state.status == .loaded)
    }

    @Test
    func failureResponseShowsError() {
        let reducer = AutocompleteSearch(serviceManager: .shared)
        var state = AutocompleteSearch.State(query: "New", places: [samplePlace], status: .loading, selectedPlace: nil)

        _ = reducer.reduce(
            into: &state,
            action: .searchFailed(query: "New", message: "Offline")
        )

        #expect(state.places.isEmpty)
        #expect(state.status == .failed("Offline"))
    }
}
