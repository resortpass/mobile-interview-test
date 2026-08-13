import Foundation

protocol HotelService {
    func getHotelList(lat: Double, long: Double, completion: @escaping ((Data) -> Void))
}

class HotelRepository: HotelService {
    let logger: LoggerService
    
    init(logger: LoggerService = Logger()) {
        self.logger = logger
    }
    
    func getHotelList(lat: Double, long: Double, completion: @escaping (Data) -> Void) {
        let url = URL(string:"https://staging-app.resortpass.com/api/search/algolia_hotels_v7")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body = hotelsRequestJSONBody(lat: lat, long: long)
        if let jsonData = try? JSONSerialization.data(withJSONObject: body) {
            request.httpBody = jsonData
            let task = URLSession.shared.dataTask(with: request) { data, response, error in
                if let error = error {
                    self.logger.logError(error)
                }
                if let data = data {
                    completion(data)
                }
            }
            task.resume()
        }
    }
    
    func hotelsRequestJSONBody(lat: Double, long: Double) -> [String: Any] {
        return [
            "location": [
                "latitude": lat,
                "longitude": long
            ],
            "limit": 30,
            "offset": 0
        ]
    }
}
