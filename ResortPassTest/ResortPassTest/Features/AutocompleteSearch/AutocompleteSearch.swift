import Foundation

struct AutocompleteSearch: Reducer {
    struct State: Equatable {
        enum Status: Equatable {
            case idle
            case loading
            case loaded
            case empty
            case failed(String)
        }

        var query = ""
        var places: [Place] = []
        var status: Status = .idle
        var selectedPlace: Place?

        var isLoading: Bool {
            if case .loading = status {
                return true
            }

            return false
        }
    }

    enum Action: Equatable {
        case queryChanged(String)
        case retryTapped
        case placeTapped(Place)
        case destinationDismissed
        case searchSucceeded(query: String, places: [Place])
        case searchFailed(query: String, message: String)
    }

    private enum CancelID {
        static let search = "autocomplete-search"
    }

    private let serviceManager: RPServiceManager

    init(serviceManager: RPServiceManager) {
        self.serviceManager = serviceManager
    }

    func reduce(into state: inout State, action: Action) -> Effect<Action> {
        switch action {
        case let .queryChanged(query):
            guard query != state.query else {
                return .none
            }

            state.query = query

            let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmedQuery.isEmpty else {
                state.places = []
                state.status = .idle
                return .cancel(id: CancelID.search)
            }

            state.status = .loading
            return searchEffect(for: trimmedQuery)

        case .retryTapped:
            let trimmedQuery = state.query.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmedQuery.isEmpty else {
                return .none
            }

            state.status = .loading
            return searchEffect(for: trimmedQuery, debounceNanoseconds: 0)

        case let .placeTapped(place):
            state.selectedPlace = place
            return .none

        case .destinationDismissed:
            state.selectedPlace = nil
            return .none

        case let .searchSucceeded(query, places):
            guard query == state.query.trimmingCharacters(in: .whitespacesAndNewlines) else {
                return .none
            }

            state.places = places
            state.status = places.isEmpty ? .empty : .loaded
            return .none

        case let .searchFailed(query, message):
            guard query == state.query.trimmingCharacters(in: .whitespacesAndNewlines) else {
                return .none
            }

            state.places = []
            state.status = .failed(message)
            return .none
        }
    }

    private func searchEffect(for query: String, debounceNanoseconds: UInt64 = 500_000_000) -> Effect<Action> {
        .run(id: CancelID.search, cancelInFlight: true) { send in
            do {
                if debounceNanoseconds > 0 {
                    try await Task.sleep(nanoseconds: debounceNanoseconds)
                }

                try Task.checkCancellation()
                let places = try await serviceManager.searchPlacesAutocomplete(terms: query)
                await send(.searchSucceeded(query: query, places: places))
            } catch is CancellationError {
                return
            } catch {
                let message = (error as? LocalizedError)?.errorDescription ?? "Something went wrong. Please try again."
                await send(.searchFailed(query: query, message: message))
            }
        }
    }
}
