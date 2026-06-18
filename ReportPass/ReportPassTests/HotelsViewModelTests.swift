import Foundation
import Testing
@testable import ReportPass

@MainActor
struct HotelsViewModelTests {

    @Test
    func startsInLoadingState() {
        let viewModel = HotelsViewModel(
            service: FakeHotelsService(),
            latitude: 0,
            longitude: 0
        )
        #expect(viewModel.state == .loading)
    }

    @Test
    func loadSuccessTransitionsToResults() async throws {
        let hotel = try Hotel.fixture(id: 1, name: "TWA Hotel")
        let service = FakeHotelsService()
        service.result = .success(HotelsResponse(hotels: [hotel], total: 1))
        let viewModel = HotelsViewModel(service: service, latitude: 40.6, longitude: -73.7)

        viewModel.load()
        await viewModel.loadTask?.value

        #expect(viewModel.state == .results([hotel]))
        #expect(service.calls.count == 1)
        #expect(service.calls.first?.latitude == 40.6)
        #expect(service.calls.first?.longitude == -73.7)
    }

    @Test
    func loadEmptyResultsTransitionsToEmpty() async {
        let service = FakeHotelsService()
        service.result = .success(HotelsResponse(hotels: [], total: 0))
        let viewModel = HotelsViewModel(service: service, latitude: 0, longitude: 0)

        viewModel.load()
        await viewModel.loadTask?.value
        #expect(viewModel.state == .empty)
    }

    @Test
    func loadFailureTransitionsToError() async {
        let service = FakeHotelsService()
        service.result = .failure(APIError.statusCode(503))
        let viewModel = HotelsViewModel(service: service, latitude: 0, longitude: 0)

        viewModel.load()
        await viewModel.loadTask?.value

        guard case .error(let message) = viewModel.state else {
            Issue.record("Expected error state, got \(viewModel.state)")
            return
        }
        #expect(message.contains("503"))
    }

    @Test
    func reloadCancelsPreviousLoad() async throws {
        let service = FakeHotelsService()
        service.delay = .milliseconds(200)
        service.result = .success(HotelsResponse(hotels: [try Hotel.fixture()], total: 1))
        let viewModel = HotelsViewModel(service: service, latitude: 0, longitude: 0)

        viewModel.load()
        let firstTask = viewModel.loadTask
        viewModel.load()

        await firstTask?.value
        #expect(firstTask?.isCancelled == true)
    }
}
