import Foundation

struct Place: Codable, Equatable, Hashable, Identifiable {
    let id: Int
    let name: String
    let type: String
    let detailedType: String?
    let url: String?
    let parentID: Int?
    let parentType: String?
    let stateCode: String?
    let countryCode: String?
    let cityName: String?
    let latitude: Double?
    let longitude: Double?
    let distanceSearchOnly: Bool?
    let indexName: String?
    let objectID: String?
    let queryID: String?

    var hasCoordinates: Bool {
        latitude != nil && longitude != nil
    }

    var locationSummary: String {
        let components = [cityName, stateCode, countryCode]
            .compactMap { $0 }
            .filter { !$0.isEmpty }

        return components.isEmpty ? name : components.joined(separator: ", ")
    }

    var typeLabel: String {
        (detailedType ?? type).replacingOccurrences(of: "_", with: " ").capitalized
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case type
        case detailedType = "detailed_type"
        case url
        case parentID = "parent_id"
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
}
