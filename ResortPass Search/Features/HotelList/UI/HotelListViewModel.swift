import Foundation
import Observation

@MainActor
@Observable
final class HotelListViewModel {
    private(set) var state: LoadState<[Hotel]> = .idle
    private(set) var isLoadingNextPage = false
    private(set) var nextPageFailed = false

    let place: Place

    @ObservationIgnored private let hotelSearcher: any HotelSearching
    @ObservationIgnored private let prefetchImages: ([URL]) -> Void
    @ObservationIgnored private let loadImage: @Sendable (URL) async -> Void

    private static let prefetchRadius = 5
    private static let nextPageThreshold = 10

    @ObservationIgnored private(set) var nextOffset: Int?

    // Internal so tests can await completion.
    @ObservationIgnored private(set) var loadTask: Task<Void, Never>?
    @ObservationIgnored private(set) var nextPageTask: Task<Void, Never>?
    @ObservationIgnored private(set) var visibleGateTask: Task<Void, Never>?

    @ObservationIgnored private var loadedHotels: [Hotel] = []
    @ObservationIgnored private var indexByID: [Hotel.ID: Int] = [:]
    @ObservationIgnored private var visibleIndices: Set<Int> = []
    @ObservationIgnored private var prefetchedIndices: Set<Int> = []
    @ObservationIgnored private var allVisibleImagesLoaded = false

    init(
        place: Place,
        hotelSearcher: any HotelSearching,
        prefetchImages: @escaping ([URL]) -> Void = { _ in },
        loadImage: @escaping @Sendable (URL) async -> Void = { _ in }
    ) {
        self.place = place
        self.hotelSearcher = hotelSearcher
        self.prefetchImages = prefetchImages
        self.loadImage = loadImage
    }

    func loadIfNeeded() {
        guard case .idle = state else { return }
        reload()
    }

    func retry() {
        reload()
    }

    private func reload() {
        loadTask?.cancel()
        nextPageTask?.cancel()
        visibleGateTask?.cancel()
        nextPageTask = nil
        isLoadingNextPage = false
        nextPageFailed = false
        nextOffset = nil
        state = .loading
        loadedHotels = []
        indexByID = [:]
        visibleIndices = []
        prefetchedIndices = []
        allVisibleImagesLoaded = false

        loadTask = Task { [weak self] in
            guard let self else { return }
            do {
                let page = try await self.hotelSearcher.hotels(
                    near: self.place.coordinate,
                    offset: 0
                )
                try Task.checkCancellation()

                self.nextOffset = page.nextOffset
                self.append(page.hotels)
                if self.loadedHotels.isEmpty {
                    self.state = .empty
                }
            } catch {
                // nil message means superseded by a newer reload.
                guard let message = APIError.failureMessage(for: error) else { return }
                self.state = .failed(message: message)
            }
        }
    }

    // MARK: Pagination

    func retryNextPage() {
        loadNextPageIfNeeded()
    }

    private func loadNextPageIfNeeded() {
        guard nextPageTask == nil, let offset = nextOffset else { return }

        isLoadingNextPage = true
        nextPageFailed = false
        nextPageTask = Task { [weak self] in
            guard let self else { return }
            do {
                let page = try await self.hotelSearcher.hotels(
                    near: self.place.coordinate,
                    offset: offset
                )
                try Task.checkCancellation()
                self.nextPageTask = nil
                self.isLoadingNextPage = false
                self.nextOffset = page.nextOffset
                self.append(page.hotels)
            } catch {
                guard APIError.failureMessage(for: error) != nil else { return }
                self.nextPageTask = nil
                self.isLoadingNextPage = false
                self.nextPageFailed = true
            }
        }
    }

    // Offset paging over a live index can repeat rows, and Hotel.id's
    // fallback can repeat within a page, so appends dedupe by id.
    private func append(_ hotels: [Hotel]) {
        var fresh: [Hotel] = []
        for hotel in hotels where indexByID[hotel.id] == nil {
            indexByID[hotel.id] = loadedHotels.count + fresh.count
            fresh.append(hotel)
        }
        loadedHotels.append(contentsOf: fresh)
        if !loadedHotels.isEmpty {
            state = .loaded(loadedHotels)
        }

        if allVisibleImagesLoaded {
            prefetchAroundVisibleRange()
        }
        // A page that dedupes to nothing adds no rows and therefore no
        // rowDidAppear, so chain straight into the next page.
        if let maxVisible = visibleIndices.max(),
           maxVisible >= loadedHotels.count - Self.nextPageThreshold {
            loadNextPageIfNeeded()
        }
    }

    // MARK: Row visibility

    func rowDidAppear(_ hotel: Hotel) {
        guard let index = indexByID[hotel.id] else { return }
        visibleIndices.insert(index)
        prefetchedIndices.insert(index)

        if allVisibleImagesLoaded {
            prefetchAroundVisibleRange()
        } else {
            scheduleVisibleImagesGate()
        }

        if index >= loadedHotels.count - Self.nextPageThreshold {
            loadNextPageIfNeeded()
        }
    }

    func rowDidDisappear(_ hotel: Hotel) {
        guard let index = indexByID[hotel.id] else { return }
        visibleIndices.remove(index)
    }

    // MARK: Image pipeline

    // Prefetching waits until every visible row's image is done. These
    // waits go through the shared loader, so they join the rows' own
    // in-flight requests rather than adding new ones.
    private func scheduleVisibleImagesGate() {
        visibleGateTask?.cancel()

        let urls = visibleIndices.sorted().compactMap { loadedHotels[$0].imageURL }
        let loadImage = self.loadImage

        visibleGateTask = Task { [weak self] in
            await withTaskGroup(of: Void.self) { group in
                for url in urls {
                    group.addTask { await loadImage(url) }
                }
            }
            guard let self, !Task.isCancelled else { return }
            self.allVisibleImagesLoaded = true
            self.prefetchAroundVisibleRange()
        }
    }

    private func prefetchAroundVisibleRange() {
        guard !loadedHotels.isEmpty,
              let minVisible = visibleIndices.min(),
              let maxVisible = visibleIndices.max()
        else { return }

        let lowerBound = max(minVisible - Self.prefetchRadius, 0)
        let upperBound = min(maxVisible + Self.prefetchRadius, loadedHotels.count - 1)
        let window = (lowerBound...upperBound).filter { !prefetchedIndices.contains($0) }
        guard !window.isEmpty else { return }

        prefetchedIndices.formUnion(window)
        let urls = window.compactMap { loadedHotels[$0].imageURL }
        if !urls.isEmpty {
            prefetchImages(urls)
        }
    }
}
