import Foundation

class SearchViewModel: ObservableViewModel<[SearchResult]> {
    var showInitialView: Bool = true
    var lastSearchText: String = ""

    let searchService: SearchService
    let logger: LoggerService
    
    init(serviceInjector: ServiceInjector = ServiceInjectorImpl.shared) {
        searchService = serviceInjector.searchService
        logger = serviceInjector.loggerService
    }
    
    func search(_ searchTerms: String) {
        if searchTerms == "" {
            showInitialView = true
            updateState(.content([]))
            return
        }
        if searchTerms == lastSearchText {
            return
        }
        lastSearchText = searchTerms
        showInitialView = false
        updateState(.loading)
        searchService.getSearchResults(searchString: searchTerms) { data in
            do {
                let searchResults = try JSONDecoder().decode([SearchResult].self, from: data)
                let cleanResults = searchResults.filter({ $0.latitude != nil && $0.longitude != nil })
                self.updateState(.content(cleanResults))
            } catch {
                self.logger.logError(error)
                self.updateState(.error(error))
            }
        }
    }
    func cancelSearch() {
        searchService.cancelSearch()
    }
}
