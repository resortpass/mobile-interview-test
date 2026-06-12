# ResortPass — iOS Interview Test

Two screens: a debounced **autocomplete place search** and the **hotel listings**
for the selected place, built with SwiftUI on a layered MVVM architecture.

- Xcode 26 / Swift 6 language mode (strict concurrency), iOS 17.0+ deployment
  target — above the brief's 16.0 floor to use `@Observable` (per-property view
  invalidation) instead of `ObservableObject`
- **Zero external dependencies** — builds out of the box: clone, open `ResortPass.xcodeproj`, run
- 27 unit tests + 1 end-to-end UI smoke test

## Architecture

```
App/            Composition root (AppDependencies), RootView, @main
Navigation/     AppRoute (type-safe destinations) + AppRouter (NavigationStack path)
Core/
  Networking/   Endpoint, APIClient protocol, URLSessionAPIClient (actor), APIError
  Support/      LoadState<Value>, LossyArray<Element>
DesignSystem/
  Tokens/       RPSpacing, RPRadius, semantic Fonts, semantic Colors (light/dark)
  Components/   RPSearchField, StateMessageView, RPPrimaryButtonStyle, SkeletonModifier
  ImageLoading/ ImageLoader (actor) + RemoteImage
Features/
  Search/       Domain (Place, PlacesRepository) / Data (DTO + live repo) / Presentation (VM + views)
  Hotels/       Domain (Hotel, HotelsRepository) / Data (DTOs + live repo) / Presentation (VM + views)
```

Each feature is split into three layers:

- **Domain** — plain Swift value types (`Place`, `Hotel`) and repository *protocols*.
  No Foundation networking, no UI. This is the vocabulary the rest of the app speaks.
- **Data** — wire DTOs (`Decodable`) and live repository implementations that map
  DTO → domain. API quirks (snake_case, angle-bracket-wrapped URLs, `avg_rating`
  fallbacks, zero-as-no-rating) die here and never reach the UI.
- **Presentation** — an `@Observable` view model per screen plus SwiftUI views that
  render exhaustively from a single `state` property.

Today these layers are folders in one target; the boundaries are clean enough
(domain depends on nothing, data depends on domain + Core, presentation depends
on domain) that promoting them to SPM packages is mechanical when the team and
build times grow.

### State management — MVVM with `@Observable`, unidirectional

The view writes user intent (a search term, a retry tap) to the view model; the
view model runs side effects and publishes a new `LoadState`; the view renders
from that state and never mutates it (`private(set)`). One enum drives every
screen state:

```swift
enum LoadState<Value> { case idle, loading(previous: Value?), loaded(Value), failed(message: String) }
```

`loading(previous:)` is what keeps the search list on screen (dimmed) between
keystrokes instead of flashing empty. "Empty" is `.loaded([])`, letting each
screen phrase its own empty copy. I chose MVVM over TCA/MVI because at this size
it delivers the same testability and unidirectional flow with far less
ceremony — and `@Observable` gives per-property view invalidation for free.

### Concurrency

- **Debounce + cancellation** (Screen 1): each keystroke cancels the previous
  `Task` and starts a new one that sleeps 500 ms before calling the repository.
  Cancellation propagates through structured concurrency, so cancelling the task
  also tears down the in-flight `URLSession` request. A `Task.isCancelled` check
  before every state write prevents a stale response from clobbering newer results.
- **Request lifecycle = view lifecycle** (Screen 2): the load runs in
  `.task(id: loadAttempt)`, so popping the screen cancels the request, and retry
  is just `loadAttempt += 1`.
- `URLSessionAPIClient` is an **actor**, so request building and JSON decoding
  run off the main actor. The target uses Swift 6 strict concurrency with
  default-MainActor isolation (the current Xcode template default); data-layer
  types are explicitly `nonisolated`/`Sendable`.
- `URLError.cancelled` is normalized to `CancellationError` in the client so view
  models distinguish "superseded" from "failed" through one code path.

### Data modeling / serialization

DTOs keep only identity fields required; everything else is optional and is
degraded *field by field* during mapping (missing rating → "New", missing image →
placeholder). `LossyArray` skips individually malformed array elements instead of
failing the whole payload, and entries that would dead-end the UX (a place with no
coordinate) are dropped at the mapping boundary. All of this is unit-tested.

### Dependency injection — manual constructor injection

`AppDependencies` is the single composition root: it builds the API client and
repositories once and exposes `makeSearchViewModel()` / `makeHotelListViewModel(place:)`.
View models receive protocol types via initializers, so tests inject scriptable
stubs. For two screens, a DI framework (Swinject/Factory) would add indirection
without adding capability; the factory-method seam means adopting one later is a
local change.

### Navigation

`NavigationStack(path:)` bound to an `@Observable AppRouter`, with destinations
modeled as a `Hashable` enum (`AppRoute`). Rows use `NavigationLink(value:)`;
only `RootView` maps routes to screens, so feature views never know what's next
(and can't wire it wrong). The enum + router scales to deep links and
programmatic flows by adding cases, not rewiring views.

### Networking — `URLSession`, no Alamofire

The app needs two JSON calls; `async/await URLSession` covers that with no
dependency cost. The `Endpoint` + `APIClient` protocol pair isolates transport
so a library could be swapped in behind the protocol if requirements grew
(certificate pinning, complex retries, etc.).

## Bonus items

- **Image caching** — custom `ImageLoader` actor: `NSCache` of *decoded* images
  (fast path, no re-decode) over a disk `URLCache` with `.returnCacheDataElseLoad`
  (refreshes and relaunches reuse downloaded bytes), plus in-flight request
  de-duplication and off-main-thread decode (`byPreparingForDisplay`).
  *Trade-off:* hand-rolled means no HTTP revalidation of stale images and fewer
  knobs than Nuke/Kingfisher — intentional, to keep the project dependency-free
  and the behavior fully visible; the `RemoteImage` call site wouldn't change if
  a library replaced it.
- **Hotel result caching** — a session-scoped `HotelsCache` (shared via the
  composition root, keyed by search coordinate) makes re-selecting a place
  render instantly with no refetch and no skeleton flash. Only successful loads
  are cached, so failures still retry against the network. *Trade-off:* no TTL
  or eviction — day-pass inventory churns slowly enough that staleness within
  one session is acceptable, and the cache dies with the app.
- **Skeleton loading states** — both screens show gently pulsing redacted
  placeholder rows (a shared `.skeleton(label:)` modifier) built from the real
  row/card views while the first load is in flight, so the layout doesn't jump
  when content lands. State changes crossfade instead of snapping, remote
  images fade in over their placeholder, the pulse respects Reduce Motion, and
  subsequent searches keep stale results visible (dimmed) instead.
- **Design system** — semantic tokens for spacing, radii, typography (all derived
  from text styles → full Dynamic Type support), and colors (dynamic light/dark,
  brand teal tuned per appearance), plus reusable components. Features never use
  raw values.
- **Testing** — view model behavior (debounce, cancellation of superseded
  requests, every state transition, retry), decoding/mapping edge cases, and the
  API client over a stubbed `URLProtocol`. One UI smoke test covers the full
  search → listings flow (it hits the staging API; noted in the file).
- **Accessibility** — rows and cards are combined accessibility elements with
  summary labels ("TWA Hotel, rated 4.1 out of 5 from 164 reviews, …"), the
  search field announces its loading state, headers carry header traits, images
  are decorative-hidden, and Dynamic Type works end to end.

## Known limitations / with more time

- **No pagination** on hotel listings (first 30 results); `offset` is already in
  the request model, so it's an incremental change.
- **No hotel detail screen** — out of scope, but `AppRoute` makes it a one-case addition.
- **Strings are not localized** (literal English); I'd add a string catalog.
- **UI tests hit staging** — I'd add a launch-argument-driven stub transport for
  hermetic UI tests.
- `LoadState.failed` carries a presentation-ready message; at larger scale I'd
  keep the typed error and map to copy in the view layer.
