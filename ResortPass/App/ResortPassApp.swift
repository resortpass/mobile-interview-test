import SwiftUI

@main
struct ResortPassApp: App {
    /// Composition root; lives for the app's lifetime.
    @State private var dependencies = AppDependencies()

    var body: some Scene {
        WindowGroup {
            RootView(dependencies: dependencies)
                .environment(\.imageLoader, dependencies.imageLoader)
        }
    }
}
