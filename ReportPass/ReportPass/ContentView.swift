import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            SearchView()
                .navigationDestination(for: Place.self) { place in
                    HotelsView(place: place)
                }
        }
    }
}

#Preview {
    ContentView()
}
