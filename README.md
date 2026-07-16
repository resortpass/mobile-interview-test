# ResortPassSearch

A small, two-screen ResortPass search app: search for a place, select it, and browse nearby hotels
and their available products.

What I put together here is a fairly complete representation of the production iOS stack I prefer
today. It is admittedly more architecture and tooling than this exercise strictly needs, but that
was intentional—I wanted the project to show how I approach boundaries, testability, generated
code, and long-term maintainability.

## The major pieces

### The Composable Architecture

I was not always a TCA convert, but it has become my default for most greenfield projects. It gives
the team a consistent blueprint, makes features unusually easy to test, and prevents several common
classes of state-management bugs. It has also evolved to the point where the boilerplate is pretty
minimal. The library is battle-tested, well documented, and supported by a strong community.

TCA also works particularly well with coding agents: its conventions, documentation, accumulated
examples, and first-party agent skills give generated code a clear path to follow.

### A local Swift package for modularity

Nearly all app code lives in one local package, with separate targets for features and supporting
concerns. I generally favor one module per feature—often corresponding to a screen—because it keeps
boundaries explicit, makes the dependency graph visible, and preserves useful incremental-build
behavior as a project grows.

### Networking generated from OpenAPI

The base client is generated from `openapi.yaml` using Apple's Swift OpenAPI tooling and its
URLSession transport. OpenAPI is not a requirement for every app, but I have found it to be a great
way to keep the client and backend working from the same contract. It also avoids spending time on
yet another custom networking layer.

The generated source is committed so the app runs directly from a clone. Features depend on a small,
injectable `APIClient` facade rather than generated transport types.

### `swift-dependencies` for dependency injection

`swift-dependencies` ships alongside TCA but also works independently—I have used it successfully in
MVVM projects too. It is a lightweight, flexible approach to dependency injection, and overriding a
service for a test or preview is pleasantly straightforward.

### Agent guardrails

Modern development increasingly benefits from giving coding agents the same architectural rules a
human contributor would receive. `AGENTS.md` and `CLAUDE.md` document the project's conventions,
generated-code boundaries, and verification workflow so automated changes stay consistent with the
rest of the codebase.

## Supporting tools

- **XcodeGen** generates the workspace and project files. Most code lives in the package, so these
  files rarely change, but keeping `project.yml` as the source of truth avoids hand-editing project
  configuration.
- **Make** provides short commands for project generation, OpenAPI generation, formatting, and
  linting.
- **SwiftFormat and SwiftLint** keep the code style consistent and catch a useful set of mistakes.
- **FlowDeck** wraps Apple build, test, and simulator tooling in output that is easier for agents to
  consume. It is used by the repository's automated workflow, but it is not required to open and run
  the app in Xcode.
- **Point-Free agent skills** provide optional guidance for using TCA and its companion libraries
  consistently. They affect the development workflow, not the shipped app.

## Choices specific to this app

- **System search UI:** I used SwiftUI's standard searchable interface because its interactions and
  accessibility behavior are good out of the box. It is somewhat limiting visually, though, and made
  an inline loading indicator impractical. I would revisit that choice in a production design pass.
- **View-owned debounce:** The 500 ms debounce lives at the view layer, where task lifecycle and
  cancellation make the implementation very small. The reducer still owns network-request
  cancellation so stale responses cannot win. The tradeoff is that the delay itself is not covered
  by reducer tests.
- **Defensive API mapping:** The places endpoint returns coordinates in inconsistent forms—numbers,
  strings, or missing entirely, apparently depending on place type. The service boundary accepts
  those variations and drops places that cannot lead to a hotel search.
- **Product presentation:** I went a little rogue with the product and price treatment in each hotel
  row. It may not be the final answer, but it felt worth trying and is admittedly a little
  Resy-inspired.
- **Nuke for images:** Nuke handles image loading and caching. It is fast, dependable, and better than
  a custom cache I could justify building for an exercise.
- **A real design-system layer:** I adapted the semantic colors, layout tokens, and typography system
  from patterns I use in my own apps. The type styles mirror Apple's standard hierarchy, support
  Dynamic Type, and use bundled ResortPass brand fonts.
- **iOS 16 support through Perception:** The brief sets iOS 16 as the minimum but also mentions
  Observation, which arrived in iOS 17. I kept the lower deployment target and used TCA's Perception
  back-port. For a new production app today, I would strongly consider starting at iOS 17 or 18.
- **Dark and light mode** both supported, with custom color scheme

## With more time

- I would give the empty and error states a more polished visual treatment; they are functional but
  intentionally plain.
- I experimented with leaving the previous results visible during a refreshed search and placing a
  progress treatment over them. It might feel better, but I did not think the extra state complexity
  was justified for this exercise.
- I would add pagination, localization through a String Catalog, and more specific domain errors for
  offline and server failures.

## Using the codebase

### Run the app

The repository includes the generated Xcode project, resolved package versions, and generated
OpenAPI client. No bootstrap or code-generation step is required.

1. Open `ResortPassSearch.xcworkspace` in an Xcode version with Swift 6.2 support.
2. Select the `ResortPassSearch` scheme and an iPhone simulator.
3. Run the app.

The deployment target is iOS 16.0.

### Run the tests

Each package test target has its own scheme and can be run directly from Xcode:

- `AppFeatureTests`
- `PlacesSearchFeatureTests`
- `HotelListingsFeatureTests`
- `ServicesTests`
- `DesignSystemTests`

With FlowDeck installed, the equivalent commands are:

```sh
flowdeck test --scheme AppFeatureTests
flowdeck test --scheme PlacesSearchFeatureTests
flowdeck test --scheme HotelListingsFeatureTests
flowdeck test --scheme ServicesTests
flowdeck test --scheme DesignSystemTests
```

### Common development commands

Mint is only needed when running the pinned development tools.

| Command | Purpose |
| --- | --- |
| `make bootstrap` | Install the Mint-pinned tools, regenerate the project, and configure SourceKit-LSP. |
| `make generate` | Regenerate `ResortPassSearch.xcodeproj` from `project.yml`. |
| `make generate-openapi` | Regenerate the committed API client after changing `openapi.yaml`. |
| `make verify-openapi` | Verify that the committed client matches the OpenAPI specification. |
| `make format` | Run SwiftFormat. |
| `make lint` | Run SwiftLint across app, package, and test sources. |
| `make build` | Build with FlowDeck. |
| `make run` | Build and launch with FlowDeck. |

Always open the workspace rather than the generated `.xcodeproj`. Do not edit files under
`ResortPassSearchPackage/Sources/ResortPassSearchAPIClient/Generated/` by hand; change the OpenAPI
specification and regenerate them instead. If you run `make clean`, run `make generate` before
opening the workspace again because the clean target removes the generated project.
