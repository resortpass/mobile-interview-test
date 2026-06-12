import Foundation
import Testing
@testable import ResortPass

/// Decoding and DTO→domain mapping tests, including how malformed or missing
/// fields degrade.
struct DecodingTests {
    private nonisolated static func decoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return decoder
    }

    // MARK: Places

    @Test func malformedPlaceEntriesAreSkippedNotFatal() throws {
        let json = Data("""
        [
            {"id": 236, "name": "Newport Beach, California", "type": "city",
             "country_code": "US", "latitude": 33.6189, "longitude": -117.9298},
            {"id": "not-an-int", "name": 42},
            {"id": 39, "name": "New Orleans, Louisiana", "type": "city",
             "country_code": "US", "latitude": 29.95, "longitude": -90.07}
        ]
        """.utf8)

        let decoded = try Self.decoder().decode(LossyArray<PlaceDTO>.self, from: json)
        let places = decoded.elements.compactMap { $0.toDomain() }

        #expect(places.map(\.id) == [236, 39])
    }

    @Test func placesWithoutCoordinatesAreDroppedDuringMapping() throws {
        // A place we can't run a hotel search for would dead-end on tap.
        let dto = PlaceDTO(
            id: 1, name: "Nowhere", type: "city",
            countryCode: nil, latitude: nil, longitude: nil
        )
        #expect(dto.toDomain() == nil)
    }

    @Test func unknownPlaceTypeFallsBackGracefully() throws {
        let dto = PlaceDTO(
            id: 1, name: "Atlantis", type: "underwater_kingdom",
            countryCode: nil, latitude: 1, longitude: 2
        )
        #expect(dto.toDomain()?.kind == .unknown)
    }

    // MARK: Hotels

    @Test func hotelResponseDecodesAndMapsTheInterestingFields() throws {
        let json = Data("""
        {
            "total": 164,
            "currency": {"id": 7, "symbol": "$", "iso_code": "USD"},
            "hotels": [
                {
                    "id": 1990,
                    "objectID": "1990:3227034",
                    "name": "TWA Hotel",
                    "rating": 4.1,
                    "avg_rating": 0.0,
                    "reviews": 164,
                    "hotel_star": 4,
                    "city_name": "New York",
                    "state_code": "NY",
                    "short_desc": "Rooftop pool with runway views.",
                    "desktop_img": "<https://assets-staging.resortpass.dev/uploads/pic.jpg>",
                    "image": [
                        {"picture": {
                            "url": "/uploads/image/picture/35445/TWA_pool7.jpg",
                            "results": {"url": "<https://assets-staging.resortpass.dev/uploads/results_TWA_pool7.jpg>"}
                        }}
                    ],
                    "product_name": "Pool Pass 9pm-10:45pm",
                    "products": [
                        {"id": 1, "name": "Day Pass", "price": 50.0, "availability": "available"},
                        {"id": 2, "name": "Cabana", "price": 25.0, "availability": "available"},
                        {"id": 3, "name": "Sold Out Deal", "price": 5.0, "availability": "sold_out"}
                    ],
                    "vibes": {"primary": "Trendy", "secondary": null}
                }
            ]
        }
        """.utf8)

        let response = try Self.decoder().decode(HotelSearchResponseDTO.self, from: json)
        let symbol = response.currency?.symbol ?? "$"
        let hotels = (response.hotels?.elements ?? []).compactMap { $0.toDomain(currencySymbol: symbol) }

        let hotel = try #require(hotels.first)
        #expect(hotel.id == "1990:3227034")
        #expect(hotel.name == "TWA Hotel")
        #expect(hotel.rating == 4.1)
        #expect(hotel.reviewCount == 164)
        #expect(hotel.starCount == 4)
        #expect(hotel.locationText == "New York, NY")
        #expect(hotel.vibe == "Trendy")
        #expect(hotel.featuredProductName == "Pool Pass 9pm-10:45pm")
        // Cheapest *available* product wins; the cheaper sold-out one is ignored.
        #expect(hotel.startingPrice == Money(amount: 25, currencySymbol: "$"))
        // Angle brackets are stripped and the list-sized rendition is preferred.
        #expect(hotel.imageURL?.absoluteString == "https://assets-staging.resortpass.dev/uploads/results_TWA_pool7.jpg")
    }

    @Test func zeroRatingMeansUnratedAndAvgRatingIsAFallback() throws {
        let json = Data("""
        {"hotels": [
            {"objectID": "1", "name": "Unrated", "rating": 0.0, "avg_rating": 0.0},
            {"objectID": "2", "name": "Fallback", "avg_rating": 3.8}
        ]}
        """.utf8)

        let response = try Self.decoder().decode(HotelSearchResponseDTO.self, from: json)
        let hotels = (response.hotels?.elements ?? []).compactMap { $0.toDomain(currencySymbol: "$") }

        #expect(hotels[0].rating == nil)
        #expect(hotels[1].rating == 3.8)
    }

    @Test func hotelsWithoutNamesAreDropped() throws {
        let json = Data("""
        {"hotels": [{"objectID": "1"}, {"objectID": "2", "name": "Kept"}]}
        """.utf8)

        let response = try Self.decoder().decode(HotelSearchResponseDTO.self, from: json)
        let hotels = (response.hotels?.elements ?? []).compactMap { $0.toDomain(currencySymbol: "$") }

        #expect(hotels.map(\.name) == ["Kept"])
    }

    // MARK: Money

    @Test func wholeAmountsDropCentsInFormatting() {
        #expect(Money(amount: 50, currencySymbol: "$").formatted == "$50")
        #expect(Money(amount: 49.5, currencySymbol: "$").formatted == "$49.50")
    }
}
