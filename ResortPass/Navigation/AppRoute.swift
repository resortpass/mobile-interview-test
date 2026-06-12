/// Every push destination in the app, as a type-safe value.
///
/// Screens link to each other by appending routes (or using
/// `NavigationLink(value:)`), and only `RootView` knows which view a route maps
/// to. Adding a screen means adding a case here and one mapping there — there
/// is exactly one place where navigation wiring can go wrong.
nonisolated enum AppRoute: Hashable {
    /// Hotel listings near the selected place (Screen 2).
    case hotels(near: Place)
}
