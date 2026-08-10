//
//  HotelCard.swift
//  DetailsFeature
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//

import SwiftUI
import DesignSystem
import Models

/// One hotel as the design draws it: a wide photo with a favourite heart, the name below it, and
/// a line of rating, review count and location separated by a rule.
struct HotelCard: View {

    let placeHotel: PlaceHotel
    let currency: Currency

    @State private var isFavorite = false

    private var hotel: Hotel {
        placeHotel.hotel
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.medium) {
            photo
            details
        }
        .padding(.bottom, Spacing.small)
    }

    private var photo: some View {
        RemoteImage(url: hotel.imageURL, aspectRatio: Size.cardImageAspect)
            .clipShape(RoundedRectangle(cornerRadius: Radius.image, style: .continuous))
            /// The photo carries no information the label below does not; announcing it would only
            /// stand between the reader and the hotel's name.
            .accessibilityHidden(true)
            .overlay(alignment: .topTrailing) {
                FavoriteButton(isFavorite: $isFavorite)
                    .padding(Spacing.small)
            }
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: Spacing.small) {
            Text(hotel.name)
                .font(Typography.cardTitle)
                .foregroundStyle(Palette.textPrimary)
                .lineLimit(3)

            /// One line while it fits, stacked once the text outgrows the width. Truncating
            /// instead would cut the review count and the city in half at accessibility sizes.
            ///
            /// No `Spacer` inside the candidates: a spacer compresses to nothing, so `ViewThatFits`
            /// concludes the wide row fits at any width and never reaches for the stacked one. The
            /// leading alignment goes on the result instead.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Spacing.small) {
                    ratingGroup
                    separator
                    locationText
                }

                VStack(alignment: .leading, spacing: Spacing.xSmall) {
                    HStack(spacing: Spacing.small) {
                        ratingGroup
                    }
                    locationText
                }
            }
            .font(Typography.detail)
            .frame(maxWidth: .infinity, alignment: .leading)

            if let price = lowestPrice {
                Text("hotels.card.from \(price)", bundle: .module)
                    .font(Typography.price)
                    .foregroundStyle(Palette.textPrimary)
            }
        }
        /// One element rather than five: a reader should hear the hotel, not each fragment of the
        /// line under it. The heart stays separate — it is a control, not a description.
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var ratingGroup: some View {
        if let rating = hotel.rating {
            RatingStars(rating: rating)

            Text(rating.formatted(.number.precision(.fractionLength(1))))
                .foregroundStyle(Palette.textPrimary)

            if let reviews = hotel.reviews {
                Text("hotels.card.reviews \(reviews.formatted(.number))", bundle: .module)
                    .foregroundStyle(Palette.textPrimary)
            }
        }
    }

    @ViewBuilder private var separator: some View {
        if hotel.rating != nil, location != nil {
            Text(verbatim: "|")
                .foregroundStyle(Palette.separator)
        }
    }

    @ViewBuilder private var locationText: some View {
        if let location {
            Text(location)
                .foregroundStyle(Palette.textPrimary)
        }
    }

    /// The cheapest day pass, formatted for the reader's locale. One interpolation, so the
    /// localised key stays `hotels.card.from %@` rather than growing a placeholder per component.
    private var lowestPrice: String? {
        guard let price = hotel.lowestPrice else {
            return nil
        }
        return currency.format(price)
    }

    private var location: String? {
        let parts = [hotel.cityName, hotel.stateCode].compactMap { $0 }.filter { !$0.isEmpty }
        return parts.isEmpty ? nil : parts.joined(separator: ", ")
    }
}

private extension Hotel {

    /// The API sends `""` for a missing image, which is not a URL.
    var imageURL: URL? {
        guard let desktopImg, !desktopImg.isEmpty else {
            return nil
        }
        return URL(string: desktopImg)
    }

    /// The cheapest day pass — what the card leads with. Derived here rather than on the model,
    /// because it is a fact about how this screen presents a hotel, not about the hotel.
    var lowestPrice: Double? {
        products.map(\.price).min()
    }
}

#if DEBUG
/// The card on its own, including the shapes that break it: no photo, no rating, no price, and a
/// name long enough to wrap.
struct HotelCard_Previews: PreviewProvider {

    static var previews: some View {
        card(Fixtures.listing.hotels[0])
            .previewDisplayName("Complete")

        card(PlaceHotel(place: Fixtures.miami, hotel: Fixtures.sparse))
            .previewDisplayName("Nothing optional")

        card(longNamed)
            .previewDisplayName("Long name")

        card(Fixtures.listing.hotels[0])
            .environment(\.sizeCategory, .accessibilityLarge)
            .previewDisplayName("Largest text size")

        card(Fixtures.listing.hotels[0])
            .preferredColorScheme(.dark)
            .previewDisplayName("Dark")
    }

    private static func card(_ placeHotel: PlaceHotel) -> some View {
        HotelCard(placeHotel: placeHotel, currency: Currency(symbol: "$", isoCode: "USD"))
            .padding(Spacing.large)
            .background(Palette.background)
            .environment(\.imageLoader, PreviewImageLoader())
            .previewLayout(.sizeThatFits)
    }

    private static let longNamed = PlaceHotel(
        place: Fixtures.miami,
        hotel: Hotel(
            id: 99,
            name: "The Extraordinarily Long Grand Resort and Spa at Miami Beach",
            rating: 3.5,
            reviews: 12_480,
            desktopImg: "https://images.example.com/long.jpg",
            cityName: "Miami Beach",
            stateCode: "FL",
            products: [.init(id: 1, name: "Day Pass", price: 1250)]
        ),
        distance: Distance(miles: 1.1, text: "1.1 mi")
    )
}

#endif
