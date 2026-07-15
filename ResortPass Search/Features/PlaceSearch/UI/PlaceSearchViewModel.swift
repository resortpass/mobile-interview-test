import Foundation
import Observation

@MainActor
@Observable
final class PlaceSearchViewModel {

    nonisolated static let searchDebounce = 500

    var searchTerm = "" {
        didSet {
            // TextField bindings re-send identical values on focus changes.
            guard searchTerm != oldValue else { return }
            searchTermDidChange()
        }
    }

    /// The trimmed term the current `state` answers for; `searchTerm` may
    /// already hold newer, unsearched keystrokes.
    private(set) var completedSearchTerm = ""

    /// Kept at the previous `.loaded` value while a refinement is in
    /// flight so results don't flicker away on every keystroke.
    private(set) var state: LoadState<[Place]> = .idle

    private(set) var isSearching = false

    @ObservationIgnored private let placeSearcher: any PlaceSearching
    @ObservationIgnored private let clock: any Clock<Duration>
    @ObservationIgnored private let debounceInterval: Duration

    // Internal so tests can await completion.
    @ObservationIgnored private(set) var searchTask: Task<Void, Never>?

    init(
        placeSearcher: any PlaceSearching,
        clock: any Clock<Duration> = ContinuousClock(),
        debounceInterval: Duration = .milliseconds(PlaceSearchViewModel.searchDebounce)
    ) {
        self.placeSearcher = placeSearcher
        self.clock = clock
        self.debounceInterval = debounceInterval
    }

    func retry() {
        scheduleSearch(delay: .zero)
    }

    private func searchTermDidChange() {
        scheduleSearch(delay: debounceInterval)
    }

    private func scheduleSearch(delay: Duration) {
        searchTask?.cancel()
        isSearching = false

        let term = searchTerm.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else {
            searchTask = nil
            state = .idle
            return
        }

        searchTask = Task { [weak self] in
            guard let self else { return }
            do {
                if delay > .zero {
                    try await self.clock.sleep(for: delay)
                }
                // A cancel() from a later edit can land after the sleep
                // already resumed; don't let the stale task run on.
                try Task.checkCancellation()

                self.isSearching = true
                if self.state.value == nil {
                    self.state = .loading
                }

                let places = try await self.placeSearcher.places(matching: term)
                try Task.checkCancellation()

                self.isSearching = false
                self.completedSearchTerm = term
                self.state = places.isEmpty ? .empty : .loaded(places)
            } catch {
                // nil message means superseded by a newer edit.
                guard let message = APIError.failureMessage(for: error) else { return }
                self.isSearching = false
                self.state = .failed(message: message)
            }
        }
    }
}
