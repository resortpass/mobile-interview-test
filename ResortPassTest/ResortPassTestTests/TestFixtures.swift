import Foundation
@testable import ResortPassTest

let samplePlace = Place(
    id: 236,
    name: "Newport Beach, California",
    type: "city",
    detailedType: "city",
    url: nil,
    parentID: nil,
    parentType: nil,
    stateCode: "CA",
    countryCode: "US",
    cityName: "Newport Beach",
    latitude: 33.6189,
    longitude: -117.9298,
    distanceSearchOnly: false,
    indexName: nil,
    objectID: nil,
    queryID: nil
)

let sampleHotel = Hotel(
    id: 1990,
    name: "TWA Hotel",
    cityName: "New York",
    state: "New York",
    country: "United States of America",
    rating: 4.1,
    reviews: 164,
    hotelStar: 4,
    shortDescription: "Stylish airport hotel with a rooftop pool.",
    desktopImage: "https://assets-staging.resortpass.dev/uploads/image/picture/35445/TWA_pool7.jpg",
    distanceMiles: 8.0,
    productName: "Pool Pass 9pm-10:45pm",
    productCategories: ["Pool"],
    products: [
        HotelProduct(
            id: 3227029,
            name: "Day Pass",
            price: 50,
            productTypeName: "Day Pass",
            productCategories: ["Pool"],
            showCurrency: false,
            productImages: nil
        )
    ]
)

let sampleHotelResponse = HotelSearchResponse(
    total: 1,
    pages: 1,
    page: 0,
    hotels: [sampleHotel],
    currency: HotelCurrency(symbol: "$", name: "United States Dollar", isoCode: "USD")
)

let emptyHotelResponse = HotelSearchResponse(
    total: 0,
    pages: 0,
    page: 0,
    hotels: [],
    currency: nil
)
