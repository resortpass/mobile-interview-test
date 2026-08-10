# ResortPass — iOS take-home

Two screens: an autocomplete place search, and the hotels available at the selected place.

**The brief, transcribed and annotated with what was done about each part, is in [`REQUIREMENTS.md`](REQUIREMENTS.md).** This document explains the decisions behind it.

**iOS 16.4** — the deployment floor, on an iPhone 11:

| Idle | Suggestions | Recents | Listing |
|---|---|---|---|
| <img src="Docs/screenshots/ios16-1-idle.png" width="190"> | <img src="Docs/screenshots/ios16-2-suggestions.png" width="190"> | <img src="Docs/screenshots/ios16-3-recents.png" width="190"> | <img src="Docs/screenshots/ios16-4-listing.jpg" width="190"> |

**iOS 26** — the same build on an iPhone 17 Pro, where `.searchable` adopts the system's bottom search field with no change on our side:

| Suggestions | Recents | Listing |
|---|---|---|
| <img src="Docs/screenshots/ios26-1-suggestions.png" width="190"> | <img src="Docs/screenshots/ios26-2-recents.png" width="190"> | <img src="Docs/screenshots/ios26-3-listing.jpg" width="190"> |

> **Note on the brief.** The [repository README](https://github.com/resortpass/mobile-interview-test) describes the **Flutter** track (`flutter_bloc`, `get_it`, Android + iOS); the PDF describes the **native iOS** track. Both agree on the endpoints, the two screens, the 500 ms debounce, cancellation and the state handling, and differ only on the framework. This implements the PDF.

## How this was built

**This was written with [Claude Code](https://claude.com/claude-code), and I would rather say so than have you wonder.**

The division of labour, stated plainly: **I designed and directed it — the assistant implemented, researched the options and did the empirical work, and I corrected its proposals where they were wrong.** Every decision argued in this document is one I made and can defend in a review.

Concretely, the architecture is mine: the layer boundaries and module topology, the normalised storage schema, keeping wire types inside their client, the portrait-only call, and what does and does not belong in a design system. Several of those arrived as corrections — the first attempt at storage was an encoded blob on one column, the first attempt at the client boundary smuggled the selected place through `decoder.userInfo`, the first attempt at colours was an asset catalogue that silently blanked every screen outside Xcode. Reviewing an implementer that produces plausible code quickly is a real skill, and it is most of what this repository records.

The assistant's own contributions are worth naming too, since pretending otherwise would be the same dishonesty in the other direction: the `Transport`/`Request` seam, request-identity stub matching, the page-reconciliation policy, `eachStore` dual-backend testing, and `RenderCheck`. It also did the diagnostic work — weak-linking SwiftData for iOS 16, isolating a `NavigationStack` root bug on 16.4, finding that `ViewThatFits` never picks the narrow branch with a `Spacer` in the wide one.

Two things in the networking layer were joint and are worth splitting fairly. **Get** came up as a suggestion, but the decision to adopt it was mine, after weighing it against `URLSession` directly and Alamofire — the comparison is in [Networking](#why-get) — and after checking it would carry a decoding strategy through `decoder.userInfo`, which is why the seam looks the way it does. **`@Resilient`** is my own, carried over from earlier work and adapted here: the strategy is read from `decoder.userInfo` so one decoder configures a whole request, and each failure is logged with its index and coding path.

The clearest example of how the loop actually worked: asking *"how do relationships get mapped when saving?"* surfaced a silent data-loss bug — listing rows were being dropped whenever a hotel was not already stored. The code was written, tested and believed correct. One question found it.

[`CLAUDE.md`](CLAUDE.md) is included deliberately — it is the project's instruction file, and it is the most honest artefact here. It holds the conventions the code follows, the workflows that keep it building, and the findings that cost real time to establish: that a SwiftPM asset catalogue silently resolves to nothing outside Xcode, that SwiftData does not preserve to-many order, that a batch delete cannot cascade into non-optional relationships, that `ViewThatFits` never picks the narrow branch if a `Spacer` is inside the wide one. Written down, each of those is a paragraph; rediscovered, each is an afternoon.

Alongside it, `.claude/skills/` holds the procedures rather than the facts — `verify` (the full sweep), `add-feature`, `add-component`, `debug-ios16`. The division is deliberate: `CLAUDE.md` is what is always true of the project, a skill is how to do one job in it, and neither repeats the other.

Worth reading if you want to see how the work was actually directed rather than only its output. The same file makes the codebase cheaper for the *next* person, human or otherwise, which is the argument for keeping it in the repository rather than in a chat log.

---

## Running it

Open `ResortPass.xcodeproj` and run the **ResortPass** scheme. Every package is local and resolves on open — no setup beyond `git clone`.

Two more schemes run a single screen on a simulator, with no other feature compiled into them:

| Scheme | What it does |
|---|---|
| `ResortPass` | The app |
| `DetailsPreview` | Boots straight into the hotel listing on a stubbed repository |
| `SearchPreview` | Boots straight into search — debounce and keyboard live — on stubbed data |

To work on one feature with nothing else in scope at all, open its package directly — `open Features/Details/Package.swift` — which gives you the library, its tests and its previews. (SwiftPM has no iOS application product, so the preview *apps* only run from the project.)

The project is generated from `project.yml` ([XcodeGen](https://github.com/yonaskolb/XcodeGen)). Regenerate with **`./generate.sh`**, not `xcodegen generate` directly: XcodeGen supports only one navigator group for local packages, so a second step splits `Features/` from `Packages/`, and the script also clears stale package build state, which otherwise fails the next build after a rename.

---

## Project structure

```
Features/       App                 composition root + navigation
                Search              screen 1: view, view model, previews
                Details             screen 2: view, view model, previews
Packages/
  Domain/       Models              domain types — no dependencies at all
                Repositories        data orchestration: cache + network
  Services/     Clients             typed API clients
  Core/         Networking          Request/Transport seam (+Get, logging, test support)
                Storage             Store seam (+SwiftData backend, factory)
                ResilientDecoding   @Resilient decoding
  DesignSystem/                     tokens, components, image loading (+Nuke)
PreviewApps/                        one tiny app per feature
```

### Why `Features/` is separate from `Packages/`

They answer different questions. `Features/` is *what this product does* — screens, and the coordinator that wires them together. `Packages/` is *what it is built from* — layers that would survive a redesign, and that a second product could adopt unchanged.

The split is worth the extra folder because the two evolve at different speeds and for different reasons. A feature changes when the product changes; a layer changes when a technical decision changes. Keeping them apart also makes the dependency direction obvious at a glance: **features depend on layers, never the reverse, and never on each other.**

### Why so many packages, rather than folders in one target

Folders are a convention; packages are enforcement. Four things follow from that:

- **Boundaries that cannot be crossed by accident.** `SearchFeature` cannot import `DetailsFeature`, because it does not depend on it. That is not a code-review rule anyone has to remember — it does not compile. The `Place` that crosses between them goes through an `onSelect` closure and the coordinator, which is the entire coupling between the two screens.
- **`Models` depends on nothing.** Not on networking, not on decoding, not even on `ResilientDecoding` — resilience is a property of *parsing this API*, so it lives in the client. Anything depending on `Models` therefore drags in nothing else.
- **Isolation while working.** Opening `Features/Details/Package.swift` builds and tests that feature and its seven transitive dependencies — against 52 dependency edges for the whole app graph. A layer's test suite runs in under a second because it is not linked to a UI.
- **Substitution at the seams.** Each `…Live` target is separate from its interface: `SearchClient` holds the type and its stub and depends only on `Models`; `SearchClientLive` holds `live(_:)` and is the only thing that pulls in networking. A feature links the interface, never `Live`, so no screen can accidentally reach the network directly.

### The dependency rules

```
Features  ──▶  Repositories  ──▶  Clients   ──▶  Networking
    │               │                 │
    └──▶ DesignSystem                 └──▶ ResilientDecoding
                    └──▶ Storage
    all ──▶ Models (which depends on nothing)
```

- Dependencies point inward; nothing in `Core` knows a feature exists.
- **Wire-shaped types never leave their client.** `HotelsPage` — the actual API response — is internal to `HotelsClientLive` and mapped by hand before returning; callers see `Models` types.
- Third-party code is confined to one target each: Get to `NetworkingGet`, Nuke to `DesignSystemNuke`. Swapping either means writing one conformer, not a sweep.
- SwiftData is confined to `StorageSwiftData` and never leaks a `@Model` type outward.

---

## State management

MVVM with `ObservableObject`, strictly one-way: intents in, a single `Equatable` state enum out.

Each screen is split in two: `SearchView` owns the model and the search field; `SearchContent` is a **pure function of the state**, with no model, no repository and no clock. That split is what makes every state previewable, renderable in a test, and assertable directly:

```swift
enum State: Equatable { case recents([Place]), loading, results([Place]), empty, failed(Failure) }
```

`Failure` is a classification — `.offline`, `.timedOut`, `.server`, `.unknown` — not a message. The model decides what went wrong; the view decides how to word it. That keeps wording localisable and state comparable, and it is why the error path is unit-testable at all.

### What else was considered

The brief says the pattern is my choice as long as data flow is unidirectional and testable, so the question is which option clears that bar at the lowest cost for **two screens that share no state**. In dependency order, cheapest first:

**Plain SwiftUI — `@State` in the view, `.task` for effects.** The cheapest thing that could work, and it is genuinely tempting for two screens. It fails on the requirement that actually has teeth here: debouncing and cancellation. Proving that five keystrokes produce one request means owning a `Task`, cancelling it, and asserting on what the repository saw — and if that logic lives in a view body, testing it means rendering a view and driving it through the UI. There is also a subtler trap: `@State` in a row inside a `LazyVStack` is discarded when the row is recycled, which is exactly why the favourite heart forgets itself. Fine for local UI state, not for a screen's lifecycle.

**MVVM with `@Observable`.** What I would write if the deployment target allowed it — less boilerplate than `ObservableObject`, and finer-grained invalidation. It is iOS 17+, and the brief sets iOS 16.0. Maintaining both — `@Observable` behind an availability check with an `ObservableObject` fallback — means two view layers for one screen apiece, which is more code and more risk than the boilerplate it saves. The moment the floor moves to 17 this is a mechanical change: the state enum, the intents and the tests are untouched.

**A hand-rolled Redux/MVI store** — one `Store<State, Action>` with a `reduce` function, no library. This is the option I think people reach for too readily. It buys the same unidirectional flow the current design already has, and charges for it in indirection: every intent becomes an action case, every effect becomes a plumbing decision you now own, and cancellation, debouncing and effect lifetimes are all yours to get right. TCA exists precisely because that plumbing is hard to get right, so hand-rolling it means taking TCA's ceremony without TCA's answers. If the app needed it, I would take the library rather than the homework.

**The Composable Architecture.** TCA earns its cost through composition of shared state, exhaustive testing of transitions, and a dependency system. This app has two screens that share no state whatsoever — the only thing crossing between them is a `Place` in a closure. There is nothing to compose, so the reducer indirection, the dependency in the graph, and the knowledge it demands of every reader would be paid for machinery with nothing to hold. The properties it is usually bought for are already here: one-way data flow, `Equatable` state asserted directly, effects behind injected closure clients, and `.stub` / `.failing` doing what `@Dependency` would. The debounce-and-cancel test proves the exact behaviour `.debounce` would give, in a plain `Task`.

**VIPER, or Clean Architecture with a use-case layer per operation.** Both add layers whose job is already done: `Repositories` *is* the use-case layer — `refresh`, `loadNextPage`, `recordSelection` are use cases with the orchestration inside them. Adding a presenter and an interactor per screen on top would be ceremony measured in files, not in decisions removed.

**Combine.** The brief calls it acceptable where it is the better tool and warns against it as a default, and I agree with both halves. Its classic win here is `debounce` on a text stream — but that is one `Task.sleep` plus cancellation, and using Combine for it would mean a second concurrency model alongside `async/await`, bridged at every boundary. Not worth one operator.

**Views reading SwiftData directly with `@Query`.** Worth mentioning because it is the shortest path on paper and it does not work: `@Query` is a SwiftUI `DynamicProperty`, so it cannot live in a view model — put it in a class and it silently never updates. It is also iOS 17+. Observation goes through the `Store` seam as an `AsyncStream` instead, which has the side benefit of working identically on both storage backends.

### What would change the decision

Nothing here is a stopgap. The current shape is stable, fully testable, and will hold for the foreseeable future: state is one `Equatable` enum, effects sit behind injected clients, and both screens are covered by tests that run offline in under a second. Adding a third screen costs a package and changes nothing about the others.

What I would not claim is that it scales indefinitely. TCA's value is cumulative rather than immediate — it does little for two independent screens and a great deal for twenty interdependent ones. The point where it starts paying is reasonably well defined: state genuinely shared across surfaces (a favourites store read by a listing, a search screen and a profile tab), deep-linking into arbitrary navigation states, or enough people in the codebase that one uniform pattern beats each engineer's local judgment. Past that line the things it hands you — exhaustive testing of transitions, dependency overrides at any depth, navigation as data — stop being ceremony and start being the reason the codebase is still tractable.

The migration is not a rewrite, which is the main reason I am comfortable deferring it. The pieces already map onto it: the state enum becomes `State`, the intent methods become `Action` cases, the injected closure clients become `@Dependency` values essentially unchanged, and the `…Content` views — pure functions of state — do not move at all. What changes is who owns the mutation, and that is a per-screen change rather than a global one, so it can be done one feature at a time with the rest of the app untouched.

So the honest position: this is the right call for the app as briefed, and I would revisit it when the second of those triggers appears rather than the first — one shared store is worth handling by hand, two is the signal.

---

## Networking

Five targets, each with one job:

| Target | Responsibility |
|---|---|
| `Networking` | `Request<Response>`, `Transport`, `URLRequestBuilder`, and a cURL representation of any request |
| `NetworkingGet` | The only target that imports [Get](https://github.com/kean/Get) — one `Transport` conformer |
| `NetworkingLogging` | Request/response logging, as an opt-in decorator |
| `NetworkingTestSupport` | `StubTransport`, `StubURLProtocol`, request-identity matching |
| `ResilientDecoding` | `@Resilient` — drop or replace malformed elements |

**Why Get.** Three candidates, and the middle one won on size rather than features.

`URLSession` directly is the honest baseline and the one I would reach for in a smaller app — but "directly" means writing the handling code yourself: composing URLs and query items, encoding bodies, setting headers, checking status codes, mapping transport failures, decoding, and doing all of it identically in two clients. None of it is hard; all of it is code to write, review and keep correct, and none of it is the part of this exercise worth reading.

Alamofire goes too far the other way. It is a large surface for two endpoints, much of it — interceptors, retriers, request adapters, multipart, reachability — solving problems this app does not have, and its shape still carries its pre-`async/await` history. Adopting it would mean a reviewer taking on a framework's concepts to follow two `GET`/`POST` calls.

[Get](https://github.com/kean/Get) sits between them: a small, `async/await`-native client that removes exactly the boilerplate above and adds no vocabulary of its own. It also carries the decoder through, which matters here — `@Resilient` reads its strategy from `decoder.userInfo`, so a client can configure resilience for a whole request rather than per model. It is also the same author as Nuke, which the image layer uses; one vendor to track rather than two.

**And why behind a seam.** Clients depend on `any Transport` and never on Get, so the dependency is one file deep and the decision above is reversible for the cost of one conformer. I verified the actor is not a bottleneck (five concurrent 200 ms calls finish in 206 ms) and that `URLSession` still honours `ETag`/`Cache-Control` (304 → cached body) and `Set-Cookie`, with a test against a real in-process HTTP server.

**Resilient decoding.** `@Resilient` drops or replaces malformed elements rather than failing the whole response, logging each failure by index and coding path. A malformed hotel costs that row, not the page. `.convertFromSnakeCase` maps the API's keys, so models carry no `CodingKeys`.

**Stubs match on request identity.** A stub answers only the request it declares exactly — method, path, sorted query, canonical JSON body — and anything else fails the test with the cURL of the unexpected call. The real request-building and decoding path runs; nothing is mocked out.

---

## Storage and caching

`Store` is a small seam over persistence of domain values: save, fetch, element, observe, delete. `SwiftDataStore` backs it on iOS 17+, `InMemoryStore` below that. The SwiftData schema is normalised — a hotel is one row, shared by every place that lists it, and `distance` lives on the place↔hotel pairing because it is a fact about the *search*, not the hotel (the same Ritz-Carlton is 4.39 mi from Miami and 0.05 mi from Miami Beach).

Search is deliberately **not** cached: the endpoint is Algolia-backed, with typo tolerance and server-side ranking that no local predicate reproduces (`newprot` returns *Newport Beach*). Hotels are cached, because that screen paginates and is re-entered from recent searches.

### Merging pages in the repository, not the store

The screen behaves like a fetched-results controller: the view never handles a page, it re-renders from one emission carrying the whole listing, and loading page two emits all four hotels at once. Where that merge is *computed* is the trade-off. `NSFetchedResultsController` gets it free because a listing there is a live query over rows. Here a listing is a stored value, so the repository merges explicitly (`reconcile`) before the write, and the store re-emits the result.

That shape is forced by iOS 16, which has no `@Model`, no fetch request and no controller: `InMemoryStore` cannot run a query, so "the current listing" has to be a value someone computed. Deriving it above the `Store` seam keeps both backends dumb and identical — every repository test runs against both to prove no layer above can tell them apart. It also puts the policy where it belongs: *if the head of a refresh still matches what is stored, the tail is still trustworthy and a page the user already scrolled to survives; if the ranking moved, the stale tail is dropped.* That is a fact about this API's ranking, not about persistence. The cost is a merge step a query-backed store would not need, and a `save` that overwrites rather than appends — deliberate, since an appending `save` could never remove a hotel that dropped out of the results.

---

## Design system

`DesignSystem` owns the tokens — `Palette`, `Spacing`, `Radius`, `Size`, `Typography` — and the drawing primitives built from them: `RatingStars`, `RemoteImage`, `HighlightedText`, `EmptyState`. No feature contains a literal colour, padding or font size.

Anything naming a domain concept stays with the feature that owns it, however generic it looks — `FavoriteButton` lives in `DetailsFeature`, because "favourite a hotel" is product vocabulary, not a drawing primitive. Things move up when a second feature needs them, not in anticipation.

Every colour has a light and a dark value; the type scale is expressed in system text styles so Dynamic Type keeps working. Each component file carries its own previews at the bottom, covering what breaks it: the empty value, the longest string, the largest accessibility text size, dark mode.

### Where UIKit is used, and why

The brief asks for this to be called out. SwiftUI draws everything, and **no feature imports UIKit.** It appears in exactly four places, all inside `DesignSystem`'s bridging layer, each behind `#if canImport(UIKit)` with an AppKit counterpart:

| Site | API | Why SwiftUI alone cannot |
|---|---|---|
| `Theme/Palette.swift` | `UIColor { traits in … }` → `Color(uiColor:)` | see below |
| `ImageLoading/ImageLoading.swift` | `PlatformImage = UIImage`, `Image(uiImage:)` | `Image` cannot be constructed from `Data` |
| `ImageLoading/URLSessionImageLoader.swift` | `UIImage(cgImage:)`, `UIScreen.main.scale` | ImageIO's downsampling decoder returns a `CGImage`; SwiftUI has no decode-at-size API |
| `Previews/PreviewImageLoader.swift` (DEBUG) | `UIGraphicsImageRenderer` | drawing a placeholder bitmap |

**The colour one is worth explaining, because the obvious alternative is a trap.** SwiftUI has no API for building a light/dark colour *in code* before iOS 17 (`Color(light:dark:)` does not exist), so the options are a `UIColor` dynamic provider or an asset catalogue. An asset catalogue is the instinctive answer — and it silently breaks the builds the tests run in.

`swift build` does not run `actool`. A `.xcassets` in a SwiftPM target is copied into the resource bundle **unprocessed**, so `Color("Background", bundle: .module)` resolves to nothing — and a colour that fails to resolve renders as nothing rather than failing to build. This project shipped that bug for an hour: every screen rendered blank, with no error anywhere, in exactly the CLI builds the tests use, while Xcode compiled the same catalogue correctly and looked fine. Defining the palette in code costs a few more lines and is correct in every build. There is now a test that resolves every colour in both appearances and asserts text contrasts with its background, so a blank palette fails loudly instead of silently.

---

## Image loading and caching

`RemoteImage` loads through an `\.imageLoader` environment value. The app injects [Nuke](https://github.com/kean/Nuke) from `DesignSystemNuke` — memory and disk caching, coalesced requests, decoding off the main thread — and `DesignSystem` never imports it, so swapping to Kingfisher or to a hand-rolled `URLCache` loader is one conformer. Previews and tests inject a loader that draws a deterministic gradient, so they are offline and stable, and **no sample photos ship**.

`RemoteImage` also measures its own box and asks for that size, so a photo is decoded at the size it is drawn — a decoded bitmap costs width × height × 4 bytes regardless of how well the JPEG compressed. The numbers are worth stating, because they are less flattering than the technique sounds: a card spans the full width (~358 pt), so it needs 716 px at 2× and 1074 px at 3×, and the API's photos are 1111 × 740. Downsampling therefore **halves** the cost on a 2× device (3.3 MB → 1.5 MB per photo) and does **nothing** on a 3×, where the source is already smaller than the card wants. The decoder never upscales, so one code path is correct on both — and the tests assert exactly that, including the case where it does not help.

The API also ships pre-sized variants (`results_` at 478 px, `details_` at 560 px, against 1111 px for the full asset — 71 KB and 95 KB against 272 KB). They are **too small for this card** at any modern scale factor, so the full asset is the right download here; they would be the right choice for a compact or grid layout, and the model does not currently carry them.

---

## Dependency injection

Constructor injection, and nothing else. One `Composition` builds the graph — transport, store, clients, repositories — and hands each screen the repository it needs. There is no container, no registration, and no property-wrapper indirection to step through when reading a call site. A test swaps in `.stub(…)` by passing it.

That is the right size for two screens with one graph and one lifetime. **What would change as the product grows:**

- **Dependencies needed by many surfaces** (analytics, feature flags, a session) do not want to be threaded through every initialiser. The next step is a single `Environment`-style value carrying them, injected once at the root — SwiftUI's `EnvironmentValues` for view-level concerns, or one `Dependencies` struct passed to `Composition` for the rest. Both keep the graph explicit and greppable, which a service locator does not.
- **Multiple lifetimes** (per-session, per-flow) push toward a small factory per scope rather than a global container: `Composition` becomes `AppComposition` plus a `SessionComposition` owning anything invalidated by logout.
- **A tool** becomes worth it when overrides are needed *deep* in the tree and threading them through would touch dozens of initialisers. That is a real threshold, and it is not reached here; adopting one now would add indirection with nothing to show for it.

When that threshold does arrive, my strong preference is **not** to reach for a dedicated DI library. The pressure that makes you want one — many surfaces needing the same dependency, overrides deep in the tree, per-scope lifetimes — is very nearly the same pressure that makes [TCA worth adopting](#what-would-change-the-decision): shared state, deep-linkable navigation, uniformity across a team. They tend to arrive together, because they are symptoms of the same thing, which is a graph that has outgrown being held in one head.

Picking Factory or Swinject at that moment solves a third of the problem and leaves you assembling the rest — a DI container, plus whatever you settle on for shared state, plus a navigation abstraction, plus a testing story for effects — from libraries that were not designed to fit together. TCA's `@Dependency` is not a separate concern bolted on; it exists because reducers need substitutable effects, and it comes with the state model, navigation-as-data and the testing tools already agreeing with each other. Adopting one coherent thing beats accumulating three that nearly fit.

So the honest sequencing: constructor injection until it hurts, then an `Environment`-style value or per-scope factories, which cover a surprising amount of growth on their own — and if *those* stop being enough, that is the signal to move the whole architecture rather than to buy a DI container and keep everything else as it is.

---

## Orientation and devices

**The app is locked to portrait, which is a deliberate disagreement with the brief**, which asks for both orientations. The reasoning:

The design is a single column of large 4:3 photo cards. In landscape on a phone the viewport becomes short and wide, and that same single column gets a viewport barely taller than one card — so you see roughly one result at a time, scrolling continuously, with the search field taking a disproportionate share of the height once the keyboard is up. Supporting the orientation would not be hard; it would just be worse. Shipping a rotation that degrades the experience is not the same as supporting landscape, and "it rotates" is a weaker outcome than "it is designed for the shape it is in".

Doing it properly means a different layout, not a free one: a grid on the wide axis, or a split view with the list beside the content. That is a design decision, and there is no mock for it. I would rather raise that than ship the degraded version quietly.

**If you want landscape anyway**, in order:

1. In `project.yml`, change `INFOPLIST_KEY_UISupportedInterfaceOrientations` on the `ResortPass` target from `UIInterfaceOrientationPortrait` to `"UIInterfaceOrientationPortrait UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight"`, and the same in the shared `previewAppSettings` anchor used by the two preview apps.
2. Run `./generate.sh`.
3. Make the listing adaptive: in `HotelsContent.listingList`, swap `LazyVStack` for `LazyVGrid(columns:)` with a column count derived from the horizontal size class — one in compact, two or three in regular — so a wide viewport shows several cards rather than one.
4. Reconsider `Size.cardImageAspect` (4:3) for the wide layout; something shorter, like 16:9, keeps more rows on screen.
5. Add previews and render checks at landscape width. `RenderCheck.colours(of:width:height:)` takes explicit dimensions, so `width: 812, height: 375` asserts the layout does not collapse. (Those tests existed and were removed when portrait was locked; reinstating them is a few lines.)
6. Check the search screen with the keyboard up in landscape, which is where the empty and error states are squeezed hardest.

**iPad is not supported**, per the brief: `TARGETED_DEVICE_FAMILY = 1`, verified in the shipped `Info.plist` (`UIDeviceFamily [1]`). An iPad will still run it in iPhone compatibility mode — that is the platform's behaviour for an iPhone-only app and cannot be switched off — which is the intended outcome, since there is no design for a larger canvas and inventing one would be guessing.

---

## Accessibility and internationalisation

**Accessibility.** The hotel card is one element rather than six fragments, so a reader hears the hotel rather than each piece of the line under it. Decorative imagery — the photo, the row's pin or building glyph — is hidden. The rating is one element with a spoken label ("Rated 4.7 out of 5") rather than five stars announced separately. The heart is a labelled button with an `isSelected` trait and a 44 pt target. Section headers carry the header trait, loading states announce themselves, and glyphs scale with Dynamic Type via `@ScaledMetric`.

Dynamic Type needed real layout work, not just scaling: stars cap at 20 pt so five of them cannot crowd the rating, review count and location off the line they share; the hotel name wraps to three lines; and the detail line switches from a row to a stack via `ViewThatFits` when the text outgrows the width. That last one needs no `Spacer` inside the candidates — a spacer compresses to nothing, so `ViewThatFits` concludes the wide row always fits and never reaches for the stacked one.

**Internationalisation.** Every string goes through `Localizable.strings` in each package's `en.lproj`. Prices are formatted with `.currency(code:)` rather than a symbol glued to a number, because the latter is right in exactly one locale: the symbol trails the amount in `fr-FR`, the grouping separator differs in `de-DE`, and the space between amount and symbol is non-breaking so the price never wraps mid-value. Five tests pin that, one of which failed first on `"1.250 €"` vs `"1.250 €"` — identical on screen, different bytes.

Known gaps: English only, so no pseudo-locale or RTL pass has been done — the layout uses leading/trailing throughout and should mirror, but that is untested. Distance ("4.4 mi") arrives from the API as text, so a metric reader gets miles.

---

## Testing

**128 tests, all offline**, run per package with `swift test`.

| Package | Tests | Focus |
|---|---|---|
| Networking | 42 | request building, cURL round-trip, caching headers, cookies, concurrency |
| Storage | 26 | relationship mapping, cascades, ordering, upsert, both backends |
| Search | 15 | debounce, cancellation, failure classification, render, localisation |
| Details | 13 | paging, currency formatting across locales, render, localisation |
| Repositories | 11 | reconciliation end-to-end, on both store backends |
| Clients | 7 | request identity, resilient decoding |
| DesignSystem | 6 | palette resolution and contrast, downsampling, localisation |
| ResilientDecoding | 5 | drop and replace strategies |

Three things are worth calling out about the approach:

- **Anything touching a `Store` is tested against both backends** via `eachStore` — the plain in-memory store iOS 16 falls back to, and SwiftData's in-memory container from 17 on. They persist a graph very differently (one keeps the value as given, the other shreds it into rows and rebuilds it), and no layer above `Store` may be able to tell which one it got.
- **Render checks, not snapshots.** `RenderCheck` draws a view and counts the distinct colours it produced. There are no reference images to regenerate when a font changes, but it catches the failure a state assertion cannot see: a screen that renders blank. Both bugs it was written for were real — a palette resolving to nothing, and a localised key rendering as itself.
- **Localisation is asserted, not assumed.** Every key a screen uses is checked to resolve to something other than its own name, because a missing one reaches the user as `hotels.card.from %@` with no error anywhere. That shipped once.

Pixel-accurate snapshot tests are the obvious next addition, via [swift-snapshot-testing](https://github.com/pointfreeco/swift-snapshot-testing), which also gives view-hierarchy and text strategies. Nothing architectural is in the way: `SearchContent` and `HotelsContent` already take a state value and nothing else, which is exactly the shape a snapshot test wants. Note that `ImageRenderer` draws a `ScrollView` as an empty box, so they would target the inner stacks (`Suggestions`, `HotelCards`), as the render tests already do.

It is worth being precise about what a different architecture would and would not buy here, because the two are easy to conflate. Snapshot testing is **orthogonal to the architecture** — swift-snapshot-testing is a separate library from TCA, works with any pattern, and would slot into this codebase unchanged. What TCA adds is a different axis: `TestStore` asserts *state transitions* exhaustively — every action, every mutation, every effect either accounted for or the test fails — which is a stronger guarantee than "the state ended up equal to what I expected".

That guarantee is worth little for a five-case enum driven by three intents, and worth a great deal once a screen has twenty actions and effects that feed each other. So the testing argument tracks the same curve as [the architecture one](#what-would-change-the-decision): as features accumulate, the exhaustiveness stops being ceremony and starts catching the transitions nobody thought to assert. Until then, `Equatable` state compared directly says the same thing with less machinery.

---

## Known limitations, and what I'd do next

- **Favourites are not implemented.** The heart toggles its own local state and nothing else — no persistence, no API call, no effect on anything, and it resets when the row is recycled. It is in the Figma, is not in the requirements, and has no endpoint. It is drawn so the card matches the design; **it should not be read as a working feature.** Making it real means a store-backed set of hotel ids and, ideally, an endpoint to sync with.
- **iOS 16 has no persistent store.** SwiftData is 17+, so 16 falls back to in-memory: the cache is correct, just cold on every launch. The fix is a Core Data backend behind the same `Store` seam — the two can even share one store file, since SwiftData is built on the Core Data stack and `NSManagedObjectModel.makeManagedObjectModel(for:)` derives a model from `@Model` types — but that means maintaining two schema definitions in lockstep, for a cache. Out of scope; the seam is what makes it contained.
- **An iOS 16.4 platform bug worth knowing about.** A `NavigationStack` whose *root* is a state-driven screen never re-renders it: the model updates, `body` runs with the new state, and the old content stays on screen. Bisected against a preview app — not the `ProgressView`, not branch identity, not timing. Pushing through `navigationDestination` works, which is what the app does, so the app is unaffected. Documented so nobody re-derives it.
- **No linting or formatting automation.** The conventions in `CLAUDE.md` — header shape, spacing around declarations, `guard` bodies on their own line, no force-unwraps — are currently held by review and by a small reflow script, which is exactly the sort of thing that decays. [SwiftLint](https://github.com/realm/SwiftLint) with a checked-in `.swiftlint.yml` and a build phase would make most of them mechanical (`force_unwrapping`, `line_length`, `vertical_whitespace`, `file_header`), and SwiftFormat would handle the rest. That is the first thing I would add to a team version of this: a rule enforced by a tool costs one conversation, a rule enforced by reviewers costs one per pull request.
- **No pixel snapshot tests** — see above.
- **No pagination on search.** The endpoint supports `offset`, but the design is a suggestion list, not a scrollable result set.
- **Accessibility has had no device pass** with VoiceOver, and contrast ratios are eyeballed rather than measured.
- **Anything that enumerates Objective-C classes crashes on iOS 16.** `objc_copyClassList` realises every class, including the `@Model` types, and with SwiftData weak-linked their metadata completion resolves to null — `SIGSEGV` at `pc = 0x0`. `@available` does not help: it stops *our* code calling in, not the runtime realising the class. Nothing in the app does this, so the app is unaffected, but XCTest does it on bundle load, so an iOS 16 test bundle containing those types dies at startup. Any SDK that walks the class list — crash reporters, analytics, reflection-based DI — would hit the same wall; the fix then is loading the `@Model` types from a separate bundle rather than static-linking them.
- **Fixtures live in Swift**, behind `#if DEBUG` inside `Models` and `DesignSystem`. A separate fixtures *module* was tried first and does not work: the linker pulls in the whole library and its strings survive dead-stripping — `strings` on the release binary found "Eden Roc". Only code that is never *compiled* stays out. Verified with the same grep, which now returns nothing.
