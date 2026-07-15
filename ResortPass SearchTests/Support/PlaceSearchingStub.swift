import Foundation
@testable import ResortPass_Search

final class PlaceSearchingStub: PlaceSearching, @unchecked Sendable {
    private let lock = NSLock()
    private var _result: Result<[Place], Error> = .success([])
    private var _searchedTerms: [String] = []

    var result: Result<[Place], Error> {
        get { lock.withLock { _result } }
        set { lock.withLock { _result = newValue } }
    }

    var searchedTerms: [String] {
        lock.withLock { _searchedTerms }
    }

    func places(matching term: String) async throws -> [Place] {
        try lock.withLock {
            _searchedTerms.append(term)
            return try _result.get()
        }
    }
}

extension Place {
    static func fixture(
        numericID: Int = 1,
        name: String = "Miami, Florida",
        kind: Place.Kind = .city,
        latitude: Double = 25.76,
        longitude: Double = -80.19
    ) -> Place {
        Place(
            numericID: numericID,
            name: name,
            kind: kind,
            coordinate: Coordinate(latitude: latitude, longitude: longitude)
        )
    }
}
