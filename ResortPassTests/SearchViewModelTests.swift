import Foundation
import Testing
@testable import ResortPass

/// Behavioral tests for the autocomplete view model: debouncing, cancellation,
/// and every UI state transition.
///
/// The debounce interval is injected and kept short; waits use generous
/// multiples of it so the suite stays fast without becoming timing-flaky.
@MainActor
struct SearchViewModelTests {
    private static let debounce = Duration.milliseconds(80)

    /// Waits comfortably past the debounce window for the search to settle.
    private func settle() async throws {
        try await Task.sleep(for: .milliseconds(400))
    }

    @Test func startsIdle() {
        let viewModel = SearchViewModel(repository: PlacesRepositoryStub(.success([])))
        #expect(viewModel.state == .idle)
    }

    @Test func rapidTypingIsDebouncedToASingleRequest() async throws {
        let stub = PlacesRepositoryStub(.success([.fixture()]))
        let viewModel = SearchViewModel(repository: stub, debounceInterval: Self.debounce)

        viewModel.searchTerm = "n"
        viewModel.searchTerm = "ne"
        viewModel.searchTerm = "new"
        #expect(viewModel.state.isLoading)

        try await settle()

        // Only the final term must reach the repository.
        #expect(await stub.receivedTerms == ["new"])
        #expect(viewModel.state == .loaded([.fixture()]))
    }

    @Test func inFlightRequestIsCancelledByNewerSearch() async throws {
        let stub = PlacesRepositoryStub(.successAfter(.seconds(5), [.fixture(id: 1, name: "Slow")]))
        let viewModel = SearchViewModel(repository: stub, debounceInterval: .milliseconds(10))

        viewModel.searchTerm = "first"
        // Let the debounce elapse so the first request is genuinely in flight.
        try await Task.sleep(for: .milliseconds(150))

        await stub.set(.success([.fixture(id: 2, name: "Fast")]))
        viewModel.searchTerm = "second"
        try await settle()

        #expect(await stub.cancellationCount == 1)
        #expect(await stub.receivedTerms == ["first", "second"])
        // The cancelled request must not have clobbered the newer result.
        #expect(viewModel.state == .loaded([.fixture(id: 2, name: "Fast")]))
    }

    @Test func clearingTheTermReturnsToIdleWithoutSearching() async throws {
        let stub = PlacesRepositoryStub(.success([.fixture()]))
        let viewModel = SearchViewModel(repository: stub, debounceInterval: Self.debounce)

        viewModel.searchTerm = "new"
        try await settle()
        viewModel.searchTerm = ""

        #expect(viewModel.state == .idle)
        try await settle()
        // Clearing must not trigger another request.
        #expect(await stub.receivedTerms == ["new"])
    }

    @Test func whitespaceOnlyTermsAreIgnored() async throws {
        let stub = PlacesRepositoryStub(.success([.fixture()]))
        let viewModel = SearchViewModel(repository: stub, debounceInterval: Self.debounce)

        viewModel.searchTerm = "   "
        try await settle()

        #expect(viewModel.state == .idle)
        #expect(await stub.receivedTerms.isEmpty)
    }

    @Test func emptyResultsLoadAsEmpty() async throws {
        let viewModel = SearchViewModel(
            repository: PlacesRepositoryStub(.success([])),
            debounceInterval: Self.debounce
        )

        viewModel.searchTerm = "xyzzy"
        try await settle()

        #expect(viewModel.state == .loaded([]))
    }

    @Test func failureSurfacesPresentableMessageAndRetryRecovers() async throws {
        let stub = PlacesRepositoryStub(.failure(APIError.server(statusCode: 500)))
        let viewModel = SearchViewModel(repository: stub, debounceInterval: Self.debounce)

        viewModel.searchTerm = "new"
        try await settle()

        guard case .failed(let message) = viewModel.state else {
            Issue.record("Expected .failed, got \(viewModel.state)")
            return
        }
        #expect(message == APIError.server(statusCode: 500).userMessage)

        // Retry re-runs the same term immediately and recovers.
        await stub.set(.success([.fixture()]))
        viewModel.retry()
        try await settle()

        #expect(viewModel.state == .loaded([.fixture()]))
        #expect(await stub.receivedTerms == ["new", "new"])
    }

    @Test func loadingKeepsPreviousResultsForSmoothUI() async throws {
        let stub = PlacesRepositoryStub(.success([.fixture()]))
        let viewModel = SearchViewModel(repository: stub, debounceInterval: Self.debounce)

        viewModel.searchTerm = "new"
        try await settle()
        viewModel.searchTerm = "newp"

        #expect(viewModel.state == .loading(previous: [.fixture()]))
    }
}
