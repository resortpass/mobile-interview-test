import Observation

/// Owns the `NavigationStack` path.
///
/// Kept deliberately small for a two-screen app, but it's the seam where
/// deep links, programmatic flows ("pop to root after booking"), and per-tab
/// stacks would plug in as the app grows. Injected through the SwiftUI
/// environment so any screen can navigate without threading callbacks.
@Observable @MainActor
final class AppRouter {
    var path: [AppRoute] = []

    func push(_ route: AppRoute) {
        path.append(route)
    }

    func popToRoot() {
        path.removeAll()
    }
}
