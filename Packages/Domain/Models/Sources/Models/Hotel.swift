//
//  Hotel.swift
//  Models
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

/// A hotel from `/api/search/algolia_hotels_v7`.
/// Snake-case keys (`desktop_img`, `hotel_star`) are mapped by `.convertFromSnakeCase`.
public struct Hotel: Codable, Sendable, Equatable, Identifiable {

    /// Required.
    public let id: Int
    public let name: String

    /// Optional display fields.
    public let rating: Double?
    public let reviews: Int?
    public let hotelStar: Int?
    public let desktopImg: String?
    public let cityName: String?
    public let stateCode: String?
    public let countryCode: String?

    public var products: [Product]

    public init(
        id: Int,
        name: String,
        rating: Double? = nil,
        reviews: Int? = nil,
        hotelStar: Int? = nil,
        desktopImg: String? = nil,
        cityName: String? = nil,
        stateCode: String? = nil,
        countryCode: String? = nil,
        products: [Product] = []
    ) {
        self.id = id
        self.name = name
        self.rating = rating
        self.reviews = reviews
        self.hotelStar = hotelStar
        self.desktopImg = desktopImg
        self.cityName = cityName
        self.stateCode = stateCode
        self.countryCode = countryCode
        self.products = products
    }

    /// A bookable day-pass product (`products[]`). `product_type_name` mapped from snake_case.
    public struct Product: Codable, Sendable, Equatable, Identifiable {

        public let id: Int
        public let name: String
        public let price: Double
        public let productTypeName: String?

        public init(
            id: Int,
            name: String,
            price: Double,
            productTypeName: String? = nil
        ) {
            self.id = id
            self.name = name
            self.price = price
            self.productTypeName = productTypeName
        }
    }
}
