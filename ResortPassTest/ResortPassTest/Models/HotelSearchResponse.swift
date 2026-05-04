import Foundation

struct HotelSearchResponse: Codable, Equatable {
    let total: Int?
    let pages: Int?
    let page: Int?
    let hotels: [Hotel]
    let currency: HotelCurrency?

    enum CodingKeys: String, CodingKey {
        case total
        case pages
        case page
        case hotels
        case currency
    }
}

struct HotelCurrency: Codable, Equatable {
    let symbol: String?
    let name: String?
    let isoCode: String?

    enum CodingKeys: String, CodingKey {
        case symbol
        case name
        case isoCode = "iso_code"
    }
}
