//
//  PlaceHotels.swift
//  Models
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation

/// A place's hotel listing, in the order the API ranked it.
public struct PlaceHotels: Codable, Sendable, Equatable, Identifiable {

    public let place: Place
    public var hotels: [PlaceHotel]
    public var total: Int
    public var currency: Currency

    public var id: Int {
        place.id
    }

    public var hasMore: Bool {
        hotels.count < total
    }

    /// The offset to ask for when loading the next page.
    public var nextOffset: Int {
        hotels.count
    }

    public init(place: Place, hotels: [PlaceHotel], total: Int, currency: Currency) {
        self.place = place
        self.hotels = hotels
        self.total = total
        self.currency = currency
    }
}
