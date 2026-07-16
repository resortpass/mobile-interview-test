import DesignSystem
import Foundation
import Models
import SwiftUI

struct HotelProductButton: View {
    let product: Product

    static func formattedPrice(
        _ price: Double,
        currencyCode: String,
        locale: Locale = .current,
    ) -> String {
        let fractionLength = price.rounded(.towardZero) == price ? 0 : 2

        return price.formatted(
            .currency(code: currencyCode)
                .precision(.fractionLength(fractionLength))
                .locale(locale),
        )
    }

    var body: some View {
        Button(
            action: {},
            label: {
                VStack(alignment: .leading, spacing: 0) {
                    Text(product.name)
                        .typeStyle(.footnote.weight(.semibold))

                    Text("From \(Self.formattedPrice(product.price, currencyCode: product.currencyCode))")
                        .typeStyle(.caption)
                }
                .multilineTextAlignment(.leading)
                .padding(.horizontal, Padding.sm)
                .padding(.vertical, Padding.xs)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            },
        )
        .buttonStyle(.plain)
        .foregroundStyle(.resortPass.textOnBrand)
        .background(
            .resortPass.brandPrimary,
            in: RoundedRectangle(cornerRadius: CornerRadius.xs),
        )
        .disabled(!product.isAvailable)
        .opacity(product.isAvailable ? 1 : 0.45)
    }
}

#Preview {
    HStack(spacing: Spacing.sm) {
        HotelProductButton(
            product: Product(name: "Day Pass", price: 25, isAvailable: true, currencyCode: "USD"),
        )
        HotelProductButton(
            product: Product(name: "Daybed", price: 150.5, isAvailable: false, currencyCode: "USD"),
        )
    }
    .padding(Padding.md)
}
