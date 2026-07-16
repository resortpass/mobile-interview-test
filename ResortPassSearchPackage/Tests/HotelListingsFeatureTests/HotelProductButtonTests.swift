import Foundation
@testable import HotelListingsFeature
import Testing

@MainActor
struct HotelProductButtonTests {
    private let locale = Locale(identifier: "en_US")

    @Test
    func wholeDollarUSDPriceOmitsZeroCents() {
        #expect(
            HotelProductButton.formattedPrice(
                25,
                currencyCode: "USD",
                locale: locale,
            ) == "$25",
        )
    }

    @Test
    func fractionalUSDPriceRetainsCents() {
        #expect(
            HotelProductButton.formattedPrice(
                25.5,
                currencyCode: "USD",
                locale: locale,
            ) == "$25.50",
        )
        #expect(
            HotelProductButton.formattedPrice(
                25.25,
                currencyCode: "USD",
                locale: locale,
            ) == "$25.25",
        )
    }

    @Test
    func priceUsesTheSuppliedCurrencyCode() {
        #expect(
            HotelProductButton.formattedPrice(
                25,
                currencyCode: "CAD",
                locale: locale,
            ) == "CA$25",
        )
        #expect(
            HotelProductButton.formattedPrice(
                25,
                currencyCode: "EUR",
                locale: locale,
            ) == "€25",
        )
    }
}
