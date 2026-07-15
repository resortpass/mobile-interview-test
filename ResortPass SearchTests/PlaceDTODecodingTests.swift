import Foundation
import Testing
@testable import ResortPass_Search

struct PlaceDTODecodingTests {
    // Trimmed from a real staging API response for "Miami".
    private static let realPayload = Data("""
    [
        {
            "id": 14,
            "name": "Miami, Florida",
            "type": "city",
            "detailed_type": "city",
            "url": "/hotel-day-passes/Miami-14",
            "parent_id": 6,
            "parent_type": "state",
            "state_code": "FL",
            "country_code": "US",
            "city_name": "Miami",
            "latitude": 25.7616798,
            "longitude": -80.1917902,
            "distance_search_only": false,
            "indexName": "staging_locations",
            "objectID": "Miami, Florida",
            "queryID": "8c1a2a84c72f20b1636084574950a12a"
        },
        {
            "id": 2443,
            "name": "Miami Marriott Biscayne Bay",
            "type": "hotel",
            "detailed_type": "hotel",
            "url": "/miami-marriott-biscayne-bay",
            "state_code": "FL",
            "country_code": "US",
            "city_name": "Miami",
            "latitude": 25.7909309,
            "longitude": -80.1865475
        },
        {
            "id": 36899,
            "name": "Miami, New Mexico",
            "type": "alias",
            "detailed_type": "city_alias",
            "url": "",
            "state_code": "NM",
            "latitude": 36.28955,
            "longitude": -104.811769
        }
    ]
    """.utf8)

    @Test func decodesRealAutocompletePayload() throws {
        let response = try JSONDecoder.api.decode(
            LossyDecodableArray<PlaceDTO>.self, from: Self.realPayload
        )
        let places = response.elements.compactMap(Place.init(dto:))

        #expect(places.count == 3)
        #expect(places[0] == Place(
            numericID: 14,
            name: "Miami, Florida",
            kind: .city,
            coordinate: Coordinate(latitude: 25.7616798, longitude: -80.1917902)
        ))
        #expect(places[1].kind == .hotel)
        #expect(places[2].kind == .alias)
    }

    @Test func malformedElementIsDroppedWithoutFailingTheList() throws {
        let payload = Data("""
        [
            {"id": 1, "name": "Valid", "type": "city", "latitude": 1.0, "longitude": 2.0},
            {"id": "not-an-int", "name": "Broken"},
            {"id": 3, "name": "Also Valid", "type": "city", "latitude": 3.0, "longitude": 4.0}
        ]
        """.utf8)

        let response = try JSONDecoder.api.decode(
            LossyDecodableArray<PlaceDTO>.self, from: payload
        )

        #expect(response.elements.count == 2)
        #expect(response.elements.map(\.name) == ["Valid", "Also Valid"])
    }

    @Test func placeWithoutCoordinatesIsRejected() {
        let dto = PlaceDTO(id: 1, name: "Nowhere", type: "city", latitude: nil, longitude: nil)
        #expect(Place(dto: dto) == nil)
    }

    @Test func placeWithEmptyNameIsRejected() {
        let dto = PlaceDTO(id: 1, name: "", type: "city", latitude: 1, longitude: 2)
        #expect(Place(dto: dto) == nil)
    }

    @Test func unknownTypeMapsToOtherRatherThanFailing() {
        let dto = PlaceDTO(id: 1, name: "Somewhere", type: "galaxy", latitude: 1, longitude: 2)
        #expect(Place(dto: dto)?.kind == .other)
    }

    @Test func identityIncludesKindSoNumericCollisionsStayDistinct() {
        let city = Place.fixture(numericID: 14, kind: .city)
        let hotel = Place.fixture(numericID: 14, kind: .hotel)
        let alias = Place.fixture(numericID: 14, kind: .alias)
        #expect(city.id != hotel.id)
        #expect(city.id != alias.id)
        #expect(hotel.id != alias.id)
    }
}
