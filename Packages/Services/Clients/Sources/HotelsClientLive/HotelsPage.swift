//
//  HotelsPage.swift
//  HotelsClientLive
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation
import Models
import ResilientDecoding

/// The shape of one `/api/search/algolia_hotels_v7` response. Internal on purpose: it is
/// decoded, mapped to domain types, and never handed to a caller.
struct HotelsPage: Decodable {

    @Resilient var hotels: [ListedHotel]
    let currency: Currency
    let total: Int
    let offset: Int
    let hitsPerPage: Int

    /// The API sends a hotel's fields flattened alongside how far it is from the search.
    struct ListedHotel: Decodable {

        let hotel: Hotel
        let distance: Distance?

        private enum Keys: String, CodingKey {

            case distanceMiles
            case distanceText
        }

        init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: Keys.self)
            distance = try container.decodeIfPresent(Double.self, forKey: .distanceMiles).map {
                Distance(miles: $0, text: try? container.decodeIfPresent(String.self, forKey: .distanceText))
            }
            hotel = try Hotel(from: decoder)
        }
    }

    /// The listing as the rest of the app sees it. `place` is shared by every entry rather
    /// than rebuilt, so they hold one copy between them.
    func listing(for place: Place) -> PlaceHotels {
        PlaceHotels(
            place: place,
            hotels: hotels.map { PlaceHotel(place: place, hotel: $0.hotel, distance: $0.distance) },
            total: total,
            currency: currency
        )
    }
}
