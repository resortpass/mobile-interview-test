import ComposableArchitecture
import Foundation
import Models
import Services

@Reducer
public struct PlacesSearchFeature {
    /// Keeps initial, empty, loaded, loading, and error outcomes mutually exclusive.
    public enum LoadingState: Equatable {
        case idle
        case loading
        case loaded([Place])
        case empty
        case error(String)
    }

    @ObservableState
    public struct State: Equatable {
        public var loadingState: LoadingState
        public var searchQuery: String

        /// Query represented by the current loading state, used to suppress repeat searches.
        var lastSearchedQuery: String?

        /// Search terms normalized for API calls and repeat-search comparison.
        var trimmedQuery: String {
            searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        }

        public init(
            loadingState: LoadingState = .idle,
            searchQuery: String = "",
        ) {
            self.loadingState = loadingState
            self.searchQuery = searchQuery
        }
    }

    public enum Action: BindableAction {
        case binding(BindingAction<State>)
        case delegate(Delegate)
        case placeTapped(Place)
        case retryTapped
        case searchQueryDebounced
        case searchResponse(Result<[Place], any Error>)

        /// Parent-owned events; CasePathable supports nested TestStore assertions.
        @CasePathable
        public enum Delegate {
            case placeSelected(Place)
        }
    }

    private enum CancelID { case search }

    @Dependency(\.placesService) var placesService

    public init() {}

    public var body: some ReducerOf<Self> {
        BindingReducer()
        Reduce { state, action in
            switch action {
            case .binding(\.searchQuery):
                // Clearing cancels work so a late response cannot repopulate the field.
                guard state.trimmedQuery.isEmpty else { return .none }
                state.loadingState = .idle
                state.lastSearchedQuery = nil
                return .cancel(id: CancelID.search)

            case .placeTapped(let place):
                return .send(.delegate(.placeSelected(place)))

            case .retryTapped:
                return startSearch(&state)

            case .searchQueryDebounced:
                // Returning to the screen can re-send this action for the displayed query.
                guard state.trimmedQuery != state.lastSearchedQuery else { return .none }
                return startSearch(&state)

            case .searchResponse(.success(let places)):
                state.loadingState = places.isEmpty ? .empty : .loaded(places)
                return .none

            case .searchResponse(.failure):
                // Transport descriptions expose implementation details, so guests receive stable copy.
                state.loadingState = .error(
                    "We couldn't complete your search. Please check your connection and try again.",
                )
                return .none

            case .binding, .delegate:
                return .none
            }
        }
    }

    private func startSearch(_ state: inout State) -> Effect<Action> {
        let terms = state.trimmedQuery
        guard !terms.isEmpty else { return .none }
        state.loadingState = .loading
        state.lastSearchedQuery = terms
        return .run { [placesService, terms] send in
            await send(.searchResponse(Result { try await placesService.autocomplete(terms: terms) }))
        }
        // Cancel prior requests so stale results cannot replace the current query.
        .cancellable(id: CancelID.search, cancelInFlight: true)
    }
}
