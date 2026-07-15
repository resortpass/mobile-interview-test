import Foundation

struct Hotel: Identifiable, Hashable {
    // The API's Algolia object id, "hotelID:productID". The numeric hotel
    // id alone isn't unique within a page — the same hotel can be listed
    // under different products.
    let id: String
    let name: String
    let location: String
    let rating: Double
    let reviewCount: Int
    let imageURL: URL?
    let priceInfo: PriceInfo?

    struct PriceInfo: Hashable {
        let productTypeName: String?
        let amount: Decimal
        let currencyCode: String
    }
}
