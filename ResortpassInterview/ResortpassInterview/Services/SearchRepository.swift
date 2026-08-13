import Foundation

protocol SearchService {
    func getSearchResults(searchString: String, completion: @escaping ((Data) -> Void))
    func cancelSearch()
}

class SearchRepository: SearchService {
    let logger: LoggerService
    var task: URLSessionDataTask?
    
    init(logger: LoggerService = Logger()) {
        self.logger = logger
    }
    /**
     getSearchResults - retrieves a list of locations ("SearchResult") from a search string
     the searchString is a user input list of terms that will be percent encoded, and embedded in a GET request
     */
    func getSearchResults(searchString: String, completion: @escaping (Data) -> Void) {
        if let url = buildValidSearchURL(searchString) {
            let task = URLSession.shared.dataTask(with: URLRequest(url: url)) { (data, response, error) in
                if let error = error {
                    self.logger.logError(error)
                }
                if let data = data {
                    completion(data)
                }
            }
            task.resume()
            self.task = task
        }
        // no-op on invalid search string - unclear if this condition will ever happen
    }
    /**
     Cancelation option if user input suggests the request is unnecessary
     */
    func cancelSearch() {
        if let cancelableTask = self.task {
            cancelableTask.cancel()
        }
    }
    
    /**
     Builds the url for the search
     Does url percent encoding to permit user input
     */
    private func buildValidSearchURL(_ searchString: String) -> URL? {
        if let cleanSearchString = searchString.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) {
            let urlString = "https://staging-app.resortpass.com/api/search/places/autocomplete?terms=\(cleanSearchString)&limit=10&offset=0"
            return URL(string: urlString)
        }
        return nil
    }
}
