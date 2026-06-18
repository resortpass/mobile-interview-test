import Foundation

struct Place: Identifiable, Equatable, Decodable, Hashable {
    let id: Int
    let name: String
    let type: String?
    let detailedType: String?
    let stateCode: String?
    let countryCode: String?
    let cityName: String?
    let latitude: Double
    let longitude: Double

    enum CodingKeys: String, CodingKey {
        case id, name, type
        case detailedType = "detailed_type"
        case stateCode = "state_code"
        case countryCode = "country_code"
        case cityName = "city_name"
        case latitude, longitude
    }
}
