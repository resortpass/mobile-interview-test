import SwiftUI



struct SearchView: View {
    @ObservedObject var viewModel: SearchViewModel = .init()
    @State var searchText: String = ""
    
    var body: some View {
        NavigationView {
            VStack {
                searchBarView
                switch viewModel.state {
                case .loading:
                    loadingView
                case .content(let results):
                    VStack {
                        if viewModel.showInitialView {
                            initialView
                        } else if results.isEmpty {
                            emptyView
                        } else {
                            List(results) { result in
                                NavigationLink {
                                    HotelListView(lat: result.latitude!, long: result.longitude!)
                                } label: {
                                    Text(result.name ?? "name missing")
                                }
                            }
                            .listStyle(.plain)
                        }
                    }
                case .error(_):
                    retryView
                }
                Spacer()
            }
            .padding()
        }
    }
    
    var searchBarView: some View {
        HStack {
            Text("Search:")
            TextField("Search", text: $searchText)
                .task(id: searchText) {
                    viewModel.cancelSearch()
                    do {
                        try await Task.sleep(for: .milliseconds(500))
                    } catch {
                        return // ignoring the cancellation error
                    }
                    viewModel.search(searchText)
                }
                .disableAutocorrection(true)
        }.padding()
    }
    
    var loadingView: some View {
        ProgressView()
    }
    
    var initialView: some View {
        Text("Results will appear here").padding()
    }
    
    var emptyView: some View {
        Text("No results found").padding()
    }
    
    var retryView: some View {
        VStack {
            Text("An error occurred")
            Button {
                viewModel.search(searchText)
            } label: {
                Text("Retry")
            }
        }
    }
}

//#Preview {
//    SearchView()
//}
