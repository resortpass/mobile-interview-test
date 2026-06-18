import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            SearchView()
                .navigationDestination(for: Place.self) { place in
                    // Hotel listing destination wired up in the next task.
                    Text("Hotels near \(place.name)")
                        .navigationTitle(place.name)
                }
        }
    }
}

#Preview {
    ContentView()
}
