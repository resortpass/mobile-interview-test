import Foundation
@testable import ResortPass

// MARK: - Fixtures

extension Place {
    static func fixture(
        id: Int = 236,
        name: String = "Newport Beach, California",
        kind: Kind = .city
    ) -> Place {
        Place(
            id: id,
            name: name,
            kind: kind,
            countryCode: "US",
            coordinate: Coordinate(latitude: 33.6189, longitude: -117.9298)
        )
    }
}

extension Hotel {
    static func fixture(id: String = "1990:3227034", name: String = "TWA Hotel") -> Hotel {
        Hotel(
            id: id,
            name: name,
            imageURL: nil,
            rating: 4.1,
            reviewCount: 164,
            starCount: 4,
            locationText: "New York, NY",
            vibe: "Trendy",
            shortDescription: "Rooftop pool with runway views.",
            featuredProductName: "Pool Pass",
            startingPrice: Money(amount: 25, currencySymbol: "$")
        )
    }
}

// MARK: - Repository stubs

/// Scriptable `PlacesRepository` that records invocations and cancellations.
actor PlacesRepositoryStub: PlacesRepository {
    enum Behavior {
        case success([Place])
        case failure(Error)
        /// Succeeds only after a delay; records a cancellation if the caller
        /// is cancelled while waiting.
        case successAfter(Duration, [Place])
    }

    private var behavior: Behavior
    private(set) var receivedTerms: [String] = []
    private(set) var cancellationCount = 0

    init(_ behavior: Behavior) {
        self.behavior = behavior
    }

    func set(_ behavior: Behavior) {
        self.behavior = behavior
    }

    func places(matching term: String) async throws -> [Place] {
        receivedTerms.append(term)
        switch behavior {
        case .success(let places):
            return places
        case .failure(let error):
            throw error
        case .successAfter(let delay, let places):
            do {
                try await Task.sleep(for: delay)
            } catch {
                cancellationCount += 1
                throw error
            }
            return places
        }
    }
}

/// Scriptable `HotelsRepository`.
actor HotelsRepositoryStub: HotelsRepository {
    enum Behavior {
        case success([Hotel])
        case failure(Error)
    }

    private var behavior: Behavior
    private(set) var receivedCoordinates: [Coordinate] = []

    init(_ behavior: Behavior) {
        self.behavior = behavior
    }

    func set(_ behavior: Behavior) {
        self.behavior = behavior
    }

    func hotels(near coordinate: Coordinate) async throws -> [Hotel] {
        receivedCoordinates.append(coordinate)
        switch behavior {
        case .success(let hotels): return hotels
        case .failure(let error): throw error
        }
    }
}
