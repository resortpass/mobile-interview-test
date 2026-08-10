//
//  PlaceModel.swift
//  StorageSwiftData
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import Models
#if canImport(SwiftData)
import SwiftData

/// A place as SwiftData stores it, mapped to and from `Place`. Referenced by both its
/// hotel listing and recent searches, so it outlives either of them.
@available(iOS 17, macOS 14, *)
@Model
final class PlaceModel {

    @Attribute(.unique) var id: Int
    var name: String
    var latitude: Double
    var longitude: Double
    var type: String?
    var stateCode: String?
    var countryCode: String?
    var cityName: String?
    var url: String?

    /// Set once hotels have been fetched for this place.
    var total: Int?
    var currencySymbol: String?
    var currencyISO: String?

    @Relationship(deleteRule: .cascade, inverse: \PlaceHotelModel.place)
    var listing: [PlaceHotelModel] = []

    init(domain place: Place) {
        id = place.id
        name = place.name
        latitude = place.latitude
        longitude = place.longitude
        type = place.type
        stateCode = place.stateCode
        countryCode = place.countryCode
        cityName = place.cityName
        url = place.url
    }

    func update(from place: Place) {
        name = place.name
        latitude = place.latitude
        longitude = place.longitude
        type = place.type
        stateCode = place.stateCode
        countryCode = place.countryCode
        cityName = place.cityName
        url = place.url
    }

    var domain: Place {
        Place(
            id: id,
            name: name,
            latitude: latitude,
            longitude: longitude,
            type: type,
            stateCode: stateCode,
            countryCode: countryCode,
            cityName: cityName,
            url: url
        )
    }
}

@available(iOS 17, macOS 14, *)
extension PlaceModel: DomainRecord {}

#endif
