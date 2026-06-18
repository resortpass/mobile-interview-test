# ResortPass Mobile Developer Interview Test

## Implementation Notes (Candidate)

### Architecture

The project follows a feature-sliced **MVVM** layout, with a shared `Core` module providing infrastructure that the features compose:

```
ReportPass/
├── Core/
│   ├── Networking/      APIClient, Endpoint, APIError
│   ├── DI/              AppDependencies + EnvironmentKey
│   ├── DesignSystem/    AppColors, AppSpacing, AppRadius, AppTypography
│   └── UI/              ImageLoader, CachedAsyncImage, StateViews (loading/empty/error)
├── Features/
│   ├── Search/          Place, SearchService, SearchViewModel, SearchView, SearchBar, PlaceRow
│   └── Hotels/          Hotel, HotelsService, HotelsViewModel, HotelsView, HotelCard
├── ContentView.swift    NavigationStack root
└── ReportPassApp.swift  @main, builds AppDependencies, injects into environment
```

Each feature owns its models, service, view-model, and views; the only cross-feature touch point is navigation, which passes a `Place` (the model from search) into the hotels destination.

### State Management — why MVVM + `@Observable`

Both `SearchViewModel` and `HotelsViewModel` are `@MainActor @Observable` classes that expose a single `ViewState` enum:

- `.idle` / `.loading` / `.results([...])` / `.empty` / `.error(message)`

The view body switches on this single value, which keeps the three required state branches (empty, error, loading) impossible to forget and impossible to render simultaneously by accident.

Why this pattern over the alternatives:

- **Unidirectional flow without ceremony.** Every user action calls a method on the view-model (`search(for:)`, `load()`, `retry()`), which mutates the single `ViewState`, which renders. That's the same loop MVI / TCA give you, with no extra reducer plumbing for a two-screen app.
- **`@Observable` over `ObservableObject` / `@Published`.** Property-level tracking via the Observation framework means views only re-render when the specific property they read changes, not on every `objectWillChange`. There's also no `@Published` boilerplate on every property.
- **Pure Swift, no dependency.** The view-models are plain `final class` types — they don't need SwiftUI's runtime to test. The unit tests in `ReportPassTests/` exercise them directly.
- **Why not TCA / The Composable Architecture?** For two screens the reducer + action + dependency-client boilerplate would outweigh the wins. The same architectural properties (unidirectional, testable, single source of state) are achievable here with stdlib primitives. For an app expected to grow into many features sharing cross-cutting concerns (deeplinks, analytics, navigation graphs), I'd reconsider TCA on a fresh module.

### API Interaction & Error Handling — why `URLSession` directly

- `URLSessionAPIClient` wraps `URLSession.data(for:)` with `async/await` and translates failures into a typed `APIError` (`invalidURL`, `invalidResponse`, `statusCode`, `decoding`, `transport`, `cancelled`).
- View-models call services via protocols (`SearchService`, `HotelsService`) — they never see `URLSession` — so live implementations can be swapped with fakes in tests.
- **Debouncing & cancellation (Search):** every keystroke cancels the previous in-flight `Task`, then a new task waits 500 ms via `Task.sleep` before calling the API. If a newer keystroke arrives first, the sleep throws `CancellationError` and the request is never made. `Task.checkCancellation()` is called again after `await` returns so a slow response from a stale query can't overwrite fresh state.

Why no Alamofire / third-party HTTP client:

- **Two endpoints with simple shapes (one GET, one POST).** Both fit comfortably in the small `Endpoint` value type.
- **`URLSession.data(for:)` is `async`-native.** Alamofire's primary historical pull — Combine/closure ergonomics — is no longer a gap.
- **Zero SPM resolution, zero version drift.** "Builds out of the box" is a stated requirement; staying first-party is the cheapest way to meet it.
- **Protocol seam.** `APIClient` is a protocol, so dropping in Alamofire / a generated client later is a one-file change that doesn't touch view-models or services.

### Data Serialization

Pure `Codable` structs (`Place`, `Hotel`, `Product`, `Amenity`, `HotelsResponse`). The API uses snake_case, so each model declares `CodingKeys`. `Hotel` has a custom `init(from:)` because the API exposes the primary image as a string field (`desktop_img`) that is more useful as a `URL?`, and the optional collections (`products`, `amenities`) default to empty arrays.

### Dependency Injection

`AppDependencies` is the composition root. It's constructed once in `ReportPassApp` and injected via a SwiftUI `EnvironmentKey` (`@Environment(\.appDependencies)`), so views build their view-models with the concrete services they need. This is the SwiftUI-native counterpart to `get_it` — no global singletons, easy to substitute a fake container in previews and tests.

### Navigation

A single `NavigationStack` at the root with a typed `navigationDestination(for: Place.self)`. Tapping a place pushes the hotels screen with the selected coordinates. This keeps navigation declarative and makes the relationship between the two screens visible in one place.

### Image Caching (Bonus)

`ImageLoader` is an `actor` with three layers of dedup:

1. **In-memory cache** (`[URL: UIImage]`) for instant re-renders during scrolling.
2. **In-flight task map** so two views requesting the same URL share one network request.
3. **URLCache** (25 MB memory / 100 MB disk) on the underlying `URLSession`, so refreshes after the app restarts also avoid re-downloading.

`CachedAsyncImage` is a small SwiftUI wrapper that consumes the loader and exposes placeholder + failure view builders.

### UI/UX Best Practices (Bonus)

All UI primitives go through the design system: `AppColors`, `AppSpacing` (xxs → xl), `AppRadius` (sm / md / lg / pill), and `AppTypography`. No raw color literals or magic numbers in feature views — changing the accent color or base spacing scale is a one-file edit.

### Testing

Unit tests live in `ReportPass/ReportPassTests/` and use Swift Testing. Coverage is concentrated on the parts most likely to regress:

- **`SearchViewModelTests`** — idle / loading / results / empty / error transitions, debounce delays the network call, blank query returns to idle and cancels inflight, a new search cancels the previous `Task`, the same term is not refetched (the bug fixed when navigating back from a detail), retry reissues the request.
- **`HotelsViewModelTests`** — initial loading state, success / empty / error transitions, reload cancels the previous load.
- **`PlaceDecodingTests` / `HotelDecodingTests`** — full sample payloads from the brief, minimal payloads with optional fields missing, malformed image URL → `nil`, `HotelsResponse` round-trip, lowest-price derivation.
- **`APIErrorTests`** — `APIError.from(_:)` preserves typed errors, maps `CancellationError` and `NSURLErrorCancelled` to `.cancelled`, falls through to `.transport(_:)` otherwise.

The view-models expose their in-flight `Task` as `private(set)` so tests can `await` it deterministically (`debounce` is constructor-injected and set to `.zero` in most cases). Fakes for `SearchService` and `HotelsService` live in `Fakes.swift` alongside `Place` and `Hotel` fixture helpers — both view-models depend only on protocols, so no networking, URLSession stubbing, or main-actor gymnastics are required to drive them.

### How to Run

Open `ReportPass/ReportPass.xcodeproj` in Xcode 16+, select an iOS 17+ simulator, and run. The app starts on the search screen; type to query autocomplete; tap a place to see hotels.

Tests: ⌘U in Xcode.

