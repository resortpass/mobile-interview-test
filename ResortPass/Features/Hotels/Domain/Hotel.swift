import Foundation

/// A hotel listing, already shaped for what the app needs to show.
///
/// Mapped from the (much larger) wire payload in the data layer, so the
/// presentation layer never deals with optional soup or API quirks.
nonisolated struct Hotel: Identifiable, Equatable, Sendable {
    /// Algolia object ID ("hotelID:productID") — unique per listing row, even
    /// when the same property appears twice with different featured products.
    let id: String
    let name: String
    let imageURL: URL?
    /// Guest rating on a 0–5 scale; `nil` when the hotel has no reviews yet.
    let rating: Double?
    let reviewCount: Int
    /// Hotel class (e.g. 4-star); independent from the guest rating.
    let starCount: Int?
    /// "City, ST" — best-effort, may be empty.
    let locationText: String
    let vibe: String?
    let shortDescription: String?
    /// The featured product for this listing, e.g. "Pool Pass 9pm-10:45pm".
    let featuredProductName: String?
    /// Cheapest available product — the "from" price shown on the card.
    let startingPrice: Money?
}

/// An amount tied to the currency the API priced it in.
nonisolated struct Money: Equatable, Sendable {
    let amount: Double
    let currencySymbol: String

    /// "$50" or "$49.50" — whole amounts drop the cents for scannability.
    var formatted: String {
        let isWhole = amount.truncatingRemainder(dividingBy: 1) == 0
        let number = amount.formatted(.number.precision(.fractionLength(isWhole ? 0 : 2)))
        return currencySymbol + number
    }
}
