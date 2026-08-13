import Foundation
@testable import ResortpassInterview

class MockSearchService: SearchService {
    
    var getSearchResultsClosure: (() -> Void)?
    var cancelSearchClosure: (() -> Void)?
    
    var dataForGetSearch: Data?
    
    func getSearchResults(searchString: String, completion: @escaping (Data) -> Void) {
        if let data = dataForGetSearch {
            completion(data)
        } else {
            completion(Data())
        }
        if let closure = getSearchResultsClosure {
            closure()
        }
    }
    
    func cancelSearch() {
        if let closure = cancelSearchClosure {
            closure()
        }
    }
    
    
}
