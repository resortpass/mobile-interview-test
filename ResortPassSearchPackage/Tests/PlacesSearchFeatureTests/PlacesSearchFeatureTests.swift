import ComposableArchitecture
import Models

// @testable exposes internal repeat-search bookkeeping.
@testable import PlacesSearchFeature
import Services
import Testing

private let places = [
    Place(id: 1, name: "Miami Beach", type: .city, latitude: 25.790654, longitude: -80.130045),
    Place(id: 2, name: "San Diego", type: .city, latitude: 32.715736, longitude: -117.161087),
]

/// Pins the guest-facing error copy without exposing it as production API.
private let errorMessage = "We couldn't complete your search. Please check your connection and try again."

private struct SearchFailure: Error {}

@MainActor
struct PlacesSearchFeatureTests {
    @Test(
        arguments: [
            (Place.PlaceType.alias, "mappin.and.ellipse"),
            (.city, "building.2"),
            (.country, "globe.americas"),
            (.hotel, "building"),
            (.state, "map"),
            (.unknown, "mappin.and.ellipse"),
        ],
    )
    func placeTypeUsesExpectedIcon(type: Place.PlaceType, expectedIcon: String) {
        #expect(type.systemImageName == expectedIcon)
    }

    @Test
    func debouncedSearchLoadsPlaces() async {
        let store = TestStore(initialState: PlacesSearchFeature.State(searchQuery: "beach")) {
            PlacesSearchFeature()
        } withDependencies: {
            $0.placesService.autocomplete = { terms in
                #expect(terms == "beach")
                return places
            }
        }

        await store.send(.searchQueryDebounced) {
            $0.loadingState = .loading
            $0.lastSearchedQuery = "beach"
        }
        await store.receive(\.searchResponse.success) { $0.loadingState = .loaded(places) }
    }

    @Test
    func noMatchesIsItsOwnStateNotAnEmptyList() async {
        let store = TestStore(initialState: PlacesSearchFeature.State(searchQuery: "zzzzz")) {
            PlacesSearchFeature()
        } withDependencies: {
            $0.placesService.autocomplete = { _ in [] }
        }

        await store.send(.searchQueryDebounced) {
            $0.loadingState = .loading
            $0.lastSearchedQuery = "zzzzz"
        }
        await store.receive(\.searchResponse.success) { $0.loadingState = .empty }
    }

    @Test
    func failureSurfacesTheErrorState() async {
        let store = TestStore(initialState: PlacesSearchFeature.State(searchQuery: "beach")) {
            PlacesSearchFeature()
        } withDependencies: {
            $0.placesService.autocomplete = { _ in throw SearchFailure() }
        }

        await store.send(.searchQueryDebounced) {
            $0.loadingState = .loading
            $0.lastSearchedQuery = "beach"
        }
        await store.receive(\.searchResponse.failure) { $0.loadingState = .error(errorMessage) }
    }

    @Test
    func retryReRunsTheFailedRequest() async {
        let attempts = LockIsolated(0)
        let store = TestStore(initialState: PlacesSearchFeature.State(searchQuery: "beach")) {
            PlacesSearchFeature()
        } withDependencies: {
            $0.placesService.autocomplete = { terms in
                #expect(terms == "beach")
                let attempt = attempts.withValue { count -> Int in
                    count += 1
                    return count
                }
                if attempt == 1 { throw SearchFailure() }
                return places
            }
        }

        await store.send(.searchQueryDebounced) {
            $0.loadingState = .loading
            $0.lastSearchedQuery = "beach"
        }
        await store.receive(\.searchResponse.failure) { $0.loadingState = .error(errorMessage) }
        await store.send(.retryTapped) { $0.loadingState = .loading }
        await store.receive(\.searchResponse.success) { $0.loadingState = .loaded(places) }
        #expect(attempts.value == 2)
    }

    @Test
    func blankingTheQueryResetsToIdleAndCancelsTheSearch() async {
        let store = TestStore(initialState: PlacesSearchFeature.State(searchQuery: "beach")) {
            PlacesSearchFeature()
        } withDependencies: {
            // TestStore requires the never-ending request to be cancelled before the test can finish.
            $0.placesService.autocomplete = { _ in try await Task.never() }
        }

        await store.send(.searchQueryDebounced) {
            $0.loadingState = .loading
            $0.lastSearchedQuery = "beach"
        }
        await store.send(\.binding.searchQuery, "") {
            $0.searchQuery = ""
            $0.loadingState = .idle
            $0.lastSearchedQuery = nil
        }
    }

    @Test
    func surroundingWhitespaceIsTrimmedBeforeSearching() async {
        let store = TestStore(initialState: PlacesSearchFeature.State(searchQuery: "  miami  ")) {
            PlacesSearchFeature()
        } withDependencies: {
            $0.placesService.autocomplete = { terms in
                #expect(terms == "miami")
                return places
            }
        }

        await store.send(.searchQueryDebounced) {
            $0.loadingState = .loading
            $0.lastSearchedQuery = "miami"
        }
        await store.receive(\.searchResponse.success) { $0.loadingState = .loaded(places) }

        await store.send(\.binding.searchQuery, "miami ") { $0.searchQuery = "miami " }
        await store.send(.searchQueryDebounced)
    }

    @Test
    func searchingABlankQueryDoesNothing() async {
        let store = TestStore(initialState: PlacesSearchFeature.State(searchQuery: "   ")) {
            PlacesSearchFeature()
        }

        await store.send(.searchQueryDebounced)
    }

    @Test
    func reappearingWithResultsOnScreenDoesNotSearchAgain() async {
        let attempts = LockIsolated(0)
        let store = TestStore(initialState: PlacesSearchFeature.State(searchQuery: "beach")) {
            PlacesSearchFeature()
        } withDependencies: {
            $0.placesService.autocomplete = { _ in
                attempts.withValue { $0 += 1 }
                return places
            }
        }

        await store.send(.searchQueryDebounced) {
            $0.loadingState = .loading
            $0.lastSearchedQuery = "beach"
        }
        await store.receive(\.searchResponse.success) { $0.loadingState = .loaded(places) }

        // Returning from listings can re-send the debounced action for the displayed query.
        await store.send(.searchQueryDebounced)
        #expect(attempts.value == 1)
    }

    @Test
    func editingTheQueryAfterResultsLoadSearchesAgain() async {
        let store = TestStore(initialState: PlacesSearchFeature.State(searchQuery: "beach")) {
            PlacesSearchFeature()
        } withDependencies: {
            $0.placesService.autocomplete = { _ in places }
        }

        await store.send(.searchQueryDebounced) {
            $0.loadingState = .loading
            $0.lastSearchedQuery = "beach"
        }
        await store.receive(\.searchResponse.success) { $0.loadingState = .loaded(places) }

        await store.send(\.binding.searchQuery, "san diego") { $0.searchQuery = "san diego" }
        await store.send(.searchQueryDebounced) {
            $0.loadingState = .loading
            $0.lastSearchedQuery = "san diego"
        }
        await store.receive(\.searchResponse.success) { $0.loadingState = .loaded(places) }
    }

    @Test
    func clearingThenRetypingTheSameQuerySearchesAgain() async {
        let store = TestStore(initialState: PlacesSearchFeature.State(searchQuery: "beach")) {
            PlacesSearchFeature()
        } withDependencies: {
            $0.placesService.autocomplete = { _ in places }
        }

        await store.send(.searchQueryDebounced) {
            $0.loadingState = .loading
            $0.lastSearchedQuery = "beach"
        }
        await store.receive(\.searchResponse.success) { $0.loadingState = .loaded(places) }

        // Clearing must forget the previous query so retyping it can search again.
        await store.send(\.binding.searchQuery, "") {
            $0.searchQuery = ""
            $0.loadingState = .idle
            $0.lastSearchedQuery = nil
        }
        await store.send(\.binding.searchQuery, "beach") { $0.searchQuery = "beach" }
        await store.send(.searchQueryDebounced) {
            $0.loadingState = .loading
            $0.lastSearchedQuery = "beach"
        }
        await store.receive(\.searchResponse.success) { $0.loadingState = .loaded(places) }
    }

    @Test
    func tappingAPlaceTellsTheParent() async {
        let store = TestStore(
            initialState: PlacesSearchFeature.State(loadingState: .loaded(places), searchQuery: "beach"),
        ) {
            PlacesSearchFeature()
        }

        await store.send(.placeTapped(places[0]))
        await store.receive(\.delegate.placeSelected)
    }
}
