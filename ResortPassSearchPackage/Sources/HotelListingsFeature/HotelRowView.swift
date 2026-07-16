import DesignSystem
import Foundation
import Models
import NukeUI
import SwiftUI

struct HotelRowView: View {
    let hotel: Hotel

    private var reviewCountLabel: String {
        hotel.reviews == 1 ? "1 review" : "\(hotel.reviews.formatted()) reviews"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            LazyImage(
                url: hotel.images.first,
                transaction: Transaction(animation: .easeIn(duration: 0.2)),
            ) { state in
                if let image = state.image {
                    image
                        .resizable()
                        .scaledToFill()
                } else {
                    ZStack {
                        Color.resortPass.fillSubtle

                        Image(systemName: "building.2")
                            .font(.largeTitle)
                            .foregroundStyle(.resortPass.textTertiary)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 180)
            .clipped()
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: .zero) {
                Text(hotel.name)
                    .typeStyle(.headline)
                    .foregroundStyle(.resortPass.textPrimary)

                HStack(alignment: .center, spacing: Spacing.xs) {
                    if let rating = hotel.averageRating {
                        StarRatingView(rating: rating)
                            .font(.caption)
                            .foregroundStyle(.resortPass.rating)

                        Text(rating.formatted(.number.precision(.fractionLength(1))))
                            .accessibilityHidden(true)

                        Text("(\(hotel.reviews.formatted()))")
                            .typeStyle(.footnote)
                            .accessibilityLabel(reviewCountLabel)

                        Text("|")
                            .accessibilityHidden(true)
                    }

                    Text("\(hotel.cityName), \(hotel.stateCode)")
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                .typeStyle(.footnote)
                .foregroundStyle(.resortPass.textSecondary)
            }
            .padding(.horizontal, Padding.md)
            // Combine hotel metadata into one VoiceOver stop; keep product buttons separate.
            .accessibilityElement(children: .combine)

            if !hotel.products.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(alignment: .top, spacing: Spacing.sm) {
                        ForEach(hotel.products.indices, id: \.self) { index in
                            HotelProductButton(product: hotel.products[index])
                        }
                    }
                    .padding(.horizontal, Padding.md)
                }
            }
        }
        .padding(.bottom, Padding.md)
        .background(.resortPass.surface)
        .clipShape(RoundedRectangle(cornerRadius: CornerRadius.sm))
        .overlay {
            RoundedRectangle(cornerRadius: CornerRadius.sm)
                .stroke(.resortPass.border, lineWidth: 1)
        }
        .accessibilityElement(children: .contain)
    }
}

#Preview("Remote Image") {
    HotelRowView(
        hotel: Hotel(
            id: 1,
            name: "The Fontainebleau",
            cityName: "Miami Beach",
            stateCode: "FL",
            images: [
                URL(
                    string: "https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&w=1200&q=80",
                ),
            ].compactMap(\.self),
            averageRating: 4.5,
            reviews: 1200,
            products: [
                Product(name: "Day Pass", price: 25, isAvailable: true, currencyCode: "USD"),
                Product(name: "Cabana", price: 100, isAvailable: false, currencyCode: "USD"),
                Product(name: "Daybed", price: 150, isAvailable: true, currencyCode: "USD"),
            ],
        ),
    )
    .padding(Padding.md)
}

#Preview("Placeholder") {
    HotelRowView(
        hotel: Hotel(
            id: 1,
            name: "The Fontainebleau",
            cityName: "Miami Beach",
            stateCode: "FL",
            images: [],
            averageRating: 4.5,
            reviews: 1200,
            products: [],
        ),
    )
    .padding(Padding.md)
}

#Preview("Unrated") {
    HotelRowView(
        hotel: Hotel(
            id: 2,
            name: "The Fontainebleau",
            cityName: "Miami Beach",
            stateCode: "FL",
            images: [],
            averageRating: nil,
            reviews: 0,
            products: [],
        ),
    )
    .padding(Padding.md)
}
