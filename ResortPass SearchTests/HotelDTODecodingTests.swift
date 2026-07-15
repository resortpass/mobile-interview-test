import Foundation
import Testing
@testable import ResortPass_Search

struct HotelDTODecodingTests {
    // Trimmed from a real staging response, with the spec sample's
    // angle-bracket URL quirk grafted onto the second hotel.
    private static let payload = Data("""
    {
        "total": 492,
        "currency": {"id": 7, "symbol": "$", "iso_code": "USD", "active": true},
        "hotels": [
            {
                "id": 92,
                "objectID": "92:3235512",
                "name": "The Savoy Hotel & Beach Club",
                "city_name": "Miami",
                "state_code": "FL",
                "rating": 4.5,
                "reviews": 692,
                "hotel_star": 4,
                "availability": true,
                "image": [
                    {"picture": {
                        "url": "https://assets.example.com/uploads/savoy.jpg",
                        "results": {"url": "https://assets.example.com/uploads/results_savoy.jpg"},
                        "details": {"url": "https://assets.example.com/uploads/details_savoy.jpg"}
                    }}
                ],
                "desktop_img": "https://assets.example.com/uploads/savoy.jpg",
                "products": [
                    {"id": 1, "name": "Day Pass", "price": 30.0,
                     "product_type_name": "Day Pass", "quantity": 120},
                    {"id": 2, "name": "Daybed", "price": 150.0,
                     "product_type_name": "Daybed", "quantity": 4}
                ]
            },
            {
                "id": 1990,
                "objectID": "1990:3227034",
                "name": "TWA Hotel",
                "city_name": "New York",
                "state_code": "NY",
                "rating": 4.1,
                "reviews": 164,
                "image": [
                    {"picture": {
                        "url": "/uploads/image/picture/35445/TWA_pool7.jpg",
                        "results": {"url": "<https://assets.example.com/uploads/results_TWA_pool7.jpg>"}
                    }}
                ],
                "products": []
            },
            {
                "id": "not-an-int",
                "name": "Broken Hotel"
            }
        ]
    }
    """.utf8)

    private func decodedHotels() throws -> [Hotel] {
        let response = try JSONDecoder.api.decode(HotelsResponseDTO.self, from: Self.payload)
        let code = response.currency?.isoCode ?? "USD"
        return response.hotels.elements.compactMap { Hotel(dto: $0, currencyCode: code) }
    }

    @Test func decodesRealHotelPayload() throws {
        let hotels = try decodedHotels()

        #expect(hotels.count == 2)
        let savoy = hotels[0]
        #expect(savoy.id == "92:3235512")
        #expect(savoy.name == "The Savoy Hotel & Beach Club")
        #expect(savoy.location == "Miami, FL")
        #expect(savoy.rating == 4.5)
        #expect(savoy.reviewCount == 692)
    }

    @Test func prefersTheFullResolutionOriginalImage() throws {
        let savoy = try decodedHotels()[0]
        #expect(savoy.imageURL?.absoluteString
            == "https://assets.example.com/uploads/savoy.jpg")
    }

    @Test func sanitizesAngleBracketsAndRejectsRelativePaths() throws {
        let twa = try decodedHotels()[1]
        #expect(twa.imageURL?.absoluteString
            == "https://assets.example.com/uploads/results_TWA_pool7.jpg")
    }

    @Test func priceLineUsesTheCheapestProduct() throws {
        let savoy = try decodedHotels()[0]
        #expect(savoy.priceInfo == Hotel.PriceInfo(
            productTypeName: "Day Pass", amount: 30, currencyCode: "USD"
        ))
    }

    @Test func hotelWithNoProductsHasNoPriceLine() throws {
        let twa = try decodedHotels()[1]
        #expect(twa.priceInfo == nil)
    }

    @Test func malformedHotelIsDroppedWithoutFailingTheList() throws {
        let hotels = try decodedHotels()
        #expect(!hotels.contains { $0.name == "Broken Hotel" })
    }

    @Test func hotelWithoutANameIsRejected() {
        let dto = HotelDTO(
            id: 1, objectID: nil, name: "", cityName: nil, stateCode: nil,
            rating: nil, reviews: nil, image: nil, desktopImg: nil,
            products: nil
        )
        #expect(Hotel(dto: dto, currencyCode: "USD") == nil)
    }

    @Test func hotelWithoutObjectIDFallsBackToNumericID() {
        let dto = HotelDTO(
            id: 42, objectID: nil, name: "Fallback Inn", cityName: nil,
            stateCode: nil, rating: nil, reviews: nil, image: nil,
            desktopImg: nil, products: nil
        )
        #expect(Hotel(dto: dto, currencyCode: "USD")?.id == "42")
    }

    @Test func zeroPricedProductsAreIgnored() throws {
        let payload = Data("""
        {"hotels": [{"id": 1, "name": "Freebie Hotel",
          "products": [{"name": "Ghost Pass", "price": 0.0}]}]}
        """.utf8)
        let response = try JSONDecoder.api.decode(HotelsResponseDTO.self, from: payload)
        let hotel = Hotel(dto: response.hotels.elements[0], currencyCode: "USD")

        #expect(hotel?.priceInfo == nil)
    }
}
