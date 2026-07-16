import Foundation

/// Hotel-search result containing only fields used by the app.
public struct Hotel: Equatable, Hashable, Identifiable, Sendable {
    public let id: Int
    public let name: String
    public let cityName: String
    public let stateCode: String
    public let images: [URL]
    /// `nil` when the hotel has no usable rating — distinct from a genuine low score.
    public let averageRating: Double?
    public let reviews: Int
    public let products: [Product]

    public init(
        id: Int,
        name: String,
        cityName: String,
        stateCode: String,
        images: [URL],
        averageRating: Double?,
        reviews: Int,
        products: [Product],
    ) {
        self.id = id
        self.name = name
        self.cityName = cityName
        self.stateCode = stateCode
        self.images = images
        self.averageRating = averageRating
        self.reviews = reviews
        self.products = products
    }
}
