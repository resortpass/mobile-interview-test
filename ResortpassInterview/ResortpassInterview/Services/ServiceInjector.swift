import Foundation

/**
 Very basic dependency injection
 New services should be added here to permit injection at init
 */

protocol ServiceInjector {
    var hotelService: HotelService { get }
    var searchService: SearchService { get }
    var loggerService: LoggerService { get }
}

class ServiceInjectorImpl: ServiceInjector {
    static var shared: ServiceInjectorImpl {
        ServiceInjectorImpl()
    }
    var hotelService: HotelService
    var searchService: SearchService
    var loggerService: LoggerService
    
    init() {
        self.hotelService = HotelRepository()
        self.searchService = SearchRepository()
        self.loggerService = Logger()
    }
}
