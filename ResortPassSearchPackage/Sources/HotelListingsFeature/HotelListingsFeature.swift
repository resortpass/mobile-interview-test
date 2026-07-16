import ComposableArchitecture
import Models
import Services

@Reducer
public struct HotelListingsFeature {
    public enum LoadingState: Equatable {
        case loading
        case loaded([Hotel])
        case empty
        case error(String)
    }

    @ObservableState
    public struct State: Equatable {
        public var loadingState: LoadingState
        public let place: Place

        public init(
            loadingState: LoadingState = .loading,
            place: Place,
        ) {
            self.loadingState = loadingState
            self.place = place
        }
    }

    public enum Action {
        case hotelsResponse(Result<[Hotel], any Error>)
        case retryTapped
        case task
    }

    @Dependency(\.hotelsService) var hotelsService

    public init() {}

    public var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .hotelsResponse(.success(let hotels)):
                state.loadingState = hotels.isEmpty ? .empty : .loaded(hotels)
                return .none

            case .hotelsResponse(.failure):
                state.loadingState = .error(
                    "We couldn't load hotels. Please check your connection and try again.",
                )
                return .none

            case .retryTapped:
                state.loadingState = .loading
                return startSearch(state)

            case .task:
                return startSearch(state)
            }
        }
    }

    private func startSearch(_ state: State) -> Effect<Action> {
        .run { [hotelsService, place = state.place] send in
            await send(.hotelsResponse(Result {
                try await hotelsService.search(latitude: place.latitude, longitude: place.longitude)
            }))
        }
    }
}
