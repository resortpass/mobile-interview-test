import Foundation

class HotelListViewModel: ObservableViewModel<HotelResult> {
    let hotelService: HotelService
    let logger: LoggerService
    
    init(serviceInjector: ServiceInjector = ServiceInjectorImpl.shared) {
        hotelService = serviceInjector.hotelService
        logger = serviceInjector.loggerService
    }

    func findNearby(lat: Double, long: Double) {
        updateState(.loading)
        hotelService.getHotelList(lat: lat, long: long){ data in
            do {
                let hotelResult = try JSONDecoder().decode(HotelResult.self, from: data)
                self.updateState(.content(hotelResult))
            } catch {
                self.logger.logError(error)
                self.updateState(.error(error))
            }
        }
    }
}
