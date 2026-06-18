import Foundation
import Observation

@MainActor
@Observable
final class SearchViewModel {
    enum ViewState: Equatable {
        case idle
        case loading
        case results([Place])
        case empty
        case error(String)
    }

    var query: String = ""
    private(set) var state: ViewState = .idle

    private let service: SearchService
    private let debounce: Duration
    /// Exposed `private(set)` so tests can `await` the in-flight search.
    private(set) var searchTask: Task<Void, Never>?
    private var lastSearchedTerm: String = ""

    init(service: SearchService, debounce: Duration = .milliseconds(500)) {
        self.service = service
        self.debounce = debounce
    }

    /// Trigger a search for the given terms. Safe to call repeatedly with
    /// the same value — a search that would not change the displayed results
    /// is dropped so re-binding the TextField (e.g. when the view reappears
    /// after navigating back from the detail screen) cannot restart it.
    func search(for terms: String) {
        let trimmed = terms.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmed.isEmpty else {
            searchTask?.cancel()
            lastSearchedTerm = ""
            state = .idle
            return
        }

        // Already showing (or fetching) results for this term — nothing to do.
        if trimmed == lastSearchedTerm { return }

        searchTask?.cancel()
        lastSearchedTerm = trimmed
        state = .loading

        searchTask = Task { [debounce, service, trimmed] in
            do {
                try await Task.sleep(for: debounce)
                try Task.checkCancellation()
                let results = try await service.autocomplete(
                    terms: trimmed,
                    limit: 10,
                    offset: 0
                )
                try Task.checkCancellation()
                await MainActor.run {
                    self.state = results.isEmpty ? .empty : .results(results)
                }
            } catch is CancellationError {
                // Newer keystroke or view dismissed — nothing to do.
            } catch {
                let apiError = APIError.from(error)
                if apiError == .cancelled { return }
                await MainActor.run {
                    self.state = .error(apiError.localizedDescription)
                }
            }
        }
    }

    func retry() {
        lastSearchedTerm = ""
        search(for: query)
    }
}
