# The brief, and what was done about each part

A transcription of *ResortPass iOS Developer Interview Test* (the PDF), so the requirements can be read, linked to and diffed alongside the code. Each requirement is followed by **how it is met** and, where it matters, what was deliberately not done.

> **A discrepancy worth stating up front.** The [linked repository](https://github.com/resortpass/mobile-interview-test)'s README describes the **Flutter** track — `flutter_bloc`, `get_it`, Android and iOS. The PDF describes the **native iOS** track. They agree on the endpoints, the two screens, the 500 ms debounce, cancellation and the state handling, and differ only on the framework. This submission follows the PDF.

---

## Delivery

| Requirement | Status |
|---|---|
| Fork the repository, open **one** pull request containing all changes, including the initial Xcode project scaffolding | Ready — the history is deliberately granular for review and can be squashed into a single PR |
| 5 days from receipt | — |
| A README explaining the architecture, the rationale behind major dependency and pattern choices, and other context for reviewers (known limitations, what you'd do differently with more time) | [`README.md`](README.md) |

---

## Evaluation criteria

### Architecture and code structure

> How you structure your code, organize layers (presentation / domain / data), separate concerns, and manage module boundaries. How appropriate the architecture is for an app expected to grow significantly.

Twelve Swift packages in four layers, with the boundaries enforced by the package graph rather than by convention — a feature *cannot* import another feature, because it does not depend on it. See [Project structure](README.md#project-structure) for the layout and the reasoning.

### State management

> Driving UI from state, handling side effects, keeping views predictable and testable. Correctness, efficiency, maintainability — not which specific pattern you pick.

MVVM with `ObservableObject`, one-way: intents in, one `Equatable` state enum out. Each screen is split into a `…Content` view that is a pure function of that state, so every state can be previewed, rendered and asserted without a repository or a clock. The alternatives considered — plain SwiftUI, `@Observable`, a hand-rolled Redux store, TCA, VIPER, Combine, `@Query` — and why each was rejected here, are in [State management](README.md#state-management).

### Concurrency and API interaction

> Executing network requests, handling asynchronous work, propagating cancellation, and managing loading / success / empty / error states. Idiomatic Swift Concurrency expected.

`async`/`await` and `Task` throughout, no Combine. Cancellation is structured — a keystroke cancels the in-flight search, and a test proves five keystrokes produce one request. All four states are modelled explicitly on both screens.

### Data modeling and serialization

> Modelling API payloads as Swift types, decoding safely, handling missing or malformed fields.

Wire-shaped types never leave their client; callers get domain types. `@Resilient` drops or replaces malformed elements so one bad hotel costs a row rather than the page, with the failure logged by index and coding path.

### Dependency injection

> Wiring dependencies to keep modules decoupled and testable. Any reasonable approach.

Manual constructor injection from a single composition root. [What would change at scale](README.md#dependency-injection).

### Navigation

> Navigating between screens and passing data. Clarity, type safety, and how it would scale.

`NavigationStack` with a typed path, owned by the coordinator. Search emits a `Place` through an `onSelect` closure; the coordinator pushes the listing. Neither feature knows the other exists.

### Code readability and documentation

> Easy to read, clear and consistent naming per the Swift API Design Guidelines, meaningful comments explaining complex logic, design choices, and non-obvious decisions.

Conventions are written down in [`CLAUDE.md`](CLAUDE.md) and applied uniformly. Comments explain *why*, and several record findings that cost real time to establish — SwiftData's ordering, the asset-catalogue trap, the iOS 16.4 navigation bug.

---

## Technical requirements

| Requirement | Status |
|---|---|
| Latest stable Xcode and Swift toolchain; **iOS 16.0** minimum; Swift 5.9+ (Swift 6 mode welcome) | ✅ Deployment target 16.0, verified on an iOS 16.4 simulator. Packages are Swift 6 language mode: no `@unchecked Sendable`, no `nonisolated(unsafe)` |
| **SwiftUI**. UIKit only with clear technical justification, called out in the README | ✅ SwiftUI throughout. Four UIKit call sites, all in `DesignSystem`'s bridging layer, [justified here](README.md#where-uikit-is-used-and-why) |
| **Swift Concurrency** (`async/await`, `Task`, `AsyncSequence`). Combine acceptable where it is the better tool, but not as a default | ✅ No Combine. Debouncing is a cancellable `Task`; store observation is `AsyncStream` |
| State management: your choice, but **unidirectional and testable**, explained in the README | ✅ MVVM, one-way, explained |
| Networking: `URLSession` or a third party — justify a dependency | ✅ [Get](https://github.com/kean/Get) behind our own `Transport` seam, [justified](README.md#networking) |
| Dependency injection: any approach | ✅ Constructor injection |
| **iPhone, portrait and landscape**, latest simulator. iPad not required | ⚠️ **Deliberately portrait-only.** The reasoning, and the exact steps to enable landscape, are in [Orientation and devices](README.md#orientation-and-devices). iPad is not supported (`TARGETED_DEVICE_FAMILY = 1`) |
| **SPM** for external dependencies; CocoaPods discouraged; the project must build after `git clone` and open, with no manual setup | ✅ Two SPM dependencies (Get, Nuke). `ResortPass.xcodeproj` is committed and resolves on open |

---

## Bonus points

| Bonus | Status |
|---|---|
| **Image caching** — cache on first load, use the cached version on refresh, avoid re-downloads. Nuke / Kingfisher / SDWebImage / `URLCache` / `NSCache`, as long as the trade-offs are intentional | ✅ [Nuke](https://github.com/kean/Nuke) behind an `ImageLoading` seam, plus decode-at-display-size. [Measured, including where it does not help](README.md#image-loading-and-caching) |
| **UI/UX best practices** — organised UI components: typography, spacing, colours, corner radii; a dedicated module of tokens, reusable components, semantic light/dark colours, Dynamic Type | ✅ `DesignSystem` package: `Palette`, `Spacing`, `Radius`, `Size`, `Typography`, and primitives built from them. Light and dark values for every colour; the type scale is expressed in system text styles so Dynamic Type keeps working |
| **Testing** — unit tests around view models / use cases / networking | ✅ 128 tests, all offline. [Strategy](README.md#testing) |
| **Accessibility** — sensible labels, traits and Dynamic Type on both screens | ✅ [Accessibility and internationalisation](README.md#accessibility-and-internationalisation) |

---

## Screen 1 — Autocomplete search

> Suggests a list of places as the user types.

| Requirement | Status |
|---|---|
| **Content** — a top header containing a search bar; the body shows a dynamic list of places from the API; tapping a result navigates to Screen 2 | ✅ `.searchable` header, `SuggestionList`, selection pushes the listing |
| **Empty state** — when no results are returned for a term | ✅ Distinct from the idle state, which offers recent searches instead |
| **Error state** — when the call fails, with a way to retry | ✅ Classified (offline / timed out / server / unknown) with wording per case, and a retry that goes out immediately rather than waiting out the debounce again |
| **Search logic** — call the API with the typed terms as a query parameter | ✅ |
| **Debouncing** — a request only 500 ms after the last keystroke | ✅ `SearchModel.defaultDebounce`, injectable so tests prove it without waiting half a second per keystroke |
| **Cancellation** — cancel the previous call before starting a new one; use structured concurrency | ✅ `Task` cancellation. A test types five characters and asserts the repository saw exactly one request, for the last one |
| **Loading state** — clearly indicated while the call is in progress | ✅ |

**Endpoint**

```
GET https://staging-app.resortpass.com/api/search/places/autocomplete?terms={terms}&limit=10&offset=0
```

Implemented in `SearchClientLive`, with `limit` named `SearchResource.pageSize` rather than left as a literal. A test asserts the exact URL that goes out.

---

## Screen 2 — Hotel listings

> Hotels for the place selected on Screen 1.

| Requirement | Status |
|---|---|
| **Data source** — use the latitude and longitude of the selected place | ✅ |
| **Rendering** — a vertical list (`List` or `LazyVStack` in a `ScrollView`), clean and professional, each row surfacing hotel **name, image, rating** and the most relevant **product/price** information | ✅ `LazyVStack` in a `ScrollView`. The card follows the Figma; the price line is additional, because the brief asks for it and the mock does not show it |
| **Empty state** — no hotels for the location | ✅ |
| **Error state** — with retry | ✅ Same classification as Screen 1 |
| **Loading state** | ✅ Plus a separate indicator when paging |

**Endpoint**

```
POST https://staging-app.resortpass.com/api/search/algolia_hotels_v7

{ "location": { "latitude": 40.757, "longitude": -73.736 }, "limit": 30, "offset": 0 }
```

Implemented in `HotelsClientLive`. The response's `hotels[]`, `currency` and `total` are mapped to domain types inside the client; `HotelsPage` never leaves it. Paging uses `offset` and is driven by how many records are actually held, not by an assumed page size.

---

## Beyond the brief

Not asked for, included because they follow from the requirements above:

- **A cache with a real merge policy.** Listings are stored and observed, so re-entering a place from recent searches paints from cache and then refreshes. A refresh that agrees with what is stored keeps a second page the user already scrolled to; one whose ranking moved replaces it.
- **Recent searches** — an LRU of the last five, persisted, shown while the field is empty.
- **Per-feature preview apps** — `DetailsPreview` and `SearchPreview` run one screen on a simulator without the rest of the app.
- **Render and localisation tests** — catching the two failure modes a state assertion cannot see: a screen that draws nothing, and a localised key that reaches the user as its own name.

## Deliberately not done

- **Favourites do not work.** The heart toggles, and that is all it does — no persistence, no API. It is in the Figma, is not in the requirements, and there is no endpoint for it. It is drawn so the card matches the design; it should not be read as a feature.
- **Landscape** — see [Orientation and devices](README.md#orientation-and-devices).
- **Search pagination** — the endpoint takes `offset`, but the design is a suggestion list, not a scrollable result set.
- **A persistent store on iOS 16** — SwiftData is iOS 17+, so 16 keeps the same cache in memory. The seam makes a Core Data backend a contained change; it is not written.
