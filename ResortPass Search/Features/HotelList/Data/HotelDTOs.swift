import Foundation

// Only the fields the app renders are declared; everything except the
// payload shape itself is optional, so partial data costs a row rather
// than the screen.
nonisolated struct HotelsResponseDTO: Decodable {
    let currency: CurrencyDTO?
    let hotels: LossyDecodableArray<HotelDTO>

    struct CurrencyDTO: Decodable {
        let isoCode: String?
        let symbol: String?
    }
}

nonisolated struct HotelDTO: Decodable {
    let id: Int
    let objectID: String?
    let name: String?
    let cityName: String?
    let stateCode: String?
    let rating: Double?
    let reviews: Int?
    let image: [ImageEntryDTO]?
    let desktopImg: String?
    let products: LossyDecodableArray<ProductDTO>?

    struct ImageEntryDTO: Decodable {
        let picture: PictureDTO?

        struct PictureDTO: Decodable {
            let url: String?
            let results: VariantDTO?
            let details: VariantDTO?

            struct VariantDTO: Decodable {
                let url: String?
            }
        }
    }

    struct ProductDTO: Decodable {
        let name: String?
        let price: Decimal?
        let productTypeName: String?
    }
}

extension Hotel {
    init?(dto: HotelDTO, currencyCode: String) {
        guard let name = dto.name, !name.isEmpty else { return nil }

        self.init(
            id: dto.objectID ?? String(dto.id),
            name: name,
            location: [dto.cityName, dto.stateCode]
                .compactMap { $0?.isEmpty == false ? $0 : nil }
                .joined(separator: ", "),
            rating: dto.rating ?? 0,
            reviewCount: dto.reviews ?? 0,
            imageURL: Self.listImageURL(from: dto),
            priceInfo: Self.cheapestProduct(in: dto, currencyCode: currencyCode)
        )
    }

    // Prefers the full-resolution original: the sized variants (478px and
    // 560px) come out soft on a full-width card at 3×, and ImageLoader
    // downsamples at decode anyway.
    private static func listImageURL(from dto: HotelDTO) -> URL? {
        let picture = dto.image?.first?.picture
        let candidates = [
            picture?.url,
            dto.desktopImg,
            picture?.details?.url,
            picture?.results?.url,
        ]
        for candidate in candidates {
            if let url = sanitizedURL(from: candidate) {
                return url
            }
        }
        return nil
    }

    // Some payload URLs arrive wrapped in angle brackets ("<https://…>"),
    // and the API mixes absolute and relative forms.
    private static func sanitizedURL(from raw: String?) -> URL? {
        guard let raw else { return nil }
        let trimmed = raw
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .trimmingCharacters(in: CharacterSet(charactersIn: "<>"))
        guard let url = URL(string: trimmed), url.scheme != nil else { return nil }
        return url
    }

    private static func cheapestProduct(
        in dto: HotelDTO,
        currencyCode: String
    ) -> PriceInfo? {
        let priced = (dto.products?.elements ?? [])
            .compactMap { product -> (HotelDTO.ProductDTO, Decimal)? in
                guard let price = product.price, price > 0 else { return nil }
                return (product, price)
            }
        guard let (product, amount) = priced.min(by: { $0.1 < $1.1 }) else {
            return nil
        }
        return PriceInfo(
            productTypeName: product.productTypeName ?? product.name,
            amount: amount,
            currencyCode: currencyCode
        )
    }
}
