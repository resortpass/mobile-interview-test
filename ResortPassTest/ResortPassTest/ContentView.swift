import SwiftUI

struct ContentView: View {
    @StateObject private var store = Store(
        initialState: AutocompleteSearch.State(),
        feature: AutocompleteSearch(serviceManager: .shared)
    )

    var body: some View {
        AutocompleteSearchView(store: store)
    }
}

#Preview {
    ContentView()
}
