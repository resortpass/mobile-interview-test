//
//  PlaceHotelModel.swift
//  StorageSwiftData
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import Models
#if canImport(SwiftData)
import SwiftData

/// One hotel's place in one place's listing. Distance is a property of the pairing — it
/// depends on where the search started — so it lives here rather than on the hotel.
/// Both sides nullify: dropping this row keeps the place and the hotel, which other
/// listings may still reference.
@available(iOS 17, macOS 14, *)
@Model
final class PlaceHotelModel {

    /// Artificial: SwiftData does not preserve the order of a to-many relationship, so
    /// the API's ranking is kept explicitly and restored on read.
    var position: Int

    var distanceMiles: Double?
    var distanceText: String?

    var place: PlaceModel
    var hotel: HotelModel

    init(placeHotel: PlaceHotel, position: Int, place: PlaceModel, hotel: HotelModel) {
        self.position = position
        distanceMiles = placeHotel.distance?.miles
        distanceText = placeHotel.distance?.text
        self.place = place
        self.hotel = hotel
    }

    /// The place and the hotel are identity, not data — only the pairing's own fields change.
    func update(from placeHotel: PlaceHotel, position: Int) {
        self.position = position
        distanceMiles = placeHotel.distance?.miles
        distanceText = placeHotel.distance?.text
    }

    var domain: PlaceHotel {
        PlaceHotel(
            place: place.domain,
            hotel: hotel.domain,
            distance: distanceMiles.map { Distance(miles: $0, text: distanceText) }
        )
    }
}

#endif
