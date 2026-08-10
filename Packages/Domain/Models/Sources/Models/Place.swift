//
//  Place.swift
//  Models
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

/// A place from `/api/search/places/autocomplete`.
/// Snake-case keys (`state_code`, `city_name`) are mapped by `.convertFromSnakeCase`.
public struct Place: Codable, Sendable, Equatable, Hashable, Identifiable {

    public let id: Int
    public let name: String
    public let latitude: Double
    public let longitude: Double

    public let type: String?
    public let stateCode: String?
    public let countryCode: String?
    public let cityName: String?
    public let url: String?

    public init(
        id: Int,
        name: String,
        latitude: Double,
        longitude: Double,
        type: String? = nil,
        stateCode: String? = nil,
        countryCode: String? = nil,
        cityName: String? = nil,
        url: String? = nil
    ) {
        self.id = id
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.type = type
        self.stateCode = stateCode
        self.countryCode = countryCode
        self.cityName = cityName
        self.url = url
    }
}
