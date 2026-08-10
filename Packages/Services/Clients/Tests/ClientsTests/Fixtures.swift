//
//  Fixtures.swift
//  ClientsTests
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import Foundation

/// Shared fixtures. Each malformed element is **named for its fault** and sits at a
/// specific position, so a failing test points straight at it. Keys are the real
/// snake_case (decoded via `.convertFromSnakeCase`).
enum Fixtures {

    /// Autocomplete: bad element at FIRST (wrong id type) and MIDDLE (missing id);
    /// two good ones, incl. the real Grenada item with the String `parent_id`.
    static let placesWithMalformed = Data(#"""
    [
      {"id":"BAD","name":"bad-first-id-wrong-type","latitude":1,"longitude":2},
      {"id":1,"name":"New York, NY","latitude":40.7127,"longitude":-74.0059,"state_code":"NY","country_code":"US"},
      {"name":"bad-middle-missing-id","latitude":3,"longitude":4},
      {"id":919,"name":"St. George's, Grenada","latitude":12.056,"longitude":-61.748,
       "parent_id":"grenada","state_code":"GRD","country_code":"GD","url":""}
    ]
    """#.utf8)

    /// Hotels: bad element in the MIDDLE (missing required id); good ones around it,
    /// with real fields (products/price, desktop_img, hotel_star, reviews).
    static let hotelsPageWithMalformed = Data(#"""
    {
      "total": 2,
      "offset": 0,
      "hits_per_page": 30,
      "currency": { "symbol": "$", "iso_code": "USD" },
      "hotels": [
        { "id": 10, "name": "good-first", "rating": 4.1, "reviews": 164, "hotel_star": 4,
          "distance_miles": 2.5, "distance_text": "2.5 mi",
          "desktop_img": "https://img.example.com/twa.jpg",
          "products": [ { "id": 1, "name": "Day Pass", "price": 50.0, "product_type_name": "Day Pass" } ] },
        { "name": "bad-middle-missing-id" },
        { "id": 12, "name": "good-last", "rating": null,
          "products": [ { "id": 2, "name": "Cabana", "price": 120.0 } ] }
      ]
    }
    """#.utf8)
}
