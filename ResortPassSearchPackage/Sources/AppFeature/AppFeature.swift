import ComposableArchitecture
import HotelListingsFeature
import PlacesSearchFeature

@Reducer
public struct AppFeature {
    @Reducer
    public enum Path {
        case hotelListings(HotelListingsFeature)
    }

    @ObservableState
    public struct State: Equatable {
        public var path = StackState<Path.State>()
        public var placesSearch: PlacesSearchFeature.State

        public init(
            placesSearch: PlacesSearchFeature.State = PlacesSearchFeature.State(),
        ) {
            self.placesSearch = placesSearch
        }
    }

    public enum Action {
        case path(StackActionOf<Path>)
        case placesSearch(PlacesSearchFeature.Action)
    }

    public init() {}

    public var body: some ReducerOf<Self> {
        Scope(state: \.placesSearch, action: \.placesSearch) {
            PlacesSearchFeature()
        }
        Reduce { state, action in
            switch action {
            case .placesSearch(.delegate(.placeSelected(let place))):
                state.path.append(.hotelListings(HotelListingsFeature.State(place: place)))
                return .none

            case .placesSearch:
                return .none

            case .path:
                return .none
            }
        }
        .forEach(\.path, action: \.path)
    }
}

extension AppFeature.Path.State: Equatable {}
