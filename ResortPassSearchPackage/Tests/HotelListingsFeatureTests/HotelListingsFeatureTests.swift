import ComposableArchitecture
import HotelListingsFeature
import Models
import Services
import Testing

private let errorMessage = "We couldn't load hotels. Please check your connection and try again."

private let hotels = [
    Hotel(
        id: 1,
        name: "The Fontainebleau",
        cityName: "Miami Beach",
        stateCode: "FL",
        images: [],
        averageRating: 4.5,
        reviews: 1200,
        products: [],
    ),
    Hotel(
        id: 2,
        name: "Eden Roc Miami Beach",
        cityName: "Miami Beach",
        stateCode: "FL",
        images: [],
        averageRating: 4.2,
        reviews: 800,
        products: [],
    ),
]

private let place = Place(
    id: 1,
    name: "Miami Beach",
    type: .city,
    latitude: 25.790654,
    longitude: -80.130045,
)

private struct SearchFailure: Error {}

@MainActor
struct HotelListingsFeatureTests {
    @Test
    func fetchesHotelsOnAppear() async {
        let store = TestStore(initialState: HotelListingsFeature.State(place: place)) {
            HotelListingsFeature()
        } withDependencies: {
            $0.hotelsService.search = { latitude, longitude in
                #expect(latitude == place.latitude)
                #expect(longitude == place.longitude)
                return hotels
            }
        }

        #expect(store.state.loadingState == .loading)
        await store.send(.task)
        await store.receive(\.hotelsResponse.success) {
            $0.loadingState = .loaded(hotels)
        }
    }

    @Test
    func noHotelsIsItsOwnState() async {
        let store = TestStore(initialState: HotelListingsFeature.State(place: place)) {
            HotelListingsFeature()
        } withDependencies: {
            $0.hotelsService.search = { _, _ in [] }
        }

        await store.send(.task)
        await store.receive(\.hotelsResponse.success) {
            $0.loadingState = .empty
        }
    }

    @Test
    func failureSurfacesTheErrorState() async {
        let store = TestStore(initialState: HotelListingsFeature.State(place: place)) {
            HotelListingsFeature()
        } withDependencies: {
            $0.hotelsService.search = { _, _ in throw SearchFailure() }
        }

        await store.send(.task)
        await store.receive(\.hotelsResponse.failure) {
            $0.loadingState = .error(errorMessage)
        }
    }

    @Test
    func retryReRunsTheFailedRequest() async {
        let attempts = LockIsolated(0)
        let store = TestStore(initialState: HotelListingsFeature.State(place: place)) {
            HotelListingsFeature()
        } withDependencies: {
            $0.hotelsService.search = { _, _ in
                let attempt = attempts.withValue { count -> Int in
                    count += 1
                    return count
                }
                if attempt == 1 { throw SearchFailure() }
                return hotels
            }
        }

        await store.send(.task)
        await store.receive(\.hotelsResponse.failure) {
            $0.loadingState = .error(errorMessage)
        }
        await store.send(.retryTapped) {
            $0.loadingState = .loading
        }
        await store.receive(\.hotelsResponse.success) {
            $0.loadingState = .loaded(hotels)
        }
        #expect(attempts.value == 2)
    }
}
