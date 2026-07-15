import SwiftUI

struct HotelCard: View {
    let hotel: Hotel

    @Environment(FavoritesStore.self) private var favorites

    private var isFavorite: Bool { favorites.isFavorite(hotel.id) }

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: RPSpacing.s) {
            image
            details
        }
        .accessibilityElement(children: .contain)
    }

    // MARK: Image

    private var image: some View {
        CachedAsyncImage(url: hotel.imageURL) { phase in
            switch phase {
            case .success(let image):
                image.resizable().scaledToFill()
            case .empty, .failure:
                imagePlaceholder
            @unknown default:
                imagePlaceholder
            }
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(3 / 2, contentMode: .fit)
        .clipShape(RoundedRectangle(cornerRadius: RPRadius.image))
        .rpImageShadow()
        .overlay(alignment: .topTrailing) { favoriteButton }
        .accessibilityHidden(true)
    }

    private var imagePlaceholder: some View {
        ZStack {
            RPColor.surface
            Image(systemName: "photo")
                .font(.largeTitle)
                .foregroundStyle(RPColor.textSecondary)
        }
    }

    private var favoriteButton: some View {
        Button {
            favorites.toggleFavorite(hotel.id)
        } label: {
            // Fill and border drawn separately: default is translucent
            // navy with a white border. Selected is the solid red fill
            // alone — overlaying the stroke glyph in red too doubles the
            // antialiased edge coverage and reads as a faint darker rim.
            Image(systemName: "heart.fill")
                .font(.title3)
                .foregroundStyle(isFavorite ? RPColor.heartSelected : RPColor.heartFill)
                .overlay {
                    if !isFavorite {
                        Image(systemName: "heart")
                            .font(.title3)
                            .foregroundStyle(.white)
                    }
                }
                .shadow(color: .black.opacity(0.35), radius: 3)
                // The heart must snap between states: without this, ambient
                // transactions (List updates, button effects) crossfade the
                // color change even though no animation is declared here.
                .animation(nil, value: isFavorite)
                .padding(RPSpacing.m)
        }
        .accessibilityLabel(isFavorite ? "Remove from favorites" : "Add to favorites")
    }

    // MARK: Details

    private var details: some View {
        VStack(alignment: .leading, spacing: RPSpacing.xs) {
            Text(hotel.name)
                .font(RPTypography.hotelCardTitle)
                .foregroundStyle(RPColor.textPrimary)
                .lineLimit(2)

            metadataRow

            if let priceText {
                Text(priceText)
                    .font(RPTypography.hotelPrice)
                    .foregroundStyle(RPColor.textPrimary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilitySummary)
    }

    // Rating and location don't fit side by side at accessibility sizes,
    // so they stack and the divider goes away.
    private var metadataRow: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: RPSpacing.xs))
            : AnyLayout(HStackLayout(spacing: RPSpacing.xs))

        return layout {
            if hotel.rating > 0 {
                HStack(spacing: RPSpacing.xs) {
                    RatingStars(rating: hotel.rating)
                    Text(ratingText)
                        .font(RPTypography.hotelRating)
                        .foregroundStyle(RPColor.textPrimary)
                }
            }
            if !dynamicTypeSize.isAccessibilitySize,
               hotel.rating > 0, !hotel.location.isEmpty {
                // A shape rather than Text("|") so the divider isn't
                // measured or read as text.
                Rectangle()
                    .fill(RPColor.textDisabled)
                    .frame(width: 1, height: 12)
            }
            if !hotel.location.isEmpty {
                Text(hotel.location)
                    .font(RPTypography.hotelLocation)
                    .foregroundStyle(RPColor.textPrimary)
                    .lineLimit(1)
            }
        }
    }

    private var ratingText: String {
        let rating = hotel.rating.formatted(.number.precision(.fractionLength(1)))
        return hotel.reviewCount > 0 ? "\(rating) (\(hotel.reviewCount))" : rating
    }

    private var priceText: String? {
        guard let price = hotel.priceInfo else { return nil }
        let amount = price.amount.formatted(
            .currency(code: price.currencyCode).precision(.fractionLength(0...2))
        )
        if let type = price.productTypeName, !type.isEmpty {
            return "\(type) from \(amount)"
        }
        return "From \(amount)"
    }

    private var accessibilitySummary: String {
        var parts = [hotel.name]
        if hotel.rating > 0 {
            var rating = "Rated \(hotel.rating.formatted(.number.precision(.fractionLength(1)))) out of 5"
            if hotel.reviewCount > 0 {
                rating += " from \(hotel.reviewCount) reviews"
            }
            parts.append(rating)
        }
        if !hotel.location.isEmpty {
            parts.append(hotel.location)
        }
        if let priceText {
            parts.append(priceText)
        }
        return parts.joined(separator: ", ")
    }
}

#Preview {
    ScrollView {
        VStack(spacing: RPSpacing.xl) {
            HotelCard(hotel: Hotel(
                id: "92:3235512",
                name: "The Savoy Hotel & Beach Club",
                location: "Miami, FL",
                rating: 4.5,
                reviewCount: 692,
                imageURL: nil,
                priceInfo: .init(productTypeName: "Day Pass", amount: 30, currencyCode: "USD")
            ))
            HotelCard(hotel: Hotel(
                id: "93:1",
                name: "Mystery Hotel With No Extras",
                location: "",
                rating: 0,
                reviewCount: 0,
                imageURL: nil,
                priceInfo: nil
            ))
        }
        .padding(RPSpacing.l)
    }
    .environment(FavoritesStore())
}
