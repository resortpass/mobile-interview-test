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

    var query: String = "" {
        didSet { onQueryChanged() }
    }
    private(set) var state: ViewState = .idle

    private let service: SearchService
    private let debounce: Duration
    private var searchTask: Task<Void, Never>?

    init(service: SearchService, debounce: Duration = .milliseconds(500)) {
        self.service = service
        self.debounce = debounce
    }

    func onAppear() {
        if state == .idle && query.isEmpty {
            state = .idle
        }
    }

    private func onQueryChanged() {
        // Cancel any in-flight request before scheduling another so the
        // user never sees results for a stale keystroke.
        searchTask?.cancel()

        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            state = .idle
            return
        }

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
        onQueryChanged()
    }
}
