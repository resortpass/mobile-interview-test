---
name: debug-ios16
description: Diagnose iOS 16 behaviour that differs from newer versions, and rule out stale build state before blaming code. Use when something works on one simulator and not another, when a screen renders blank or stale, or when a fix does not seem to take.
---

# Debugging iOS 16, and stale state

## Rule out stale artefacts first

Four "bugs" in this project were build state, not code. Symptoms: `error: couldn't build … missing inputs: <a file you deleted>`; a localised key rendering as itself after you added it; a fix that "does not take"; a control that stops responding.

```bash
find . -name .build -maxdepth 4 -type d -not -path "./.git/*" -exec rm -rf {} +
rm -rf ~/Library/Developer/Xcode/DerivedData/ResortPass-*
./generate.sh
```

`./generate.sh` clears package state itself. Re-test **before** investigating the code.

## Verify the instrument before trusting a null result

`print()` does not reach the unified log; `NSLog` does. Before concluding "this callback never fires", add an unconditional probe at launch and confirm *it* appears — an empty log once meant the capture was broken, not the app.

```bash
xcrun simctl spawn <udid> log stream --style compact --predicate 'process == "ResortPass"' > /tmp/l.txt &
xcrun simctl launch --terminate-running-process <udid> com.resortpass.interview
```

## Known iOS 16 differences

**A `NavigationStack` whose root is a state-driven screen never re-renders it.** The model updates, `body` runs with the new state, and the old content stays on screen. Not the `ProgressView`, not branch identity (`.id` per case does not help), not timing. Pushing through `navigationDestination` works, as does `NavigationView`. The app only pushes, so it is unaffected — keep it that way.

**SwiftData is iOS 17+ and weak-linked.** `@Model` types are `@available(iOS 17, …)` inside `#if canImport(SwiftData)`, and `OTHER_LDFLAGS: -weak_framework SwiftData` is what stops the launch crash on 16. `#if canImport` alone does not: that is compile time, the crash is link time.

**Anything enumerating Objective-C classes crashes on 16.** `objc_copyClassList` realises every class, including the `@Model` types, whose metadata completion then resolves to null — `SIGSEGV` at `pc = 0x0`. `@available` does not protect against the runtime realising a class. XCTest does this on bundle load, so an iOS 16 test bundle containing those types dies at startup; run such tests on 17+.

**`@Observable` and `@Query` are 17+.** `@Query` is also a `DynamicProperty`, so it silently never updates inside a class. Observation goes through `Store` as an `AsyncStream`.

## Reproducing on device

Use a preview app rather than driving the whole app: `-scheme DetailsPreview` boots one screen on a stub. Bisect by changing one thing per build — that is how the navigation bug above was isolated.

```bash
xcrun simctl list devices available | grep "iPhone 11"     # the 16.4 device
```
