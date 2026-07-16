/// A purchasable product offered by a hotel.
public struct Product: Equatable, Hashable, Sendable {
    public let name: String
    public let price: Double
    public let isAvailable: Bool
    public let currencyCode: String

    public init(
        name: String,
        price: Double,
        isAvailable: Bool,
        currencyCode: String,
    ) {
        self.name = name
        self.price = price
        self.isAvailable = isAvailable
        self.currencyCode = currencyCode
    }
}
