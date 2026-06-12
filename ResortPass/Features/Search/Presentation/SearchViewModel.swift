import Foundation
import Observation

/// Drives the autocomplete screen (Screen 1).
///
/// Data flow is unidirectional: the view writes `searchTerm` (user intent), the
/// view model debounces, queries the repository, and publishes a new `state`;
/// the view renders exhaustively from `state` and never mutates it directly.
@Observable @MainActor
final class SearchViewModel {
    /// UI state. Read-only to the view.
    private(set) var state: LoadState<[Place]> = .idle

    /// Bound to the search field. Every change schedules a debounced search.
    var searchTerm = "" {
        didSet {
            guard searchTerm != oldValue else { return }
            startSearch(after: debounceInterval)
        }
    }

    private let repository: any PlacesRepository
    private let debounceInterval: Duration
    private var searchTask: Task<Void, Never>?

    /// - Parameter debounceInterval: injectable so tests don't wait 500 ms.
    init(
        repository: any PlacesRepository,
        debounceInterval: Duration = .milliseconds(500)
    ) {
        self.repository = repository
        self.debounceInterval = debounceInterval
    }

    /// Re-runs the current term immediately (no debounce) after a failure.
    func retry() {
        startSearch(after: .zero)
    }

    private func startSearch(after delay: Duration) {
        // Cancelling the previous task is what the brief asks for, and it also
        // tears down the in-flight URLSession request for free, because
        // cancellation propagates through structured concurrency.
        searchTask?.cancel()

        let term = searchTerm.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else {
            searchTask = nil
            state = .idle
            return
        }

        // Keep the previous results on screen (dimmed) while the new search runs.
        state = .loading(previous: state.value)

        searchTask = Task { [weak self, repository] in
            do {
                // Debounce: throws CancellationError if another keystroke
                // arrives within the interval, abandoning this task.
                try await Task.sleep(for: delay)
                let places = try await repository.places(matching: term)
                guard !Task.isCancelled else { return }
                self?.state = .loaded(places)
            } catch is CancellationError {
                // Superseded by a newer keystroke; the newer task owns the state.
            } catch {
                guard !Task.isCancelled else { return }
                self?.state = .failed(message: error.presentableMessage)
            }
        }
    }
}
