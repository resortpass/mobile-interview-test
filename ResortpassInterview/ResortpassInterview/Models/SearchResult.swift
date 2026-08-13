import Foundation

struct SearchResult: Equatable, Identifiable {
    let id: Int?
    let name: String?
    let type: String?           // candidate for enum conversion?
    let detailedType: String?
    let url: String?            // candidate to convert to URL?
    let parentId: Int?
    let parentType: String?     // candidate for enum conversion?
    let stateCode: String?      // candidate for enum conversion?
    let countryCode: String?    // candidate for enum conversion?
    let cityName: String?
    let latitude: Double?
    let longitude: Double?
    let distanceSearchOnly: Bool?
    let indexName: String?
    let objectID: String?
    let queryID: String?
}

extension SearchResult: Decodable {
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case type
        case detailedType = "detailed_type"
        case url
        case parentId = "parent_id"
        case parentType = "parent_type"
        case stateCode = "state_code"
        case countryCode = "country_code"
        case cityName = "city_name"
        case latitude
        case longitude
        case distanceSearchOnly = "distance_search_only"
        case indexName
        case objectID
        case queryID
    }
    
    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        id = try values.decodeIfPresent(Int.self, forKey: .id)
        name = try values.decodeIfPresent(String.self, forKey: .name)
        type = try values.decodeIfPresent(String.self, forKey: .type)
        detailedType = try values.decodeIfPresent(String.self, forKey: .detailedType)
        url = try values.decodeIfPresent(String.self, forKey: .url)
        parentId = nil
//        parentId = try values.decodeIfPresent(Int.self, forKey: .parentId)                // TODO: have a conversation with backend about this
        parentType = try values.decodeIfPresent(String.self, forKey: .parentType)
        stateCode = try values.decodeIfPresent(String.self, forKey: .stateCode)
        countryCode = try values.decodeIfPresent(String.self, forKey: .countryCode)
        cityName = try values.decodeIfPresent(String.self, forKey: .cityName)
        latitude = try values.decodeIfPresent(Double.self, forKey: .latitude)               // TODO: more backend conversations - search for "Cam" to reproduce
        longitude = try values.decodeIfPresent(Double.self, forKey: .longitude)
        distanceSearchOnly = try values.decodeIfPresent(Bool.self, forKey: .distanceSearchOnly)
        indexName = try values.decodeIfPresent(String.self, forKey: .indexName)
        objectID = try values.decodeIfPresent(String.self, forKey: .objectID)
        queryID = try values.decodeIfPresent(String.self, forKey: .queryID)
    }
}
