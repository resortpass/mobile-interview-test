# ResortPass Search

Submission by Lionel Seidman

This is my take on the ResortPass iOS interview; two screens (Autocomplete Search
and Hotel Listings), built from scratch using SwiftUI with no external dependencies.

- **Toolchain:** latest stable Xcode. Swift 5 mode with the approachable-concurrency
  settings turned on (`SWIFT_APPROACHABLE_CONCURRENCY`, MainActor default isolation).
- **Deployment target:** iOS 17.0. The spec allows 16.0 or newer, but 17 brings
  `@Observable`, and state management is noticeably simpler with it (more on that below).
- **Setup:** none. Clone, open `ResortPass Search.xcodeproj`, build and run.

## Architecture

Three top-level groups:

```
ResortPass Search/
├── App/          Composition root, coordinator, root view
├── Core/         Cross-feature infrastructure
│   ├── Networking/     HTTPClient, Endpoint, APIError, decoding helpers
│   ├── Images/         ImageLoader, CachedAsyncImage
│   ├── State/          LoadState<Value>
│   └── DesignSystem/   Tokens (color/type/spacing/radius/shadow) + shared components
└── Features/     One folder per screen, each split into three layers
    ├── PlaceSearch/    UI / Domain / Data
    └── HotelList/      UI / Domain / Data
```

Each feature has the same three layers inside:

- **Domain** holds plain, fully validated value types (`Place`, `Hotel`) and a protocol
  describing what the feature needs (`PlaceSearching`, `HotelSearching`). I kept
  optionality out of the domain models on purpose: if a place has no coordinate, it
  never becomes a `Place` at all, so the UI has nothing to re-check.
- **Data** holds the DTOs that mirror the wire format, the repositories that call the
  API and map DTOs into domain models, and the caching decorators wrapped around the
  same protocols.
- **UI** is SwiftUI views plus one `@Observable` view model per screen.


### State management: MVVM with `@Observable`

The view body is one exhaustive `switch` over this enum. Adding a state forces every
screen to decide how to draw it, and there's no way to render a contradictory
combination like a spinner and an error at the same time. Data flows one way: views
write inputs (`searchTerm`, lifecycle events), view models expose read-only state,
and views never mutate state directly.

I decided to select MVVM as the design pattern for this project. It is the industry
standard for SwiftUI apps, and more than adequet for a project of this scale. 


### Search debouncing and cancellation uses structured concurrency, not Combine

Each keystroke cancels the previous search `Task` and starts a new one that sleeps for
the debounce interval before hitting the API. Cancelling the task also aborts its
in-flight URLSession request, since cancellation propagates through `async` calls. The
spec's 500 ms lives in one constant (`PlaceSearchViewModel.searchDebounce`, in
milliseconds), and the sleep goes through an injected `Clock`, so tests drive the
debounce with an immediate clock instead of waiting on wall time.

The spec allows Combine for the debounce, but I went with `Task.sleep` plus cancellation
instead: it does the same job without adding a second concurrency paradigm to the
codebase, and the cancellation story is simpler because cancelling the task takes the
sleep and the network call down with it.

Two edge cases needed explicit handling:

- A `cancel()` can land after the debounce sleep has already resumed. Every task
  re-checks `Task.checkCancellation()` after each suspension, so a stale task can't
  overwrite state that a newer keystroke owns.
- A `URLError(.cancelled)` can arrive when the task was *not* cancelled — the OS tore
  the connection down. That's a real failure the user needs to see, so it becomes an
  error state. The reverse case, an error from a task we cancelled ourselves, is
  swallowed; abandoning a request should never flash an error.

### Networking: URLSession directly

No Alamofire. The app makes exactly two API calls, so the stack stays small:

- `Endpoint` describes a request (path, method, query, body) and is resolved against a
  base URL at send time, which keeps staging and production swappable.
- `HTTPClient` is the protocol; `URLSessionHTTPClient` sends an endpoint and sorts
  failures into `APIError` (`invalidRequest` / `transport` / `server(statusCode:)` /
  `decoding`). Each case carries user-presentable copy, so the same failure reads the
  same way on every screen.
- Repositories build endpoints, decode DTOs, and map them to domain models.

### Data modeling: decode defensively, validate at the boundary

The payloads are big and loosely typed, so decoding assumes as little as possible:

- DTOs declare only the fields the app renders. Everything except `id` is optional, so
  a partially broken element degrades instead of sinking the whole payload.
- `LossyDecodableArray` skips elements that fail to decode but remembers the raw count.
  That's what keeps "the API returned nothing" (a real empty state) separate from "the
  API returned things we couldn't read" (a broken contract, shown as a retryable error
  rather than a false "No results").
- Image URLs are sanitized before use. The sample payload wraps some of them in `<…>`
  angle brackets (stripped), and relative paths are rejected.
- DTO-to-domain mapping is failable. A place with no coordinate or a hotel with no name
  is dropped at the boundary, so the UI never sees half-valid data.

Screen 2's price line shows the cheapest priced product ("Day Pass from $30"),
formatted with the currency code from the response. Every hotel the API returns is
rendered, so the list always matches what the endpoint actually said and the empty
state can only mean the API had no hotels.

### Pagination (Screen 2)

Hotel results load 30 at a time (the spec's page size). When a row within 10 listings
of the bottom appears, the next batch is fetched and appended, with a footer spinner
while it's in flight. The end of the index is detected by whether the API returned a
full raw page; a short page means done. Appended pages are deduped by id, because
offset paging over a live index can re-serve a row from an earlier page, and a
duplicate id would confuse both `ForEach` identity and the row-index bookkeeping. If a
page request fails, everything already on screen stays and the footer swaps to a
tap-to-retry message (no auto-retry — during an outage that would loop forever);
scrolling near the bottom again also retries.

### Dependency injection: manual constructor injection

`AppDependencies` is the one composition root. It builds the HTTP client, image loader,
caches, and favorites store, and exposes factory methods for view models. Every
dependency shows up in an initializer signature, and tests assemble their own graphs by
hand, since all the seams are protocols (`HTTPClient`, `PlaceSearching`,
`HotelSearching`). I didn't reach for a DI container; at this size it would add a layer
of lookup without buying anything. If the feature count grows, a factory-based
container can slot in at the composition root without the features noticing.

### Navigation: coordinator + type-safe routes

Routes are plain data: `enum Route: Hashable { case hotelList(Place) }`.
`AppCoordinator` owns the `NavigationStack` path. Screens report intent upward through
closures ("the user picked this place") and never construct, or even name, other
screens; `RootView` is the one place a route becomes a concrete view. That keeps
navigation testable (it's just an array of values), makes each route's payload
explicit, and leaves room for deep linking or state restoration later without
restructuring anything.

### Caching (beyond images)

Both data sources are wrapped in caching decorators behind the same protocols, so the
view models don't know caching exists:

- `CachingPlaceSearcher` is a session-lifetime LRU keyed by normalized term. Place data
  barely changes, and this way backspacing through or retyping a term doesn't touch the
  network.
- `CachingHotelSearcher` caches per coordinate and page, with a 10-minute TTL since
  prices do drift. Navigating back and re-opening the same place skips the endpoint's
  ~600 ms of server time.

Only successes are cached; failures always stay retryable.

## Bonus areas

### Image caching and pipeline (built without dependencies)

I wrote this on `URLCache` + `NSCache` rather than pulling in Nuke or Kingfisher. The
app needs one behavior — cache on first load, reuse on refresh — and roughly a hundred
lines cover it, so a dependency felt hard to justify. What's in there:

- **Two cache layers.** An `NSCache` of decoded `UIImage`s on top (skips re-decoding on
  cell reuse, evicts under memory pressure, cost-capped at 64 MB), over a dedicated
  `URLSession` with a 256 MB disk `URLCache` and `.returnCacheDataElseLoad`. Hotel
  photo URLs are immutable assets, so there's nothing to revalidate.
- **Downsampling at decode.** ImageIO's thumbnail API decodes straight to at most
  1320 px on the long edge, so the multi-megapixel original never materializes as a
  bitmap in memory.
- **Request coalescing.** Concurrent requests for the same URL share one download.
- **Visible-first prefetching.** Rows request their own images when they appear. The
  view model waits until every visible image has finished (by joining those same
  in-flight requests), and only then prefetches a window of ±5 cells around the visible
  range, topping it up as the user scrolls.
- **Connection prewarming.** At launch the app starts TLS handshakes to the API host
  and the image host before the user can finish typing, which saves the DNS + TCP + TLS
  setup (a few hundred ms on cellular) on the first real request.
- One quirk worth calling out: S3 serves the photos over HTTP/1.1, where parallelism
  equals connection count, so the per-host connection limit is raised to 12 to flatten
  the 30-card download waterfall.

### Design system

- **Tokens:** `RPColor` (semantic and light/dark adaptive — views say what a color
  means, never a raw value), `RPTypography`, `RPSpacing`, `RPRadius`, `RPShadow`,
  `RPIcon`.
- **Typography and brand fonts:** type tokens map to text styles rather than fixed
  point sizes, which is what makes Dynamic Type scaling work everywhere. The brand face
  (Basetica, per the Figma mocks) registers at runtime when its files are present in
  the bundle, and otherwise falls back to system fonts at matching weights — see Known
  limitations.
- **Shared components:** `EmptyStateView`, `ErrorStateView` (always with a retry
  action), `StateMessageView`, `RatingStars`, `CachedAsyncImage`.
- Secondary text color is tuned to clear WCAG AA 4.5:1; the system `.secondary` sits
  just under that on white.

### Testing

Unit tests cover the view models (debounce, cancellation, supersession, pagination,
all five load states), the repositories (success / empty / error / contract breakage,
paging offsets), DTO decoding (missing and malformed fields, lossy arrays, URL
sanitizing), the endpoint builder (query escaping — `+` in a search term is the classic
trap), the caching decorators (hits, LRU eviction, TTL expiry, failures never cached),
and the image loader (coalescing, cache layers). Everything runs on injected stubs and
an immediate `Clock`; no network, no wall-clock waits.

There's also a small UI test suite, which the spec doesn't ask for: the happy path from
typing a search to seeing hotel cards, an accessibility audit of both screens, and a
landscape smoke test (the spec does ask for clean rendering in both orientations).
These hit the staging API, so they need a network connection.

### Accessibility

- Labels are combined where it helps: a hotel card reads as one sentence ("name, rated
  4.5 out of 5 from 692 reviews, Miami FL, Day Pass from $30"). Decorative images and
  dividers are hidden from VoiceOver.
- Dynamic Type works throughout, and at accessibility sizes the card's rating/location
  line re-flows from horizontal to stacked.
- Touch targets meet the 44 pt minimum even where the visible glyph is smaller — the
  search field's clear button, for example.

## UIKit usage (called out per the PDF)

There's no UIKit UI. A few files import UIKit for non-view reasons:

- `RPColor` uses `UIColor { traits in … }` for brand colors that need explicit
  light/dark variants, because SwiftUI has no trait-resolving `Color` initializer.
- `RPTypography` / `BrandFonts` use `UIFont` and CoreText availability checks to fall
  back cleanly when the licensed brand font isn't bundled.
- `ImageLoader` returns `UIImage` because ImageIO downsampling produces `CGImage`s.

## Known limitations / with more time

- **Brand fonts aren't committed.** Basetica is licensed, so the files stay out of the
  repo and typography falls back to system fonts at matching weights. Drop the
  `.otf`/`.ttf` files anywhere in the project folder and they're picked up at launch,
  no other changes needed.
- **Favorites are session-only.** Deliberate — the spec defines no persistence or
  account behavior. The `FavoritesStore` seam is where `UserDefaults` or backend sync
  would go.
- **Place search shows one page.** The spec fixes suggestions at 10 results. Hotels
  aren't limited this way; they paginate in batches of 30, fetching the next batch once
  scrolling comes within 10 listings of the bottom (see Pagination above).
- **Search error recovery is whole-screen.** If a search refinement fails after
  earlier results were shown, Screen 1 swaps to the error state (with retry) instead
  of keeping the stale list behind an inline banner. I picked the option that's honest
  about data freshness; with more time I'd prototype the stale-list-plus-toast variant
  and compare. (Screen 2's next-page failures recover inline via the footer retry —
  earlier pages are never torn down.)
- **No localization.** Strings are inline. All user-facing copy lives in views and
  tokens, though, so moving to a string catalog later would be mechanical.
- And with more time: snapshot tests for the design-system components, plus a stubbed
  `URLProtocol` under the UI tests so they stop depending on staging being up.
