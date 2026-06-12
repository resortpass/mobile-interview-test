import Foundation
import Testing
@testable import ResortPass

@MainActor
struct HotelListViewModelTests {
    @Test func loadQueriesTheSelectedPlaceCoordinate() async throws {
        let stub = HotelsRepositoryStub(.success([.fixture()]))
        let viewModel = HotelListViewModel(place: .fixture(), repository: stub, cache: HotelsCache())

        await viewModel.load()

        #expect(await stub.receivedCoordinates == [Place.fixture().coordinate])
        #expect(viewModel.state == .loaded([.fixture()]))
    }

    @Test func emptyResultsLoadAsEmpty() async throws {
        let viewModel = HotelListViewModel(
            place: .fixture(),
            repository: HotelsRepositoryStub(.success([])),
            cache: HotelsCache()
        )

        await viewModel.load()

        #expect(viewModel.state == .loaded([]))
    }

    @Test func failureSurfacesPresentableMessage() async throws {
        let viewModel = HotelListViewModel(
            place: .fixture(),
            repository: HotelsRepositoryStub(.failure(APIError.transport(URLError(.notConnectedToInternet)))),
            cache: HotelsCache()
        )

        await viewModel.load()

        guard case .failed(let message) = viewModel.state else {
            Issue.record("Expected .failed, got \(viewModel.state)")
            return
        }
        #expect(message.contains("offline"))
    }

    @Test func retryBumpsLoadAttemptToRestartTheViewTask() async throws {
        let viewModel = HotelListViewModel(
            place: .fixture(),
            repository: HotelsRepositoryStub(.failure(APIError.server(statusCode: 500))),
            cache: HotelsCache()
        )

        let initialAttempt = viewModel.loadAttempt
        viewModel.retry()

        #expect(viewModel.loadAttempt == initialAttempt + 1)
    }

    // MARK: Caching

    @Test func revisitingAPlaceServesCachedResultsWithoutRefetching() async throws {
        let stub = HotelsRepositoryStub(.success([.fixture()]))
        let cache = HotelsCache()

        // First visit fetches and populates the cache.
        let firstVisit = HotelListViewModel(place: .fixture(), repository: stub, cache: cache)
        await firstVisit.load()

        // Re-selecting the place creates a fresh view model (as RootView does);
        // the shared cache must answer without another repository call.
        await stub.set(.failure(APIError.server(statusCode: 500)))
        let secondVisit = HotelListViewModel(place: .fixture(), repository: stub, cache: cache)
        await secondVisit.load()

        #expect(secondVisit.state == .loaded([.fixture()]))
        #expect(await stub.receivedCoordinates.count == 1)
    }

    @Test func failedLoadIsNotCachedSoRetryRefetches() async throws {
        let stub = HotelsRepositoryStub(.failure(APIError.server(statusCode: 500)))
        let cache = HotelsCache()
        let viewModel = HotelListViewModel(place: .fixture(), repository: stub, cache: cache)

        await viewModel.load()
        await stub.set(.success([.fixture()]))
        await viewModel.load()

        #expect(viewModel.state == .loaded([.fixture()]))
        #expect(await stub.receivedCoordinates.count == 2)
    }

    @Test func emptyResultsAreCached() async throws {
        let stub = HotelsRepositoryStub(.success([]))
        let cache = HotelsCache()

        let firstVisit = HotelListViewModel(place: .fixture(), repository: stub, cache: cache)
        await firstVisit.load()
        let secondVisit = HotelListViewModel(place: .fixture(), repository: stub, cache: cache)
        await secondVisit.load()

        #expect(secondVisit.state == .loaded([]))
        #expect(await stub.receivedCoordinates.count == 1)
    }
}
