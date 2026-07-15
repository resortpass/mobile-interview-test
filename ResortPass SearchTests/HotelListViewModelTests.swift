import Foundation
import Testing
@testable import ResortPass_Search

@MainActor
struct HotelListViewModelTests {
    private let stub = HotelSearchingStub()

    private func makeViewModel() -> HotelListViewModel {
        HotelListViewModel(place: .fixture(), hotelSearcher: stub)
    }

    @Test func loadsHotelsForThePlaceCoordinate() async {
        let savoy = Hotel.fixture()
        stub.result = .success([savoy])
        let viewModel = makeViewModel()

        viewModel.loadIfNeeded()
        await viewModel.loadTask?.value

        #expect(viewModel.state == .loaded([savoy]))
        #expect(stub.searchedCoordinates == [Place.fixture().coordinate])
    }

    @Test func showsLoadingWhileTheRequestRuns() {
        let viewModel = makeViewModel()

        viewModel.loadIfNeeded()

        // Checked in the synchronous window before the task runs.
        #expect(viewModel.state == .loading)
    }

    @Test func noHotelsShowsEmptyState() async {
        stub.result = .success([])
        let viewModel = makeViewModel()

        viewModel.loadIfNeeded()
        await viewModel.loadTask?.value

        #expect(viewModel.state == .empty)
    }

    @Test func failureShowsErrorStateWithUserMessage() async {
        stub.result = .failure(APIError.server(statusCode: 500))
        let viewModel = makeViewModel()

        viewModel.loadIfNeeded()
        await viewModel.loadTask?.value

        #expect(viewModel.state == .failed(message: APIError.server(statusCode: 500).userMessage))
    }

    @Test func retryAfterFailureRecovers() async {
        stub.result = .failure(APIError.transport)
        let viewModel = makeViewModel()
        viewModel.loadIfNeeded()
        await viewModel.loadTask?.value

        let savoy = Hotel.fixture()
        stub.result = .success([savoy])
        viewModel.retry()
        await viewModel.loadTask?.value

        #expect(viewModel.state == .loaded([savoy]))
    }

    @Test func loadIfNeededIsIdempotentAfterSuccess() async {
        stub.result = .success([.fixture()])
        let viewModel = makeViewModel()
        viewModel.loadIfNeeded()
        await viewModel.loadTask?.value

        viewModel.loadIfNeeded()
        await viewModel.loadTask?.value

        #expect(stub.searchedCoordinates.count == 1)
    }

    // MARK: Pagination

    @Test func nearBottomRowTriggersNextPageLoad() async {
        let firstPage = Self.hotelPage(count: 30)
        stub.pagesByOffset = [
            0: .success(HotelPage(hotels: firstPage, nextOffset: 30)),
            30: .success(HotelPage(hotels: [.fixture(id: "second-page-0")], nextOffset: nil)),
        ]
        let viewModel = makeViewModel()
        viewModel.loadIfNeeded()
        await viewModel.loadTask?.value

        viewModel.rowDidAppear(firstPage[20]) // exactly 10 cells from the bottom
        await viewModel.nextPageTask?.value

        #expect(viewModel.state.value?.count == 31)
        #expect(viewModel.state.value?.last?.id == "second-page-0")
        #expect(viewModel.isLoadingNextPage == false)
        #expect(stub.searchedOffsets == [0, 30])
    }

    @Test func rowsAboveTheThresholdDoNotTriggerPaging() async {
        let firstPage = Self.hotelPage(count: 30)
        stub.pagesByOffset = [0: .success(HotelPage(hotels: firstPage, nextOffset: 30))]
        let viewModel = makeViewModel()
        viewModel.loadIfNeeded()
        await viewModel.loadTask?.value

        viewModel.rowDidAppear(firstPage[19]) // 11 cells from the bottom

        #expect(viewModel.nextPageTask == nil)
        #expect(stub.searchedOffsets == [0])
    }

    @Test func lastPageDoesNotTriggerFurtherLoads() async {
        let hotels = Self.hotelPage(count: 12)
        stub.result = .success(hotels)
        let viewModel = makeViewModel()
        viewModel.loadIfNeeded()
        await viewModel.loadTask?.value

        viewModel.rowDidAppear(hotels[11])

        #expect(viewModel.nextPageTask == nil)
        #expect(stub.searchedOffsets == [0])
    }

    @Test func overlappingTriggersLoadOnlyOnePage() async {
        let firstPage = Self.hotelPage(count: 30)
        stub.pagesByOffset = [
            0: .success(HotelPage(hotels: firstPage, nextOffset: 30)),
            30: .success(HotelPage(hotels: [.fixture(id: "second-page-0")], nextOffset: nil)),
        ]
        let viewModel = makeViewModel()
        viewModel.loadIfNeeded()
        await viewModel.loadTask?.value

        viewModel.rowDidAppear(firstPage[27])
        viewModel.rowDidAppear(firstPage[28])
        viewModel.rowDidAppear(firstPage[29])
        await viewModel.nextPageTask?.value

        #expect(stub.searchedOffsets == [0, 30])
    }

    @Test func failedNextPageKeepsLoadedResultsAndRetriesOnScroll() async {
        let firstPage = Self.hotelPage(count: 30)
        stub.pagesByOffset = [
            0: .success(HotelPage(hotels: firstPage, nextOffset: 30)),
            30: .failure(APIError.transport),
        ]
        let viewModel = makeViewModel()
        viewModel.loadIfNeeded()
        await viewModel.loadTask?.value

        viewModel.rowDidAppear(firstPage[25])
        await viewModel.nextPageTask?.value

        #expect(viewModel.state == .loaded(firstPage))
        #expect(viewModel.isLoadingNextPage == false)
        #expect(viewModel.nextPageFailed == true)

        stub.pagesByOffset[30] = .success(
            HotelPage(hotels: [.fixture(id: "second-page-0")], nextOffset: nil)
        )
        viewModel.rowDidAppear(firstPage[26])
        await viewModel.nextPageTask?.value

        #expect(viewModel.state.value?.count == 31)
        #expect(viewModel.nextPageFailed == false)
        #expect(stub.searchedOffsets == [0, 30, 30])
    }

    @Test func retryNextPageRefetchesAfterFailureWithoutNewRowAppearances() async {
        let firstPage = Self.hotelPage(count: 30)
        stub.pagesByOffset = [
            0: .success(HotelPage(hotels: firstPage, nextOffset: 30)),
            30: .failure(APIError.transport),
        ]
        let viewModel = makeViewModel()
        viewModel.loadIfNeeded()
        await viewModel.loadTask?.value

        viewModel.rowDidAppear(firstPage[29])
        await viewModel.nextPageTask?.value
        #expect(viewModel.nextPageFailed == true)

        stub.pagesByOffset[30] = .success(
            HotelPage(hotels: [.fixture(id: "second-page-0")], nextOffset: nil)
        )
        viewModel.retryNextPage()
        #expect(viewModel.isLoadingNextPage == true)
        #expect(viewModel.nextPageFailed == false)
        await viewModel.nextPageTask?.value

        #expect(viewModel.state.value?.count == 31)
        #expect(viewModel.isLoadingNextPage == false)
        #expect(stub.searchedOffsets == [0, 30, 30])
    }

    @Test func duplicateHotelsAcrossPagesAreDroppedOnAppend() async {
        let firstPage = Self.hotelPage(count: 30)
        stub.pagesByOffset = [
            0: .success(HotelPage(hotels: firstPage, nextOffset: 30)),
            30: .success(HotelPage(
                hotels: [firstPage[29], .fixture(id: "second-page-0")],
                nextOffset: nil
            )),
        ]
        let viewModel = makeViewModel()
        viewModel.loadIfNeeded()
        await viewModel.loadTask?.value

        viewModel.rowDidAppear(firstPage[29])
        await viewModel.nextPageTask?.value

        let ids = viewModel.state.value?.map(\.id) ?? []
        #expect(ids.count == 31)
        #expect(Set(ids).count == 31)
    }

    @Test func duplicateHotelsWithinTheFirstPageAreDropped() async {
        stub.result = .success([
            .fixture(id: "savoy"),
            .fixture(id: "savoy"),
            .fixture(id: "ritz"),
        ])
        let viewModel = makeViewModel()

        viewModel.loadIfNeeded()
        await viewModel.loadTask?.value

        #expect(viewModel.state.value?.map(\.id) == ["savoy", "ritz"])
    }

    // MARK: Image pipeline

    private static func hotelPage(count: Int) -> [Hotel] {
        (0..<count).map { index in
            Hotel.fixture(
                id: "hotel-\(index)",
                imageURL: URL(string: "https://img.example.com/\(index).jpg")
            )
        }
    }

    private static func imageURLs(_ indices: [Int]) -> [URL] {
        indices.map { URL(string: "https://img.example.com/\($0).jpg")! }
    }

    @Test func prefetchWaitsForAllVisibleImagesToFinish() async {
        let hotels = Self.hotelPage(count: 20)
        stub.result = .success(hotels)
        let gate = ImageLoadGate()
        let recorder = PrefetchRecorder()
        let viewModel = HotelListViewModel(
            place: .fixture(),
            hotelSearcher: stub,
            prefetchImages: { recorder.record($0) },
            loadImage: { _ in await gate.waitUntilOpen() }
        )
        viewModel.loadIfNeeded()
        await viewModel.loadTask?.value

        // First screenful appears; images still loading (gate closed).
        for hotel in hotels.prefix(3) { viewModel.rowDidAppear(hotel) }
        await Task.yield()
        #expect(recorder.batches.isEmpty)

        // Visible images finish; the radius-5 window past the bottom
        // visible cell (index 2) is prefetched.
        await gate.open()
        await viewModel.visibleGateTask?.value
        #expect(recorder.batches == [Self.imageURLs([3, 4, 5, 6, 7])])
    }

    @Test func scrollingKeepsTheRadiusWindowFilledWithoutDuplicates() async {
        let hotels = Self.hotelPage(count: 20)
        stub.result = .success(hotels)
        let recorder = PrefetchRecorder()
        let viewModel = HotelListViewModel(
            place: .fixture(),
            hotelSearcher: stub,
            prefetchImages: { recorder.record($0) },
            loadImage: { _ in }
        )
        viewModel.loadIfNeeded()
        await viewModel.loadTask?.value

        for hotel in hotels.prefix(3) { viewModel.rowDidAppear(hotel) }
        await viewModel.visibleGateTask?.value
        #expect(recorder.batches == [Self.imageURLs([3, 4, 5, 6, 7])])

        // Row 0 leaves, row 3 enters: window becomes 4...8, only 8 is new.
        viewModel.rowDidDisappear(hotels[0])
        viewModel.rowDidAppear(hotels[3])
        #expect(recorder.batches == [Self.imageURLs([3, 4, 5, 6, 7]), Self.imageURLs([8])])

        // Scrolling back up requests nothing new.
        viewModel.rowDidAppear(hotels[0])
        #expect(recorder.batches.count == 2)
    }

    @Test func prefetchWindowClampsToListEndAndSkipsMissingURLs() async {
        var hotels = Self.hotelPage(count: 6)
        hotels[5] = Hotel.fixture(id: "hotel-5", imageURL: nil)
        stub.result = .success(hotels)
        let recorder = PrefetchRecorder()
        let viewModel = HotelListViewModel(
            place: .fixture(),
            hotelSearcher: stub,
            prefetchImages: { recorder.record($0) },
            loadImage: { _ in }
        )
        viewModel.loadIfNeeded()
        await viewModel.loadTask?.value

        for hotel in hotels.prefix(3) { viewModel.rowDidAppear(hotel) }
        await viewModel.visibleGateTask?.value

        #expect(recorder.batches == [Self.imageURLs([3, 4])])
    }

    // A CancellationError arriving while our task is NOT cancelled is a
    // real, retryable failure.
    @Test func cancellationErrorWithoutTaskCancellationBecomesFailure() async {
        stub.result = .failure(CancellationError())
        let viewModel = makeViewModel()

        viewModel.loadIfNeeded()
        await viewModel.loadTask?.value

        #expect(viewModel.state == .failed(message: APIError.transport.userMessage))
    }
}
