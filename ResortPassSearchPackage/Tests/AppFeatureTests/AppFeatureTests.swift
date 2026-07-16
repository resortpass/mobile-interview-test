@testable import AppFeature
import ComposableArchitecture
import HotelListingsFeature
import Models
import Testing

@MainActor
struct AppFeatureTests {
    @Test
    func selectingAPlacePushesItsHotelListings() async {
        let place = Place(
            id: 1,
            name: "Miami Beach",
            type: .city,
            latitude: 25.790654,
            longitude: -80.130045,
        )
        let store = TestStore(initialState: AppFeature.State()) {
            AppFeature()
        }

        await store.send(.placesSearch(.delegate(.placeSelected(place)))) {
            $0.path[id: 0] = .hotelListings(HotelListingsFeature.State(place: place))
        }
    }
}
