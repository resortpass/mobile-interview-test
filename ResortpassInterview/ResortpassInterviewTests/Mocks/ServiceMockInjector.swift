import Foundation
@testable import ResortpassInterview

class ServiceMockInjector: ServiceInjector {
    var hotelService: HotelService
    var searchService: SearchService
    var loggerService: LoggerService
    
    init(
        hotelService: HotelService = MockHotelService(),
        searchService: SearchService = MockSearchService(),
        loggerService: LoggerService = MockLogger()
    ) {
        self.hotelService = hotelService
        self.searchService = searchService
        self.loggerService = loggerService
    }
}
