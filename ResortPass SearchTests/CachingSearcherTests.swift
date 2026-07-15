import Foundation
import Testing
@testable import ResortPass_Search

@MainActor
struct CachingPlaceSearcherTests {
    private let stub = PlaceSearchingStub()

    @Test func repeatedTermIsServedFromCache() async throws {
        stub.result = .success([.fixture()])
        let searcher = CachingPlaceSearcher(wrapping: stub)

        let first = try await searcher.places(matching: "Miami")
        let second = try await searcher.places(matching: "Miami")

        #expect(first == second)
        #expect(stub.searchedTerms == ["Miami"])
    }

    @Test func termIsNormalizedBeforeLookup() async throws {
        stub.result = .success([.fixture()])
        let searcher = CachingPlaceSearcher(wrapping: stub)

        _ = try await searcher.places(matching: "Miami")
        _ = try await searcher.places(matching: "  miami ")

        #expect(stub.searchedTerms == ["Miami"])
    }

    @Test func emptyResultsAreCachedAsValidAnswers() async throws {
        stub.result = .success([])
        let searcher = CachingPlaceSearcher(wrapping: stub)

        _ = try await searcher.places(matching: "xyzzy")
        _ = try await searcher.places(matching: "xyzzy")

        #expect(stub.searchedTerms == ["xyzzy"])
    }

    @Test func failuresAreNotCached() async throws {
        stub.result = .failure(APIError.transport)
        let searcher = CachingPlaceSearcher(wrapping: stub)

        await #expect(throws: APIError.transport) {
            _ = try await searcher.places(matching: "Miami")
        }

        stub.result = .success([.fixture()])
        let recovered = try await searcher.places(matching: "Miami")

        #expect(recovered == [.fixture()])
        #expect(stub.searchedTerms == ["Miami", "Miami"])
    }

    @Test func evictsTheLeastRecentlyUsedTermAtCapacity() async throws {
        stub.result = .success([.fixture()])
        let searcher = CachingPlaceSearcher(wrapping: stub, capacity: 2)

        _ = try await searcher.places(matching: "a")
        _ = try await searcher.places(matching: "b")
        _ = try await searcher.places(matching: "a") // "b" is now LRU
        _ = try await searcher.places(matching: "c") // evicts "b"
        _ = try await searcher.places(matching: "a")
        _ = try await searcher.places(matching: "b") // must refetch

        #expect(stub.searchedTerms == ["a", "b", "c", "b"])
    }
}

@MainActor
struct CachingHotelSearcherTests {
    private let stub = HotelSearchingStub()

    @Test func revisitedCoordinateIsServedFromCache() async throws {
        stub.result = .success([.fixture()])
        let searcher = CachingHotelSearcher(wrapping: stub)
        let coordinate = Place.fixture().coordinate

        let first = try await searcher.hotels(near: coordinate, offset: 0)
        let second = try await searcher.hotels(near: coordinate, offset: 0)

        #expect(first == second)
        #expect(stub.searchedCoordinates == [coordinate])
    }

    @Test func distinctCoordinatesAreCachedSeparately() async throws {
        stub.result = .success([.fixture()])
        let searcher = CachingHotelSearcher(wrapping: stub)
        let miami = Coordinate(latitude: 25.76, longitude: -80.19)
        let nyc = Coordinate(latitude: 40.71, longitude: -74.00)

        _ = try await searcher.hotels(near: miami, offset: 0)
        _ = try await searcher.hotels(near: nyc, offset: 0)

        #expect(stub.searchedCoordinates == [miami, nyc])
    }

    @Test func distinctOffsetsAreCachedSeparately() async throws {
        stub.result = .success([.fixture()])
        let searcher = CachingHotelSearcher(wrapping: stub)
        let coordinate = Place.fixture().coordinate

        _ = try await searcher.hotels(near: coordinate, offset: 0)
        _ = try await searcher.hotels(near: coordinate, offset: 30)
        _ = try await searcher.hotels(near: coordinate, offset: 30)

        #expect(stub.searchedOffsets == [0, 30])
    }

    @Test func expiredEntriesAreRefetched() async throws {
        stub.result = .success([.fixture()])
        let searcher = CachingHotelSearcher(wrapping: stub, maxAge: .zero)
        let coordinate = Place.fixture().coordinate

        _ = try await searcher.hotels(near: coordinate, offset: 0)
        _ = try await searcher.hotels(near: coordinate, offset: 0)

        #expect(stub.searchedCoordinates == [coordinate, coordinate])
    }

    @Test func failuresAreNotCached() async throws {
        stub.result = .failure(APIError.transport)
        let searcher = CachingHotelSearcher(wrapping: stub)
        let coordinate = Place.fixture().coordinate

        await #expect(throws: APIError.transport) {
            _ = try await searcher.hotels(near: coordinate, offset: 0)
        }

        stub.result = .success([.fixture()])
        let recovered = try await searcher.hotels(near: coordinate, offset: 0)

        #expect(recovered == HotelPage(hotels: [.fixture()], nextOffset: nil))
        #expect(stub.searchedCoordinates == [coordinate, coordinate])
    }
}
