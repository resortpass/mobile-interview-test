---
name: add-feature
description: Add a new screen as its own package under Features/ — package layout, target split, project wiring, preview app, and tests. Use when asked to add a screen or a new feature module.
---

# Add a feature

A screen is a package under `Features/`, never a folder inside an existing one. Features must not depend on each other.

## 1. The package

```
Features/<Name>/
  Package.swift
  Sources/<Name>Feature/
    <Name>View.swift        the screen: owns the model, applies navigation modifiers
    <Name>Content.swift     a pure function of state — no model, no repository, no clock
    <Name>Model.swift       @MainActor ObservableObject, one Equatable State enum
    Resources/en.lproj/Localizable.strings
  Tests/<Name>FeatureTests/
```

`Package.swift` mirrors `Features/Search/Package.swift`: `defaultLocalization: "en"`, `platforms: [.iOS(.v16), .macOS(.v13)]`, `resources: [.process("Resources")]`, and dependencies on **interface** targets only — `<Name>Repository`, `Models`, `DesignSystem`. Never a `…Live` target, and never another feature.

Paths from `Features/<Name>/` are `../../Packages/…`.

## 2. The model

- `enum State: Equatable` covering every case the screen can be in, including `.failed(Failure)`.
- `Failure` classifies (`.offline`, `.timedOut`, `.server`, `.unknown`) — the view words it.
- Intents are methods; the view never mutates state.
- Anything with a clock takes it as an injectable parameter, as `SearchModel.debounce` does.

## 3. The view

Split it: `<Name>View` owns `@StateObject` and the navigation modifiers; `<Name>Content` takes the state and closures. The split is what makes every state previewable and renderable.

Emit outward through closures (`onSelect:`), never by importing another feature.

## 4. Wiring

In `project.yml`: add the package under `packages:` in the **Features** block, and add its product to the `ResortPass` target's dependencies. Add a preview app target if the screen is worth running alone — copy `DetailsPreview`, give it a unique `PRODUCT_BUNDLE_IDENTIFIER`, and a `scheme:` block so the scheme is shared. Then `./generate.sh`.

In `AppFeature`: build the repository in `Composition`, and push the screen from `AppView`'s `navigationDestination`. **Push it — never make a state-driven screen the root of a `NavigationStack`** (see `debug-ios16`).

## 5. Tests and previews

Previews at the bottom of each view's own file, `#if DEBUG`, one per state, each with `previewDisplayName`. Tests: state transitions, the failure classification, a `RenderCheck` per state, and a localisation test listing every key the screen uses.

Finish with the `verify` skill.
