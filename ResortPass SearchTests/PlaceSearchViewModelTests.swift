import Foundation
import Testing
@testable import ResortPass_Search

@MainActor
struct PlaceSearchViewModelTests {
    private let stub = PlaceSearchingStub()
    private let clock = ImmediateClock()

    private func makeViewModel() -> PlaceSearchViewModel {
        PlaceSearchViewModel(placeSearcher: stub, clock: clock)
    }

    @Test func startsIdle() {
        let viewModel = makeViewModel()
        #expect(viewModel.state == .idle)
        #expect(viewModel.isSearching == false)
    }

    @Test func successfulSearchLoadsPlaces() async {
        let miami = Place.fixture()
        stub.result = .success([miami])
        let viewModel = makeViewModel()

        viewModel.searchTerm = "Miami"
        await viewModel.searchTask?.value

        #expect(viewModel.state == .loaded([miami]))
        #expect(viewModel.isSearching == false)
        #expect(stub.searchedTerms == ["Miami"])
    }

    @Test func noResultsShowsEmptyState() async {
        stub.result = .success([])
        let viewModel = makeViewModel()

        viewModel.searchTerm = "Miamiii"
        await viewModel.searchTask?.value

        #expect(viewModel.state == .empty)
    }

    @Test func failureShowsErrorStateWithUserMessage() async {
        stub.result = .failure(APIError.server(statusCode: 500))
        let viewModel = makeViewModel()

        viewModel.searchTerm = "Miami"
        await viewModel.searchTask?.value

        #expect(viewModel.state == .failed(message: APIError.server(statusCode: 500).userMessage))
        #expect(viewModel.isSearching == false)
    }

    @Test func rapidTypingCoalescesIntoOneRequest() async {
        stub.result = .success([.fixture()])
        let viewModel = makeViewModel()

        viewModel.searchTerm = "M"
        viewModel.searchTerm = "Mi"
        viewModel.searchTerm = "Mia"
        await viewModel.searchTask?.value

        #expect(stub.searchedTerms == ["Mia"])
    }

    @Test func debounceWaitsTheConfiguredInterval() async {
        stub.result = .success([.fixture()])
        let viewModel = PlaceSearchViewModel(
            placeSearcher: stub,
            clock: clock,
            debounceInterval: .milliseconds(500)
        )

        viewModel.searchTerm = "Miami"
        await viewModel.searchTask?.value

        #expect(clock.sleepDurations == [.milliseconds(500)])
    }

    @Test func clearingTheTermReturnsToIdleWithoutSearching() async {
        stub.result = .success([.fixture()])
        let viewModel = makeViewModel()

        viewModel.searchTerm = "Miami"
        await viewModel.searchTask?.value
        viewModel.searchTerm = ""

        #expect(viewModel.state == .idle)
        #expect(stub.searchedTerms == ["Miami"])
    }

    @Test func whitespaceOnlyTermIsTreatedAsEmpty() {
        let viewModel = makeViewModel()

        viewModel.searchTerm = "   "

        #expect(viewModel.state == .idle)
        #expect(viewModel.searchTask == nil)
        #expect(stub.searchedTerms.isEmpty)
    }

    @Test func searchTermIsTrimmedBeforeSearching() async {
        stub.result = .success([.fixture()])
        let viewModel = makeViewModel()

        viewModel.searchTerm = "  Miami  "
        await viewModel.searchTask?.value

        #expect(stub.searchedTerms == ["Miami"])
    }

    // Models a cancel landing after the debounce sleep's continuation is
    // already queued (ImmediateClock never throws on cancellation): the
    // stale task must not overwrite the .idle state.
    @Test func clearingDuringDebounceDoesNotResurrectLoadingState() async {
        stub.result = .success([.fixture()])
        let viewModel = makeViewModel()

        viewModel.searchTerm = "M"
        let pendingTask = viewModel.searchTask
        viewModel.searchTerm = ""
        await pendingTask?.value

        #expect(viewModel.state == .idle)
        #expect(viewModel.isSearching == false)
        #expect(stub.searchedTerms.isEmpty)
    }

    // A CancellationError arriving while our task is NOT cancelled (the
    // OS tore down the connection) is a real failure.
    @Test func cancellationErrorWithoutTaskCancellationBecomesFailure() async {
        stub.result = .failure(CancellationError())
        let viewModel = makeViewModel()

        viewModel.searchTerm = "Miami"
        await viewModel.searchTask?.value

        #expect(viewModel.state == .failed(message: APIError.transport.userMessage))
        #expect(viewModel.isSearching == false)
    }

    @Test func reassigningTheSameTermDoesNotRestartTheSearch() async {
        stub.result = .success([.fixture()])
        let viewModel = makeViewModel()

        viewModel.searchTerm = "Miami"
        await viewModel.searchTask?.value
        let sleepsSoFar = clock.sleepDurations.count

        viewModel.searchTerm = "Miami"
        await viewModel.searchTask?.value

        #expect(stub.searchedTerms == ["Miami"])
        #expect(clock.sleepDurations.count == sleepsSoFar)
    }

    @Test func completedSearchTermTracksTheSearchedTermNotTheLiveOne() async {
        stub.result = .success([])
        let viewModel = makeViewModel()

        viewModel.searchTerm = "Miamix"
        await viewModel.searchTask?.value
        #expect(viewModel.completedSearchTerm == "Miamix")

        viewModel.searchTerm = "Miami"

        #expect(viewModel.completedSearchTerm == "Miamix")
    }

    @Test func retryAfterFailureSearchesAgainImmediately() async {
        stub.result = .failure(APIError.transport)
        let viewModel = makeViewModel()

        viewModel.searchTerm = "Miami"
        await viewModel.searchTask?.value
        #expect(viewModel.state == .failed(message: APIError.transport.userMessage))
        let sleepsBeforeRetry = clock.sleepDurations.count

        let miami = Place.fixture()
        stub.result = .success([miami])
        viewModel.retry()
        await viewModel.searchTask?.value

        #expect(viewModel.state == .loaded([miami]))
        #expect(stub.searchedTerms == ["Miami", "Miami"])
        #expect(clock.sleepDurations.count == sleepsBeforeRetry)
    }
}
