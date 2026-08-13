import Foundation
@testable import ResortpassInterview

class MockHotelService: HotelService {
    
    var dataForGetHotelList: Data?
    
    func getHotelList(lat: Double, long: Double, completion: @escaping (Data) -> Void) {
        completion(dataForGetHotelList!)
    }
}
