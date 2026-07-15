import SwiftUI

@main
struct ResortPassSearchApp: App {
    private let dependencies = AppDependencies()

    init() {
        BrandFonts.registerAll()
        dependencies.prewarmConnections()
    }

    var body: some Scene {
        WindowGroup {
            RootView(dependencies: dependencies)
        }
    }
}
