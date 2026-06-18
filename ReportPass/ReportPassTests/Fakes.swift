import Foundation
@testable import ReportPass

final class FakeSearchService: SearchService, @unchecked Sendable {
    var delay: Duration = .zero
    var result: Result<[Place], Error> = .success([])
    private(set) var calls: [String] = []

    func autocomplete(terms: String, limit: Int, offset: Int) async throws -> [Place] {
        calls.append(terms)
        if delay > .zero {
            try await Task.sleep(for: delay)
        }
        switch result {
        case .success(let places):
            return places
        case .failure(let error):
            throw error
        }
    }
}

final class FakeHotelsService: HotelsService, @unchecked Sendable {
    var delay: Duration = .zero
    var result: Result<HotelsResponse, Error> = .success(HotelsResponse(hotels: [], total: 0))
    private(set) var calls: [(latitude: Double, longitude: Double)] = []

    func hotels(
        near latitude: Double,
        longitude: Double,
        limit: Int,
        offset: Int
    ) async throws -> HotelsResponse {
        calls.append((latitude, longitude))
        if delay > .zero {
            try await Task.sleep(for: delay)
        }
        switch result {
        case .success(let response):
            return response
        case .failure(let error):
            throw error
        }
    }
}

extension Place {
    static func fixture(
        id: Int = 1,
        name: String = "Newport Beach, California",
        type: String? = "city",
        detailedType: String? = "city",
        stateCode: String? = "CA",
        countryCode: String? = "US",
        cityName: String? = "Newport Beach",
        latitude: Double = 33.6189,
        longitude: Double = -117.9298
    ) -> Place {
        Place(
            id: id,
            name: name,
            type: type,
            detailedType: detailedType,
            stateCode: stateCode,
            countryCode: countryCode,
            cityName: cityName,
            latitude: latitude,
            longitude: longitude
        )
    }
}

extension Hotel {
    static func fixture(id: Int = 1, name: String = "TWA Hotel") throws -> Hotel {
        let json = """
        {
            "id": \(id),
            "name": "\(name)"
        }
        """.data(using: .utf8)!
        return try JSONDecoder().decode(Hotel.self, from: json)
    }
}
