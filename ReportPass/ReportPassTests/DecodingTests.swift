import Foundation
import Testing
@testable import ReportPass

struct PlaceDecodingTests {

    @Test
    func decodesFullPlace() throws {
        let json = """
        {
            "id": 236,
            "name": "Newport Beach, California",
            "type": "city",
            "detailed_type": "city",
            "url": "/hotel-day-passes/Newport-Beach-236",
            "parent_id": 4,
            "parent_type": "state",
            "state_code": "CA",
            "country_code": "US",
            "city_name": "Newport Beach",
            "latitude": 33.6189,
            "longitude": -117.9298,
            "distance_search_only": false,
            "indexName": "staging_locations",
            "objectID": "Newport Beach, California",
            "queryID": "6bfbd2b0055720ff3a0a13d6a96775bc"
        }
        """.data(using: .utf8)!

        let place = try JSONDecoder().decode(Place.self, from: json)
        #expect(place.id == 236)
        #expect(place.name == "Newport Beach, California")
        #expect(place.type == "city")
        #expect(place.stateCode == "CA")
        #expect(place.countryCode == "US")
        #expect(place.cityName == "Newport Beach")
        #expect(place.latitude == 33.6189)
        #expect(place.longitude == -117.9298)
    }

    @Test
    func decodesPlaceWithMissingOptionalFields() throws {
        let json = """
        {
            "id": 1,
            "name": "Anywhere",
            "latitude": 0,
            "longitude": 0
        }
        """.data(using: .utf8)!

        let place = try JSONDecoder().decode(Place.self, from: json)
        #expect(place.type == nil)
        #expect(place.stateCode == nil)
        #expect(place.cityName == nil)
    }
}

struct HotelDecodingTests {

    @Test
    func decodesMinimalHotel() throws {
        let json = """
        {
            "id": 1990,
            "name": "TWA Hotel"
        }
        """.data(using: .utf8)!

        let hotel = try JSONDecoder().decode(Hotel.self, from: json)
        #expect(hotel.id == 1990)
        #expect(hotel.name == "TWA Hotel")
        #expect(hotel.products.isEmpty)
        #expect(hotel.amenities.isEmpty)
        #expect(hotel.imageURL == nil)
        #expect(hotel.lowestPrice == nil)
    }

    @Test
    func decodesHotelWithImageAndProducts() throws {
        let json = """
        {
            "id": 1990,
            "name": "TWA Hotel",
            "city_name": "New York",
            "state": "New York",
            "country": "United States of America",
            "short_desc": "A trendy spot.",
            "rating": 4.1,
            "reviews": 164,
            "hotel_star": 4,
            "distance_miles": 8.0,
            "desktop_img": "https://example.com/twa.jpg",
            "amenities": [
                { "name": "food", "description": "Food Service" }
            ],
            "products": [
                {
                    "id": 1,
                    "name": "Day Pass",
                    "price": 50.0,
                    "product_type_name": "Day Pass"
                },
                {
                    "id": 2,
                    "name": "Pool Pass",
                    "price": 30.0,
                    "product_type_name": "Pool Pass"
                }
            ]
        }
        """.data(using: .utf8)!

        let hotel = try JSONDecoder().decode(Hotel.self, from: json)
        #expect(hotel.imageURL == URL(string: "https://example.com/twa.jpg"))
        #expect(hotel.products.count == 2)
        #expect(hotel.amenities.first?.name == "food")
        #expect(hotel.lowestPrice == 30.0)
        #expect(hotel.rating == 4.1)
        #expect(hotel.hotelStar == 4)
    }

    @Test
    func decodesHotelsResponse() throws {
        let json = """
        {
            "total": 2,
            "hotels": [
                { "id": 1, "name": "A" },
                { "id": 2, "name": "B" }
            ]
        }
        """.data(using: .utf8)!

        let response = try JSONDecoder().decode(HotelsResponse.self, from: json)
        #expect(response.total == 2)
        #expect(response.hotels.map(\.id) == [1, 2])
    }

    @Test
    func malformedImageURLDecodesToNil() throws {
        let json = """
        {
            "id": 1,
            "name": "X",
            "desktop_img": ""
        }
        """.data(using: .utf8)!

        let hotel = try JSONDecoder().decode(Hotel.self, from: json)
        // URL(string: "") returns nil — decoder should tolerate it.
        #expect(hotel.imageURL == nil)
    }
}
