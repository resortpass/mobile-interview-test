//
//  PlaceHotel.swift
//  Models
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation

/// One hotel in one place's listing, with how far it is from that place. Both sides are
/// required: without either, the distance means nothing and the pairing should not exist.
public struct PlaceHotel: Codable, Sendable, Equatable, Identifiable {

    public struct ID: Hashable, Sendable, Codable {

        public let placeID: Int
        public let hotelID: Int
    }

    public let place: Place
    public let hotel: Hotel
    public let distance: Distance?

    /// The pairing, not the hotel: the same hotel is listed under many places.
    public var id: ID {
        ID(placeID: place.id, hotelID: hotel.id)
    }

    public init(place: Place, hotel: Hotel, distance: Distance? = nil) {
        self.place = place
        self.hotel = hotel
        self.distance = distance
    }
}
