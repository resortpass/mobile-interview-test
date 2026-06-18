import Foundation

struct HotelsResponse: Decodable, Equatable {
    let hotels: [Hotel]
    let total: Int
}

struct Hotel: Identifiable, Equatable, Decodable, Hashable {
    let id: Int
    let name: String
    let cityName: String?
    let state: String?
    let country: String?
    let shortDescription: String?
    let rating: Double?
    let reviews: Int?
    let hotelStar: Int?
    let distanceMiles: Double?
    let imageURL: URL?
    let products: [Product]
    let amenities: [Amenity]

    enum CodingKeys: String, CodingKey {
        case id, name
        case cityName = "city_name"
        case state, country
        case shortDescription = "short_desc"
        case rating, reviews
        case hotelStar = "hotel_star"
        case distanceMiles = "distance_miles"
        case desktopImg = "desktop_img"
        case products, amenities
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(Int.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        cityName = try c.decodeIfPresent(String.self, forKey: .cityName)
        state = try c.decodeIfPresent(String.self, forKey: .state)
        country = try c.decodeIfPresent(String.self, forKey: .country)
        shortDescription = try c.decodeIfPresent(String.self, forKey: .shortDescription)
        rating = try c.decodeIfPresent(Double.self, forKey: .rating)
        reviews = try c.decodeIfPresent(Int.self, forKey: .reviews)
        hotelStar = try c.decodeIfPresent(Int.self, forKey: .hotelStar)
        distanceMiles = try c.decodeIfPresent(Double.self, forKey: .distanceMiles)
        if let urlString = try c.decodeIfPresent(String.self, forKey: .desktopImg) {
            imageURL = URL(string: urlString)
        } else {
            imageURL = nil
        }
        products = try c.decodeIfPresent([Product].self, forKey: .products) ?? []
        amenities = try c.decodeIfPresent([Amenity].self, forKey: .amenities) ?? []
    }

    var lowestPrice: Double? {
        products.compactMap { $0.price }.min()
    }
}

struct Product: Decodable, Equatable, Hashable {
    let id: Int
    let name: String
    let price: Double?
    let productTypeName: String?

    enum CodingKeys: String, CodingKey {
        case id, name, price
        case productTypeName = "product_type_name"
    }
}

struct Amenity: Decodable, Equatable, Hashable {
    let name: String
    let description: String?
}
