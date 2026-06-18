import Foundation
import Testing
@testable import ReportPass

@MainActor
struct SearchViewModelTests {

    @Test
    func startsIdle() {
        let viewModel = SearchViewModel(service: FakeSearchService(), debounce: .zero)
        #expect(viewModel.state == .idle)
        #expect(viewModel.query == "")
    }

    @Test
    func successfulSearchTransitionsLoadingThenResults() async {
        let service = FakeSearchService()
        let place = Place.fixture()
        service.result = .success([place])
        let viewModel = SearchViewModel(service: service, debounce: .zero)

        viewModel.search(for: "newport")
        #expect(viewModel.state == .loading)

        await viewModel.searchTask?.value
        #expect(viewModel.state == .results([place]))
        #expect(service.calls == ["newport"])
    }

    @Test
    func emptyResultsTransitionsToEmptyState() async {
        let service = FakeSearchService()
        service.result = .success([])
        let viewModel = SearchViewModel(service: service, debounce: .zero)

        viewModel.search(for: "qzqzqz")
        await viewModel.searchTask?.value

        #expect(viewModel.state == .empty)
    }

    @Test
    func failureTransitionsToErrorState() async {
        let service = FakeSearchService()
        service.result = .failure(APIError.statusCode(500))
        let viewModel = SearchViewModel(service: service, debounce: .zero)

        viewModel.search(for: "newport")
        await viewModel.searchTask?.value

        guard case .error(let message) = viewModel.state else {
            Issue.record("Expected error state, got \(viewModel.state)")
            return
        }
        #expect(message.contains("500"))
    }

    @Test
    func blankQueryReturnsToIdleAndCancelsInflight() async {
        let service = FakeSearchService()
        service.delay = .milliseconds(200)
        service.result = .success([Place.fixture()])
        let viewModel = SearchViewModel(service: service, debounce: .zero)

        viewModel.search(for: "newport")
        #expect(viewModel.state == .loading)
        let inflight = viewModel.searchTask

        viewModel.search(for: "   ")
        #expect(viewModel.state == .idle)
        await inflight?.value
        #expect(inflight?.isCancelled == true)
    }

    @Test
    func newSearchCancelsPreviousTask() async {
        let service = FakeSearchService()
        service.delay = .milliseconds(200)
        service.result = .success([Place.fixture()])
        let viewModel = SearchViewModel(service: service, debounce: .zero)

        viewModel.search(for: "newp")
        let firstTask = viewModel.searchTask
        viewModel.search(for: "newport")

        await firstTask?.value
        #expect(firstTask?.isCancelled == true)
    }

    @Test
    func sameTermIsNotRefetched() async {
        let service = FakeSearchService()
        service.result = .success([Place.fixture()])
        let viewModel = SearchViewModel(service: service, debounce: .zero)

        viewModel.search(for: "newport")
        await viewModel.searchTask?.value
        let firstCallCount = service.calls.count

        // Calling again with the same term — e.g. a TextField re-bind on
        // back-navigation — must not restart the network request.
        viewModel.search(for: "newport")
        #expect(service.calls.count == firstCallCount)
        #expect(viewModel.state == .results([Place.fixture()]))
    }

    @Test
    func debounceDelaysNetworkRequest() async throws {
        let service = FakeSearchService()
        service.result = .success([Place.fixture()])
        let viewModel = SearchViewModel(
            service: service,
            debounce: .milliseconds(80)
        )

        viewModel.search(for: "newport")
        #expect(viewModel.state == .loading)
        #expect(service.calls.isEmpty)

        // Half the debounce window — request must still be pending.
        try await Task.sleep(for: .milliseconds(30))
        #expect(service.calls.isEmpty)

        await viewModel.searchTask?.value
        #expect(service.calls == ["newport"])
    }

    @Test
    func retryReissuesRequestForCurrentQuery() async {
        let service = FakeSearchService()
        service.result = .failure(APIError.statusCode(500))
        let viewModel = SearchViewModel(service: service, debounce: .zero)
        viewModel.query = "newport"

        viewModel.search(for: viewModel.query)
        await viewModel.searchTask?.value
        let callsAfterFailure = service.calls.count

        service.result = .success([Place.fixture()])
        viewModel.retry()
        await viewModel.searchTask?.value

        #expect(service.calls.count == callsAfterFailure + 1)
        #expect(viewModel.state == .results([Place.fixture()]))
    }
}
