//
//  HotelModel.swift
//  StorageSwiftData
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import Models
#if canImport(SwiftData)
import SwiftData

/// A hotel as SwiftData stores it, mapped to and from `Hotel`.
@available(iOS 17, macOS 14, *)
@Model
final class HotelModel {

    @Attribute(.unique) var id: Int
    var name: String
    var rating: Double?
    var reviews: Int?
    var hotelStar: Int?
    var desktopImg: String?
    var cityName: String?
    var stateCode: String?
    var countryCode: String?

    @Relationship(deleteRule: .cascade, inverse: \ProductModel.hotel)
    var products: [ProductModel] = []

    /// Dropping a hotel drops the rows placing it in a listing; the places survive.
    @Relationship(deleteRule: .cascade, inverse: \PlaceHotelModel.hotel)
    var listings: [PlaceHotelModel] = []

    init(domain hotel: Hotel) {
        id = hotel.id
        name = hotel.name
        update(from: hotel)
    }

    func update(from hotel: Hotel) {
        name = hotel.name
        rating = hotel.rating
        reviews = hotel.reviews
        hotelStar = hotel.hotelStar
        desktopImg = hotel.desktopImg
        cityName = hotel.cityName
        stateCode = hotel.stateCode
        countryCode = hotel.countryCode
    }

    var domain: Hotel {
        Hotel(
            id: id,
            name: name,
            rating: rating,
            reviews: reviews,
            hotelStar: hotelStar,
            desktopImg: desktopImg,
            cityName: cityName,
            stateCode: stateCode,
            countryCode: countryCode,
            products: products.sorted { $0.position < $1.position }.map(\.domain)
        )
    }
}

@available(iOS 17, macOS 14, *)
extension HotelModel: DomainRecord {}

#endif
