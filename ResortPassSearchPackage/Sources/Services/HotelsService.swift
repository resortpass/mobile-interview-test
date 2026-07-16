import Dependencies
import DependenciesMacros
import Foundation
import Models
import ResortPassSearchAPIClient

@DependencyClient
public struct HotelsService: Sendable {
    public var search: @Sendable (_ latitude: Double, _ longitude: Double) async throws -> [Models.Hotel]
}

extension HotelsService: DependencyKey {
    public static let liveValue = HotelsService(
        search: { latitude, longitude in
            @Dependency(\.apiClient) var apiClient
            let response = try await apiClient.searchHotels(latitude: latitude, longitude: longitude)
            // The response-level currency applies to every product; staging defaults to USD when absent.
            let currencyCode = response.currency?.iso_code ?? "USD"

            return (response.hotels ?? []).map {
                Models.Hotel(apiHotel: $0, currencyCode: currencyCode)
            }
        },
    )

    public static var testValue: HotelsService {
        HotelsService()
    }
}

public extension DependencyValues {
    var hotelsService: HotelsService {
        get { self[HotelsService.self] }
        set { self[HotelsService.self] = newValue }
    }
}

private extension Models.Hotel {
    init(
        apiHotel: ResortPassSearchAPIClient.Hotel,
        currencyCode: String,
    ) {
        self.init(
            id: apiHotel.id,
            name: apiHotel.name,
            cityName: apiHotel.city_name,
            stateCode: apiHotel.state_code,
            // Prefer the API's smaller list-image URL; fall back to the original.
            images: (apiHotel.image ?? [])
                .compactMap(\.picture)
                .compactMap { picture in (picture.results?.url ?? picture.url).flatMap(URL.init(string:)) },
            // Use the first positive rating because staging populates these fields inconsistently.
            averageRating: [apiHotel.rating, apiHotel.avg_rating].compactMap(\.self).first { $0 > 0 },
            reviews: apiHotel.reviews ?? 0,
            products: (apiHotel.products ?? [])
                .compactMap { Models.Product(apiProduct: $0, currencyCode: currencyCode) },
        )
    }
}

private extension Models.Product {
    init?(
        apiProduct: Components.Schemas.Product,
        currencyCode: String,
    ) {
        guard
            let name = apiProduct.name,
            !name.isEmpty,
            let price = apiProduct.price
        else { return nil }

        self.init(
            name: name,
            price: price,
            isAvailable: apiProduct.availability == "available",
            currencyCode: currencyCode,
        )
    }
}
