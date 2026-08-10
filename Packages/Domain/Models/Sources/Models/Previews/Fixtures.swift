//
//  Fixtures.swift
//  Models
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

#if DEBUG
import Foundation

/// Sample data for previews and tests.
///
/// It lives inside `Models`, behind `#if DEBUG`, because that is the only arrangement that keeps it
/// out of the shipped app. A separate fixtures *module* does not: the linker pulls in the whole
/// library, and its strings survive dead-stripping — verified by grepping a release build, which
/// found "Eden Roc" in the binary. Code that is never *compiled* cannot leak. It also ships no
/// resources: a resource bundle is copied whether or not anything reads it, so preview imagery is
/// drawn at runtime rather than bundled.
public enum Fixtures {

    public static let miami = Place(
        id: 100,
        name: "Miami, FL",
        latitude: 25.7617,
        longitude: -80.1918,
        type: "city",
        stateCode: "FL",
        countryCode: "US",
        cityName: "Miami"
    )

    public static let miamiBeach = Place(
        id: 200,
        name: "Miami Beach, FL",
        latitude: 25.7907,
        longitude: -80.1300,
        type: "city",
        stateCode: "FL",
        countryCode: "US",
        cityName: "Miami Beach"
    )

    public static let miamiAirportMarriott = Place(
        id: 300,
        name: "Miami Airport Marriott",
        latitude: 25.7959,
        longitude: -80.2870,
        type: "hotel",
        stateCode: "FL",
        countryCode: "US",
        cityName: "Miami"
    )

    public static let places = [miami, miamiAirportMarriott, miamiBeach, newport, saintGeorges]

    public static let newport = Place(
        id: 400,
        name: "Newport Beach, CA",
        latitude: 33.6189,
        longitude: -117.9298,
        type: "city",
        stateCode: "CA",
        countryCode: "US",
        cityName: "Newport Beach"
    )

    public static let saintGeorges = Place(
        id: 919,
        name: "St. George's, Grenada",
        latitude: 12.0561,
        longitude: -61.7486,
        type: "city",
        countryCode: "GD",
        cityName: "St. George's"
    )

    public static let edenRoc = Hotel(
        id: 10,
        name: "Eden Roc Miami Beach",
        rating: 4.7,
        reviews: 542,
        hotelStar: 5,
        desktopImg: "https://images.example.com/eden-roc.jpg",
        cityName: "Miami",
        stateCode: "FL",
        countryCode: "US",
        products: [
            .init(id: 1, name: "Day Pass", price: 75, productTypeName: "Day Pass"),
            .init(id: 2, name: "Cabana", price: 350, productTypeName: "Cabana"),
        ]
    )

    public static let fontainebleau = Hotel(
        id: 11,
        name: "Fontainebleau Miami Beach",
        rating: 4.3,
        reviews: 1284,
        hotelStar: 4,
        desktopImg: "https://images.example.com/fontainebleau.jpg",
        cityName: "Miami Beach",
        stateCode: "FL",
        countryCode: "US",
        products: [.init(id: 3, name: "Day Pass", price: 120, productTypeName: "Day Pass")]
    )

    public static let kimpton = Hotel(
        id: 12,
        name: "Kimpton Surfcomber",
        rating: 4.0,
        reviews: 96,
        hotelStar: 4,
        desktopImg: "https://images.example.com/kimpton.jpg",
        cityName: "Miami Beach",
        stateCode: "FL",
        countryCode: "US",
        products: [.init(id: 4, name: "Pool Pass", price: 45, productTypeName: "Day Pass")]
    )

    /// A hotel with everything optional missing — the row still has to lay out.
    public static let sparse = Hotel(id: 13, name: "The Sparse Inn")

    public static let listing = PlaceHotels(
        place: miami,
        hotels: [
            PlaceHotel(place: miami, hotel: edenRoc, distance: Distance(miles: 4.39, text: "4.4 mi")),
            PlaceHotel(place: miami, hotel: fontainebleau, distance: Distance(miles: 5.1, text: "5.1 mi")),
            PlaceHotel(place: miami, hotel: kimpton, distance: Distance(miles: 6.2, text: "6.2 mi")),
            PlaceHotel(place: miami, hotel: sparse, distance: nil),
        ],
        total: 42,
        currency: Currency(symbol: "$", isoCode: "USD")
    )

    public static let singleHotelListing = PlaceHotels(
        place: miami,
        hotels: [PlaceHotel(place: miami, hotel: edenRoc, distance: Distance(miles: 4.39, text: "4.4 mi"))],
        total: 1,
        currency: Currency(symbol: "$", isoCode: "USD")
    )

    public static let emptyListing = PlaceHotels(
        place: miami,
        hotels: [],
        total: 0,
        currency: Currency(symbol: "$", isoCode: "USD")
    )
}

#endif
