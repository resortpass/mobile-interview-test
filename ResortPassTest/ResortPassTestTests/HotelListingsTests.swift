import Testing
@testable import ResortPassTest

@MainActor
struct HotelListingsTests {
    @Test
    func viewAppearedStartsLoadingFromIdle() {
        let reducer = HotelListings(serviceManager: .shared)
        var state = HotelListings.State(place: samplePlace)

        _ = reducer.reduce(into: &state, action: .viewAppeared)

        #expect(state.status == .loading)
    }

    @Test
    func secondViewAppearanceDoesNotReload() {
        let reducer = HotelListings(serviceManager: .shared)
        let initialState = HotelListings.State(place: samplePlace, hotels: [sampleHotel], currencySymbol: "$", status: .loaded)
        var state = initialState

        _ = reducer.reduce(into: &state, action: .viewAppeared)

        #expect(state == initialState)
    }

    @Test
    func successResponsePopulatesResults() {
        let reducer = HotelListings(serviceManager: .shared)
        var state = HotelListings.State(place: samplePlace, hotels: [], currencySymbol: "$", status: .loading)

        _ = reducer.reduce(
            into: &state,
            action: .hotelsResponse(.success(sampleHotelResponse))
        )

        #expect(state.hotels == sampleHotelResponse.hotels)
        #expect(state.currencySymbol == "$")
        #expect(state.status == .loaded)
    }

    @Test
    func emptySuccessResponseShowsEmptyState() {
        let reducer = HotelListings(serviceManager: .shared)
        var state = HotelListings.State(place: samplePlace, hotels: [sampleHotel], currencySymbol: "$", status: .loading)

        _ = reducer.reduce(
            into: &state,
            action: .hotelsResponse(.success(emptyHotelResponse))
        )

        #expect(state.hotels.isEmpty)
        #expect(state.currencySymbol == "$")
        #expect(state.status == .empty)
    }

    @Test
    func failureResponseShowsError() {
        let reducer = HotelListings(serviceManager: .shared)
        var state = HotelListings.State(place: samplePlace, hotels: [sampleHotel], currencySymbol: "$", status: .loading)

        _ = reducer.reduce(
            into: &state,
            action: .hotelsResponse(.failure(HotelListingsError(message: "Offline")))
        )

        #expect(state.hotels.isEmpty)
        #expect(state.status == .failed("Offline"))
    }

    @Test
    func missingCoordinatesShowsErrorInsteadOfLoading() {
        let reducer = HotelListings(serviceManager: .shared)
        var state = HotelListings.State(
            place: Place(
                id: 289,
                name: "Brooklyn, Florida",
                type: "alias",
                detailedType: "city_alias",
                url: "/hotel-day-passes/Brooklyn-289",
                parentID: 6,
                parentType: "state",
                stateCode: "FL",
                countryCode: "US",
                cityName: "Brooklyn",
                latitude: nil,
                longitude: nil,
                distanceSearchOnly: nil,
                indexName: "staging_locations",
                objectID: "Brooklyn, Florida",
                queryID: "1fcf29778edb0696edd1bf90af586bdf"
            )
        )

        _ = reducer.reduce(into: &state, action: .viewAppeared)

        #expect(state.status == .failed("This destination does not include map coordinates."))
    }
}
