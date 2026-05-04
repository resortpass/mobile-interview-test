import Foundation

struct Hotel: Codable, Equatable, Identifiable {
    let id: Int
    let name: String
    let cityName: String?
    let state: String?
    let country: String?
    let rating: Double?
    let reviews: Int?
    let hotelStar: Int?
    let shortDescription: String?
    let desktopImage: String?
    let distanceMiles: Double?
    let productName: String?
    let productCategories: [String]?
    let products: [HotelProduct]

    var locationSummary: String {
        [cityName, state, country]
            .compactMap { $0 }
            .filter { !$0.isEmpty }
            .joined(separator: ", ")
    }

    var primaryCategory: String? {
        productCategories?.first
    }

    var primaryPrice: Double? {
        products.first?.price
    }

    var primaryProductLabel: String {
        if let productName, !productName.isEmpty {
            return productName
        }

        if let firstProduct = products.first?.name, !firstProduct.isEmpty {
            return firstProduct
        }

        return "Available products"
    }

    var imageURL: URL? {
        let candidates = [
            desktopImage,
            products.first?.imageURLString
        ]

        for candidate in candidates {
            guard let candidate, let url = URL(string: candidate) else { continue }
            return url
        }

        return nil
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case cityName = "city_name"
        case state
        case country
        case rating
        case reviews
        case hotelStar = "hotel_star"
        case shortDescription = "short_desc"
        case desktopImage = "desktop_img"
        case distanceMiles = "distance_miles"
        case productName = "product_name"
        case productCategories = "product_categories"
        case products
    }
}

struct HotelProduct: Codable, Equatable, Identifiable {
    let id: Int
    let name: String
    let price: Double?
    let productTypeName: String?
    let productCategories: [String]?
    let showCurrency: Bool?
    let productImages: [HotelProductImage]?

    var imageURLString: String? {
        productImages?.first?.picture?.details?.url ?? productImages?.first?.picture?.results?.url ?? productImages?.first?.picture?.url
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case price
        case productTypeName = "product_type_name"
        case productCategories = "product_categories"
        case showCurrency = "show_currency"
        case productImages = "product_images"
    }
}

struct HotelProductImage: Codable, Equatable {
    let picture: HotelPicture?
}

struct HotelPicture: Codable, Equatable {
    let url: String?
    let results: HotelPictureAsset?
    let details: HotelPictureAsset?
}

struct HotelPictureAsset: Codable, Equatable {
    let url: String?
}
