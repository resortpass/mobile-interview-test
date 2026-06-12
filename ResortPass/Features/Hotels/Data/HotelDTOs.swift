import Foundation

// MARK: - Request

/// Body of the `algolia_hotels_v7` POST, per the task brief.
nonisolated struct HotelSearchRequest: Encodable, Sendable {
    struct Location: Encodable, Sendable {
        let latitude: Double
        let longitude: Double
    }

    let location: Location
    let limit: Int
    let offset: Int
}

// MARK: - Response

/// Top-level hotel search payload. Only the fields the app consumes are
/// modeled; unknown keys are ignored by `Codable`.
nonisolated struct HotelSearchResponseDTO: Decodable, Sendable {
    let currency: CurrencyDTO?
    let hotels: LossyArray<HotelDTO>?
}

nonisolated struct CurrencyDTO: Decodable, Sendable {
    let symbol: String?
    let isoCode: String?
}

/// Wire representation of one hotel hit.
///
/// Everything except `name` is optional: the mapping below degrades field by
/// field (no rating → "New", no image → placeholder) rather than dropping data.
nonisolated struct HotelDTO: Decodable, Sendable {
    struct ImageEntry: Decodable, Sendable {
        let picture: Picture?
    }

    struct Picture: Decodable, Sendable {
        let url: String?
        let results: URLContainer?
        let details: URLContainer?
    }

    struct URLContainer: Decodable, Sendable {
        let url: String?
    }

    struct Product: Decodable, Sendable {
        let name: String?
        let price: Double?
        let availability: String?
    }

    struct Vibes: Decodable, Sendable {
        let primary: String?
        let secondary: String?
    }

    let id: Int?
    let objectID: String?
    let name: String?
    let rating: Double?
    let avgRating: Double?
    let reviews: Int?
    let hotelStar: Int?
    let cityName: String?
    let stateCode: String?
    let shortDesc: String?
    let desktopImg: String?
    let image: [ImageEntry]?
    let productName: String?
    let products: [Product]?
    let vibes: Vibes?
}

// MARK: - Mapping

nonisolated extension HotelDTO {
    /// Maps to the domain model; `nil` only when the hit is unusable (no name
    /// or no identity at all).
    func toDomain(currencySymbol: String) -> Hotel? {
        guard let name, !name.isEmpty else { return nil }
        guard let id = objectID ?? id.map(String.init) else { return nil }

        return Hotel(
            id: id,
            name: name,
            imageURL: listImageURL,
            rating: normalizedRating,
            reviewCount: reviews ?? 0,
            starCount: hotelStar,
            locationText: [cityName, stateCode].compactMap(\.self).joined(separator: ", "),
            vibe: vibes?.primary,
            shortDescription: shortDesc,
            featuredProductName: productName,
            startingPrice: startingPrice(currencySymbol: currencySymbol)
        )
    }

    /// Prefer the list-sized rendition, then the original, then the legacy
    /// `desktop_img` field.
    private var listImageURL: URL? {
        let first = image?.first?.picture
        let candidates = [first?.results?.url, first?.url, desktopImg]
        return candidates.lazy.compactMap(Self.sanitizedURL).first
    }

    /// Some payloads wrap URLs in angle brackets ("<https://…>"); strip them
    /// before parsing.
    private static func sanitizedURL(_ string: String?) -> URL? {
        guard let string else { return nil }
        let trimmed = string.trimmingCharacters(in: CharacterSet(charactersIn: "<> "))
        guard !trimmed.isEmpty else { return nil }
        return URL(string: trimmed)
    }

    /// `rating` with `avg_rating` as fallback; zero means "no reviews yet" and
    /// is normalized to `nil`.
    private var normalizedRating: Double? {
        let value = rating ?? avgRating
        guard let value, value > 0 else { return nil }
        return value
    }

    /// Cheapest bookable product. Falls back to any priced product so the card
    /// still shows indicative pricing when availability data is missing.
    private func startingPrice(currencySymbol: String) -> Money? {
        let priced = (products ?? []).compactMap { product -> Double? in
            guard let price = product.price, price > 0 else { return nil }
            return price
        }
        let available = (products ?? []).compactMap { product -> Double? in
            guard product.availability == "available",
                  let price = product.price, price > 0 else { return nil }
            return price
        }
        guard let amount = available.min() ?? priced.min() else { return nil }
        return Money(amount: amount, currencySymbol: currencySymbol)
    }
}
