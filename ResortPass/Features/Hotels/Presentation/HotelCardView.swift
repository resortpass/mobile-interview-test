import SwiftUI

/// One hotel listing card: photo, name, rating, location, and the featured
/// day-pass product with its starting price.
struct HotelCardView: View {
    let hotel: Hotel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            photo
            details
        }
        .background(Color.rpSurface)
        .clipShape(RoundedRectangle(cornerRadius: RPRadius.card))
        .shadow(color: .black.opacity(0.07), radius: 8, y: 2)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }

    // MARK: Photo

    private var photo: some View {
        RemoteImage(url: hotel.imageURL)
            .aspectRatio(16 / 10, contentMode: .fit)
            .clipped()
            .overlay(alignment: .topLeading) {
                if let vibe = hotel.vibe {
                    Text(vibe)
                        .font(.rpCaption.weight(.semibold))
                        .foregroundStyle(Color.rpOnBrand)
                        .padding(.horizontal, RPSpacing.xs)
                        .padding(.vertical, RPSpacing.xxs)
                        .background(Color.rpBrand, in: RoundedRectangle(cornerRadius: RPRadius.chip))
                        .padding(RPSpacing.sm)
                }
            }
    }

    // MARK: Details

    private var details: some View {
        VStack(alignment: .leading, spacing: RPSpacing.xs) {
            HStack(alignment: .firstTextBaseline, spacing: RPSpacing.xs) {
                Text(hotel.name)
                    .font(.rpCardTitle)
                    .foregroundStyle(Color.rpTextPrimary)
                    .lineLimit(2)
                Spacer(minLength: 0)
                ratingBadge
            }

            if !locationLine.isEmpty {
                Text(locationLine)
                    .font(.rpCaption)
                    .foregroundStyle(Color.rpTextSecondary)
            }

            if let description = hotel.shortDescription, !description.isEmpty {
                Text(description)
                    .font(.rpSubheadline)
                    .foregroundStyle(Color.rpTextSecondary)
                    .lineLimit(2)
            }

            Divider()
                .padding(.vertical, RPSpacing.xxs)

            priceRow
        }
        .padding(RPSpacing.md)
    }

    private var ratingBadge: some View {
        HStack(spacing: RPSpacing.xxs) {
            Image(systemName: "star.fill")
                .font(.rpCaption)
                .foregroundStyle(Color.rpRating)
            if let rating = hotel.rating {
                Text(rating.formatted(.number.precision(.fractionLength(1))))
                    .font(.rpCaption.weight(.semibold))
                    .foregroundStyle(Color.rpTextPrimary)
                Text("(\(hotel.reviewCount))")
                    .font(.rpCaption)
                    .foregroundStyle(Color.rpTextSecondary)
            } else {
                Text("New")
                    .font(.rpCaption.weight(.semibold))
                    .foregroundStyle(Color.rpTextSecondary)
            }
        }
    }

    private var priceRow: some View {
        HStack(alignment: .firstTextBaseline, spacing: RPSpacing.sm) {
            Text(hotel.featuredProductName ?? "Day passes")
                .font(.rpSubheadline.weight(.medium))
                .foregroundStyle(Color.rpTextPrimary)
                .lineLimit(1)

            Spacer(minLength: 0)

            if let price = hotel.startingPrice {
                // "From" + amount reads as one phrase but the amount carries
                // the visual weight.
                (Text("From ").font(.rpCaption).foregroundColor(.rpTextSecondary)
                    + Text(price.formatted).font(.rpPrice).foregroundColor(.rpBrand))
                    .lineLimit(1)
            } else {
                Text("See details")
                    .font(.rpCaption)
                    .foregroundStyle(Color.rpTextSecondary)
            }
        }
    }

    // MARK: Helpers

    private var locationLine: String {
        var parts: [String] = []
        if !hotel.locationText.isEmpty {
            parts.append(hotel.locationText)
        }
        if let stars = hotel.starCount, stars > 0 {
            parts.append("\(stars)-star hotel")
        }
        return parts.joined(separator: " \u{00B7} ")
    }

    /// Single VoiceOver phrase covering everything sighted users see at a glance.
    private var accessibilitySummary: String {
        var parts = [hotel.name]
        if let rating = hotel.rating {
            parts.append("rated \(rating.formatted(.number.precision(.fractionLength(1)))) out of 5 from \(hotel.reviewCount) reviews")
        } else {
            parts.append("no reviews yet")
        }
        if !locationLine.isEmpty {
            parts.append(locationLine)
        }
        if let product = hotel.featuredProductName {
            parts.append(product)
        }
        if let price = hotel.startingPrice {
            parts.append("from \(price.formatted)")
        }
        return parts.joined(separator: ", ")
    }
}
