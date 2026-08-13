import SwiftUI

struct HotelListView: View {
    @ObservedObject var viewModel: HotelListViewModel = .init()
    let lat: Double
    let long: Double
    
    var body: some View {
        VStack {
            switch viewModel.state {
            case .loading:
                loadingView
            case .content(let results):
                if let hotels = results.hotels {
                    List {
                        ForEach(hotels, id: \.id) { hotel in
                            HotelListViewRow(hotel: hotel, currency: results.currency)
                        }
                    }.listStyle(.plain)
                } else {
                    emptyView
                }
            case .error(_):
                retryView
            }
            Spacer()
        }
        .padding()
        .onAppear {
            viewModel.findNearby(lat: lat, long: long)
        }
    }
    var loadingView: some View {
        ProgressView()
    }
    
    var emptyView: some View {
        Text("No results found")
            .font(.body)
            .padding()
    }
    
    var retryView: some View {
        VStack {
            Text("An error occurred")
                .font(.body)
            Button {
                viewModel.findNearby(lat: lat, long: long)
            } label: {
                Text("Retry")
                    .font(.body)
            }

        }
    }
}
