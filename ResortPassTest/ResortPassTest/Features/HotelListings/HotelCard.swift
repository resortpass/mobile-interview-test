import SwiftUI
import Kingfisher

struct HotelCard: View {
    let hotel: Hotel
    let currencySymbol: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                HotelArtwork(url: hotel.imageURL)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                if let primaryCategory = hotel.primaryCategory {
                    Text(primaryCategory.uppercased())
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(Color.black.opacity(0.45), in: Capsule())
                        .padding(14)
                        .padding(.top, 16)
                }
            }
            .frame(height: 208)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))

            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(hotel.name)
                        .font(.title3.weight(.semibold))

                    if !hotel.locationSummary.isEmpty {
                        Text(hotel.locationSummary)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                HStack(spacing: 12) {
                    if let rating = hotel.rating {
                        Label(rating.formatted(.number.precision(.fractionLength(1))), systemImage: "star.fill")
                            .foregroundStyle(Color(red: 0.87, green: 0.61, blue: 0.13))
                    }

                    if let reviews = hotel.reviews {
                        Text("\(reviews) reviews")
                            .foregroundStyle(.secondary)
                    }
                }
                .font(.subheadline.weight(.medium))

                if let shortDescription = hotel.shortDescription, !shortDescription.isEmpty {
                    Text(shortDescription)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(3)
                }

                HStack(alignment: .bottom) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(hotel.primaryProductLabel)
                            .font(.headline)

                        if let distanceMiles = hotel.distanceMiles {
                            Text("\(distanceMiles.formatted(.number.precision(.fractionLength(1)))) miles away")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }

                    Spacer()

                    Text(priceText)
                        .font(.title3.weight(.bold))
                        .padding(.trailing, 10)
                        .padding(.vertical, 4)
                }
            }
            .padding(20)
        }
        .background(Color.white.opacity(0.88), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .strokeBorder(Color.black.opacity(0.06), lineWidth: 1)
        }
        .shadow(color: Color.black.opacity(0.05), radius: 18, y: 10)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel)
    }

    private var priceText: String {
        guard let price = hotel.primaryPrice else {
            return "Check rates"
        }

        return currencySymbol + price.formatted(.number.precision(.fractionLength(0...2)))
    }

    private var accessibilityLabel: String {
        var parts = [hotel.name]

        if let rating = hotel.rating {
            parts.append("Rated \(rating.formatted(.number.precision(.fractionLength(1)))) stars")
        }

        parts.append(hotel.primaryProductLabel)
        parts.append(priceText)

        return parts.joined(separator: ", ")
    }
}

private struct HotelArtwork: View {
    let url: URL?

    var body: some View {
        ZStack {
            placeholder

            if let url {
                KFImage(url)
                    .cancelOnDisappear(true)
                    .fade(duration: 0.2)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped()
    }

    private var placeholder: some View {
        LinearGradient(
            colors: [
                Color(red: 0.20, green: 0.44, blue: 0.58),
                Color(red: 0.74, green: 0.83, blue: 0.78)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay {
            Image(systemName: "building.2.crop.circle.fill")
                .font(.system(size: 42))
                .foregroundStyle(.white.opacity(0.92))
        }
    }
}

#Preview {
    HotelCard(
        hotel: Hotel(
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
        ),
        currencySymbol: "$"
    )
        .padding()
        .background(Color(.systemGroupedBackground))
}
