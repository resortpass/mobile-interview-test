import Dependencies
import Foundation
import Models
import ResortPassSearchAPIClient
import Services
import Testing

/// Decodes a committed fixture through the generated API types.
private func fixture(_ name: String) throws -> ResortPassSearchAPIClient.HotelSearchResponse {
    let url = try #require(Bundle.module.url(forResource: name, withExtension: "json"))
    return try JSONDecoder().decode(
        ResortPassSearchAPIClient.HotelSearchResponse.self,
        from: Data(contentsOf: url),
    )
}

/// Runs live hotel mapping with APIClient stubbed.
private func search(returning response: ResortPassSearchAPIClient.HotelSearchResponse) async throws -> [Models.Hotel] {
    try await withDependencies {
        $0.apiClient.searchHotels = { _, _ in response }
    } operation: {
        try await HotelsService.liveValue.search(latitude: 0, longitude: 0)
    }
}

struct HotelsServiceTests {
    @Test
    func productsDefaultToUSDWhenResponseCurrencyIsMissing() async throws {
        var hotel = ResortPassSearchAPIClient.Hotel(
            city_name: "Miami",
            id: 1,
            name: "Fallback Currency Hotel",
            state_code: "FL",
        )
        hotel.products = [
            Components.Schemas.Product(availability: "available", name: "Day Pass", price: 25),
        ]

        let hotels = try await search(returning: HotelSearchResponse(hotels: [hotel]))
        let product = try #require(hotels.first?.products.first)

        #expect(product.currencyCode == "USD")
    }

    @Test
    func productsMissingANameOrPriceAreOmitted() async throws {
        var hotel = ResortPassSearchAPIClient.Hotel(
            city_name: "Miami",
            id: 1,
            name: "Incomplete Products Hotel",
            state_code: "FL",
        )
        hotel.products = [
            Components.Schemas.Product(availability: "available", name: nil, price: 25),
            Components.Schemas.Product(availability: "available", name: "Daybed", price: nil),
            Components.Schemas.Product(availability: "available", name: "Cabana", price: 100),
        ]

        let hotels = try await search(returning: HotelSearchResponse(hotels: [hotel]))
        let products = try #require(hotels.first?.products)

        #expect(products == [
            Product(name: "Cabana", price: 100, isAvailable: true, currencyCode: "USD"),
        ])
    }

    @Test
    func searchMapsStagingResponseToDomainHotels() async throws {
        let hotels = try await search(returning: fixture("hotels-search"))

        #expect(hotels.count == 3)
        let savoy = try #require(hotels.first)
        #expect(savoy.id == 92)
        #expect(savoy.name == "The Savoy Hotel & Beach Club")
        #expect(savoy.cityName == "Miami")
        #expect(savoy.stateCode == "FL")
        #expect(savoy.averageRating == 4.5)
        #expect(savoy.reviews == 692)
        #expect(savoy.images.count == 20)
        #expect(savoy.images.first?.lastPathComponent == "results_Savoy-pool-overhead.jpg")
        #expect(savoy.products == [
            Product(name: "Day Pass", price: 25, isAvailable: true, currencyCode: "USD"),
            Product(name: "Daybed", price: 150, isAvailable: true, currencyCode: "USD"),
        ])
    }

    @Test
    func missingOptionalFieldsFallBackToSafeDefaults() async throws {
        let bareHotel = ResortPassSearchAPIClient.Hotel(
            city_name: "Miami",
            id: 1,
            name: "Bare Hotel",
            state_code: "FL",
        )

        let hotels = try await search(returning: HotelSearchResponse(hotels: [bareHotel]))
        let bare = try #require(hotels.first)
        #expect(bare.images.isEmpty)
        #expect(bare.averageRating == nil)
        #expect(bare.reviews == 0)

        let noHotels = try await search(returning: HotelSearchResponse())
        #expect(noHotels.isEmpty)
    }

    @Test
    func imageEntriesWithoutUsableURLsAreDropped() async throws {
        var hotel = ResortPassSearchAPIClient.Hotel(
            city_name: "Miami",
            id: 1,
            name: "Patchy Images Hotel",
            state_code: "FL",
        )
        hotel.image = [
            Components.Schemas.HotelImage(picture: Components.Schemas.Picture(url: "https://example.com/pool.jpg")),
            Components.Schemas.HotelImage(picture: nil),
            Components.Schemas.HotelImage(picture: Components.Schemas.Picture(url: nil)),
        ]

        let hotels = try await search(returning: HotelSearchResponse(hotels: [hotel]))
        let mapped = try #require(hotels.first)
        #expect(mapped.images == [URL(string: "https://example.com/pool.jpg")])
    }

    @Test
    func averageRatingFallsBackToTheFirstPositiveValue() async throws {
        var hotel = ResortPassSearchAPIClient.Hotel(
            city_name: "Miami",
            id: 1,
            name: "Rated Hotel",
            state_code: "FL",
        )
        hotel.rating = 0
        hotel.avg_rating = 4.3

        let hotels = try await search(returning: HotelSearchResponse(hotels: [hotel]))
        let mapped = try #require(hotels.first)
        #expect(mapped.averageRating == 4.3)
    }
}
