# ResortPass take-home — working agreement

Two screens: autocomplete place search → hotels at the selected place. Fork of `github.com/resortpass/mobile-interview-test`, built to the **native iOS** brief (the repo README describes the Flutter track — the PDF is authoritative; the discrepancy is called out in `README.md`).

Hard requirements: **iOS 16.0+**, SwiftUI, Swift Concurrency, SPM, 500 ms debounce, cancel-the-previous-request, empty/error/loading states, iPhone portrait + landscape.

## Start here

**What this is.** A take-home for ResortPass: two screens — autocomplete place search, then the hotels at the selected place — against a live staging API. iOS 16.0 minimum, SwiftUI, Swift Concurrency, SPM. Twelve local packages; no backend of ours.

**The documents, in the order they answer questions:**

| Document | Answers |
|---|---|
| `REQUIREMENTS.md` | *What must this do?* The brief, annotated with what was done about each part. The source of truth for scope — do not infer requirements from the code. |
| `README.md` | *Why is it like this?* Every decision and its reasoning, written for a reviewer. Anything argued there must stay true of the code; if you change a decision, change the paragraph. |
| This file | *How do I work in it?* Conventions, workflows, and findings that cost real time. Several sections exist because the obvious approach is wrong. |
| `.claude/skills/` | *How do I do a specific job?* Step-by-step procedures — see below. |

**The skills, for jobs rather than facts:**

- `verify` — the full sweep: every package's tests, both ends of the deployment range, the release-build leak check. Run before claiming anything works.
- `add-feature` — adding a screen as its own package: layout, target split, project wiring, preview app, tests.
- `add-component` — adding or changing a `DesignSystem` primitive: where it belongs, tokens, previews, the tests that catch a blank render.
- `debug-ios16` — behaviour that differs on iOS 16, and ruling out stale build state before blaming code.

**Two habits this project is strict about.** Verify before claiming: run the sweep, read the output, quote failures. And measure before asserting: the palette, the downsampling maths and the debounce logging were each confidently wrong until checked. Measuring is cheap here; guessing has cost hours.

Verify before claiming. Run the sweep, read the output, and quote failures. Several "bugs" in this project were stale build artefacts, and several confident statements were wrong until measured — the palette, the downsampling maths, the debounce logging. Measuring is cheap here; guessing has cost hours.

## Style

Naming and API shape follow the [Swift API Design Guidelines](https://www.swift.org/documentation/api-design-guidelines/), which the brief names explicitly. Formatting and the mechanical rules come from [SwiftLint's rule directory](https://realm.github.io/SwiftLint/rule-directory.html) — its default rule set, plus `file_header`, `force_unwrapping`, `explicit_init` and `sorted_imports` as opt-ins. The config is not in the repo yet; adding `.swiftlint.yml` and a build phase is the first item in *what I'd do next* in `README.md`.

Until it lands: **match the surrounding file.** Do not invent a convention, and do not restate one here — a rule that lives only in a document is a rule enforced by argument.

What is project-specific, and would not come from a style guide:

- **File header** — this shape exactly, which `file_header` can enforce once configured:

```swift
//
//  FileName.swift
//  ModuleName
//
//  Copyright © 2026 Valerii Lider. All rights reserved.
//
```

- **One data struct per file. One view per file**, with that view's previews at the bottom of the same file behind `#if DEBUG` — never a separate `…Previews.swift`, so the preview is in front of you while you edit the view. A type used by exactly one other type may be nested inside it instead.
- **Imports** go directly after the header, never mid-file. A guarded import goes inside `#if canImport(...)` at the top; repeating `#if … #endif` several times in one file is fine and preferred over a stray import further down.
- **Errors** are nested in the type that raises them and named `Error: Swift.Error`, so the call site reads `HotelsClient.Error.unimplemented`.
- **No force-unwrapping in production code**, and no `@unchecked Sendable` or `nonisolated(unsafe)` — strict Swift 6 concurrency, no escape hatches.
- **Comments** are minimal and current: `///` on declarations, `//` only inside bodies. A comment explains what the *next line* is. No comments narrating a conversation, and none left to drift out of date — delete them instead.
- **Naming** — one word per concept (`stub`, never `stub`/`mock`/`fake` mixed). Prefer `package` over `public` when a symbol only crosses targets inside its own package.

## Architecture

The app's screens live under `Features/`, the reusable layers under `Packages/`:

```
Features/       App                 composition root + navigation
                Search, Details     one package per screen: view + view model
Packages/
  Domain/       Models              domain types, no dependencies at all
                Repositories        data orchestration
  Services/     Clients             typed API clients
  Core/         Networking          Request/Transport seam (+Get, logging, test support)
                Storage             Store seam (+SwiftData backend, factory)
                ResilientDecoding   @Resilient decoding
  DesignSystem/                     tokens, components, image loading (+DesignSystemNuke)
```

Rules that hold the shape: - Dependencies point inward. `Models` depends on nothing — not even `ResilientDecoding`. - **Features never depend on each other.** `SearchView` emits the selected `Place` through an `onSelect` closure; `AppFeature` owns the `NavigationStack`. - **Wire-shaped types never leave their client.** `HotelsPage` is internal to `HotelsClientLive`; callers get `Models` types back, mapped by hand inside the client. - Get is confined to `NetworkingGet`. Clients only ever see `any Transport`. - SwiftData is confined to `StorageSwiftData` and never leaks its `@Model` types outward. - Dependencies are passed by constructor injection from one composition root — no container. - Nuke is confined to `DesignSystemNuke`, behind `DesignSystem`'s `ImageLoading` seam — the same arrangement as Get behind `Transport`.

## Per-feature preview apps

`PreviewApps/DetailsPreview` and `PreviewApps/SearchPreview` are ~30-line apps that boot straight into one screen on a stubbed repository. Each links exactly one feature, so building `DetailsPreview` never compiles `SearchFeature`. Use them for what a preview canvas cannot give: touch, scrolling, paging, the keyboard, VoiceOver, and the debugger.

**Run them from `ResortPass.xcodeproj`** — pick the `DetailsPreview` or `SearchPreview` scheme. They cannot be run from a package window: SwiftPM has no iOS application product, so opening `Features/Details/Package.swift` gives you the library, its tests and its previews, and nothing to run. That window is for building, testing and previewing a feature with nothing else in scope; the preview-app scheme is for putting it on a simulator.

**iOS 16.4 `NavigationStack` root bug.** A `NavigationStack` whose *root* is a screen that changes state never re-renders it on 16.4: the model updates, `body` runs with the new state, and the old content stays on screen. `.id()` per case, a static loading view, and delaying the change all made no difference; pushing through `navigationDestination` or using `NavigationView` both work. The app only pushes these screens, so it is unaffected — the preview harnesses push too, deliberately.

## Stale build state

Renaming or deleting a source file leaves both SwiftPM and Xcode holding references to inputs that no longer exist. The symptoms all look like a broken change but are not:

- `error: couldn't build … because of missing inputs: …/DeletedFile.swift`
- a resource that resolves to its own key, from an old copy still in the built bundle
- a fix that "does not take" until the app is rebuilt

After any file move or delete: `find . -name .build -maxdepth 4 -type d -exec rm -rf {} +`, and `rm -rf ~/Library/Developer/Xcode/DerivedData/ResortPass-*` for Xcode. `./generate.sh` now clears the package state itself. Suspect this before suspecting the code — it has caused four false alarms in this project so far.

## Commands

```bash
./generate.sh                      # regenerate the project (never `xcodegen generate` alone)
cd <package> && swift test         # one package's tests, on macOS
xcodebuild -project ResortPass.xcodeproj -scheme ResortPass \
  -destination "platform=iOS Simulator,name=iPhone 11" build     # iOS 16.4 build
python3 Scripts/reflow-markdown.py README.md                     # one paragraph per line
```

The full sweep before any claim that something works: every package's `swift test`, then the app target built against **both** an iOS 16.4 and a current simulator.

## Regenerating the Xcode project

Run **`./generate.sh`**, never `xcodegen generate` on its own: XcodeGen supports only one navigator group for local packages, so `Scripts/group-features.py` splits `Features/` out of `Packages/` afterwards. Running xcodegen alone silently flattens them back into one list.

## Design system

- Colours, spacing, radii and type live in `DesignSystem/Theme` and are used by name. No literal colour, padding or font size in a feature.
- **Colours are defined in code, not in an asset catalogue.** `swift build` does not run `actool`, so a catalogue is copied unprocessed and every lookup silently resolves to nothing outside an Xcode build — which renders whole screens blank with no error. Verified the hard way.
- Localised strings live in each package's `Resources/en.lproj/Localizable.strings` with `defaultLocalization: "en"` in the manifest. A `.strings` file outside an `.lproj` directory is never found, and the key renders in front of the user.
- One interpolation per localised key: `Text("k \(a)\(b)")` looks up `k %@%@`, not `k %@`.

## What belongs in DesignSystem

Drawing primitives with no product vocabulary in them: `RatingStars`, `RemoteImage`, `HighlightedText`, `EmptyState`, plus the tokens. Anything that names a domain concept — a hotel, a favourite, a listing — belongs to the feature that owns the concept, even when it looks generic. `FavoriteButton` lives in `DetailsFeature` for that reason. When a second feature needs one of those, move it up then, not in anticipation.

Every component file carries its own `#if DEBUG` previews — one per state, each a separate canvas entry — covering what breaks it: the empty value, the longest string, the largest accessibility text size, dark mode.

## Previews and fixtures

- Every screen is split into a `…Content` view that is a pure function of its state, so each state can be previewed and rendered without a repository or a clock.
- Sample data is `Fixtures` in **Models**, and `PreviewImageLoader` / `RenderCheck` are in **DesignSystem** — all behind `#if DEBUG`.
- One preview per state, each its own canvas entry: return several views from `previews`, each with its own `previewDisplayName`. No wrapper view that lays several states out side by side.
- **A separate fixtures module does not keep fixtures out of the app.** It was tried: the linker pulls in the whole library and its strings survive dead-stripping — `strings` on a release build found "Eden Roc". Only code that is never *compiled* stays out, so `#if DEBUG` inside a package the app already links is the arrangement that works. Re-verify with `strings` after any change.
- Preview imagery is drawn at runtime by `PreviewImageLoader`; no sample photos are bundled, because a resource bundle is copied whether or not anything reads it.

## iOS 16 constraints

- SwiftData is iOS 17+. Every `@Model` is `@available(iOS 17, macOS 14, *)` inside `#if canImport(SwiftData)`, and the app links it weakly (`OTHER_LDFLAGS: -weak_framework SwiftData` in `project.yml`). `#if canImport` alone does **not** fix the launch crash — that is link-time, not compile-time.
- iOS 16 gets `InMemoryStore`. A Core Data backend behind the same `Store` seam would fix it; that is written up in `README.md` as out of scope.
- `@Observable` is iOS 17+, so view models are `ObservableObject`.
- `@Query` is a SwiftUI `DynamicProperty` — it silently never updates inside a class, so view models observe the store through `AsyncStream` instead.

**Anything that enumerates Objective-C classes crashes on iOS 16.** `objc_copyClassList` realises every class, including the `@Model` types — and with SwiftData weak-linked their metadata completion resolves to null, so the process dies with `SIGSEGV` at `pc = 0x0`. `@available` does not help: it stops *our* code calling in, not the runtime realising the class. Nothing in the app does this, so the app is fine; XCTest does it on bundle load, which is why an iOS 16 test bundle containing these types crashes. Any SDK that walks the class list (crash reporters, analytics, reflection-based DI) would hit it too — the fix then is loading the `@Model` types from a separate bundle rather than static-linking them.

## SwiftData facts worth not rediscovering

- `@Attribute(.unique)` gives **upsert on insert** — no fetch-then-branch needed for scalars. You still need a fetch when you want the record instance in order to wire a relationship to it.
- **To-many order is not preserved.** Every ordered relationship carries an artificial `position` column, restored on read, with a comment saying it is artificial.
- Non-optional to-one relationships **do** work (verified empirically), so `PlaceHotelModel.place` and `.hotel` are non-optional — a pairing without either is meaningless.
- **Batch deletes bypass the object graph** and therefore cannot cascade into rows with non-optional relationships ("mandatory OTO nullify inverse"). Delete by fetching and deleting objects instead.
- A `#Predicate` written over a **generic** `T` still pushes the filter into SQLite — measured at ~1300x a fetch-all-then-filter over 5k rows, same as a hand-written concrete predicate. So a generic fetch-by-id needs no per-model descriptor.
- `save` maps the whole graph: saving a `PlaceHotels` upserts the place, every hotel, their day passes, and the pairing rows — it never silently drops a row whose hotel isn't stored yet.

## API facts

- Autocomplete is Algolia-backed: typo tolerance (`newprot` → *Newport Beach*), multi-attribute, server-side ranking. No local predicate reproduces it, so **search is not cached**.
- Hotels paginate stably (offset 0 vs 30 → no overlap); `relevancy_rank` drives order and is captured as array position.
- `distance_miles` is **query-scoped** (the same Ritz-Carlton is 4.39 mi from Miami and 0.05 mi from Miami Beach), so distance lives on the place↔hotel pairing, never on the hotel.
- `"url": ""` ships for some places, so `Place.url` is `String?` — decoding it as `URL?` throws and `@Resilient` then drops the whole place.

## Testing

- `swift test` per package; the sweep runs every package plus an `xcodebuild` of the app target on **both** an iOS 16.4 and a current simulator before anything is committed.
- Clients are tested through `StubTransport`, which matches on exact request identity (method, path, sorted query, canonical JSON body) and fails with the cURL of any unexpected call — the real request-building and decoding path runs, nothing is mocked out.
- Requests and responses are representable as cURL text, so a fixture can be captured with `curl -i` and replayed.
- Anything that talks to a `Store` is tested against **both** backends via `eachStore` — the plain in-memory store (the iOS 16 path) and SwiftData's in-memory container (17+). They persist a graph very differently, and no layer above `Store` may be able to tell which one it got.
- Every state of a screen has a preview, gathered into one gallery per feature.
- `RenderCheck` draws a view and counts the distinct colours: it catches the blank screen that no state assertion can see. Not snapshot comparison — no reference images, so nothing breaks when a font ships a new version.
- `ImageRenderer` draws a `ScrollView` as an empty box, so render tests target the inner stack (`Suggestions`, `HotelCards`), never the scroller.
- Every localised key a screen uses has a test that it resolves to something other than itself.

## Where things live

| Looking for | It is in |
|---|---|
| The brief and scope | `REQUIREMENTS.md` |
| Why a decision was made | `README.md` |
| A step-by-step procedure | `.claude/skills/<name>/SKILL.md` |
| A screen's view, view model, previews | `Features/<Name>/Sources/<Name>Feature/` — one view per file |
| Domain types and `Fixtures` (DEBUG) | `Packages/Domain/Models` |
| Cache + network orchestration | `Packages/Domain/Repositories` |
| API request shapes, wire types | `Packages/Services/Clients/Sources/*Live/` |
| Tokens, primitives, image loading | `Packages/DesignSystem` |
| `Store`, SwiftData backend | `Packages/Core/Storage` |
| Project layout, targets, schemes | `project.yml` (then `./generate.sh`) |
| Composition root, navigation | `Features/App/Sources/AppFeature/` |
| Preview apps (one screen on a simulator) | `PreviewApps/`, schemes `DetailsPreview` / `SearchPreview` |
| Sample data (`Fixtures`), DEBUG only | `Packages/Domain/Models/Sources/Models/Previews/` |
| `RenderCheck`, `PreviewImageLoader` | `Packages/DesignSystem/Sources/DesignSystem/Previews/` |
| Scripts (generate, markdown reflow, navigator grouping) | `generate.sh`, `Scripts/` |

## Git

Local repo, **no remote**. Commit iteratively and in small steps — everything gets collapsed into a single commit/PR at the end. Never add a remote or push.

## Working style

- Run the full sweep before claiming anything works, and report failures with the output.
- Fix the cause, not the test: when a new test fails, check whether it caught a real defect first.
- Don't re-litigate a decision already made in review; the packages signed off so far are Storage, Networking, and ResilientDecoding.
