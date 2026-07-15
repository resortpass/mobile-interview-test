import Foundation
@testable import ResortPass_Search

final class HotelSearchingStub: HotelSearching, @unchecked Sendable {
    private let lock = NSLock()
    private var _result: Result<[Hotel], Error> = .success([])
    private var _pagesByOffset: [Int: Result<HotelPage, Error>] = [:]
    private var _searches: [(coordinate: Coordinate, offset: Int)] = []

    /// Served (with no follow-on page) for any offset that
    /// `pagesByOffset` doesn't cover.
    var result: Result<[Hotel], Error> {
        get { lock.withLock { _result } }
        set { lock.withLock { _result = newValue } }
    }

    var pagesByOffset: [Int: Result<HotelPage, Error>] {
        get { lock.withLock { _pagesByOffset } }
        set { lock.withLock { _pagesByOffset = newValue } }
    }

    var searchedCoordinates: [Coordinate] {
        lock.withLock { _searches.map(\.coordinate) }
    }

    var searchedOffsets: [Int] {
        lock.withLock { _searches.map(\.offset) }
    }

    func hotels(near coordinate: Coordinate, offset: Int) async throws -> HotelPage {
        try lock.withLock {
            _searches.append((coordinate, offset))
            if let page = _pagesByOffset[offset] {
                return try page.get()
            }
            return HotelPage(hotels: try _result.get(), nextOffset: nil)
        }
    }
}

@MainActor
final class PrefetchRecorder {
    private(set) var batches: [[URL]] = []

    func record(_ urls: [URL]) {
        batches.append(urls)
    }
}

/// Stands in for in-flight image loads: `loadImage` callers suspend
/// until the test opens the gate.
actor ImageLoadGate {
    private var isOpen = false
    private var waiters: [CheckedContinuation<Void, Never>] = []

    func waitUntilOpen() async {
        if isOpen { return }
        await withCheckedContinuation { waiters.append($0) }
    }

    func open() {
        isOpen = true
        waiters.forEach { $0.resume() }
        waiters = []
    }
}

extension Hotel {
    static func fixture(
        id: String = "92:3235512",
        name: String = "The Savoy Hotel & Beach Club",
        location: String = "Miami, FL",
        rating: Double = 4.5,
        reviewCount: Int = 692,
        imageURL: URL? = nil,
        priceInfo: Hotel.PriceInfo? = .init(
            productTypeName: "Day Pass", amount: 30, currencyCode: "USD"
        )
    ) -> Hotel {
        Hotel(
            id: id,
            name: name,
            location: location,
            rating: rating,
            reviewCount: reviewCount,
            imageURL: imageURL,
            priceInfo: priceInfo
        )
    }
}
