---
name: verify
description: Run the full verification sweep before claiming anything works — every package's tests, both ends of the deployment range, and the release-build leak check. Use before every commit and whenever asked whether something builds or passes.
---

# Verify

Nothing is "done" until this passes and the output has been read. Several "bugs" in this project were stale artefacts, and several confident claims were wrong until measured.

## 1. Every package's tests

```bash
cd "$(git rev-parse --show-toplevel)"
for d in Features/App Features/Search Features/Details \
         Packages/DesignSystem Packages/Domain/Models Packages/Domain/Repositories \
         Packages/Services/Clients Packages/Core/Storage Packages/Core/Networking \
         Packages/Core/ResilientDecoding; do
  printf "%-32s " "$d"
  (cd "$d" && swift test 2>&1 | grep -E "Executed [0-9]+ tests" | tail -1 | sed 's/^[[:space:]]*//')
done
```

`Features/App` and `Packages/Domain/Models` have no test targets — "no tests found" is expected there, not a failure.

## 2. Both ends of the deployment range

```bash
xcodebuild -project ResortPass.xcodeproj -scheme ResortPass \
  -destination "platform=iOS Simulator,name=iPhone 11" build   # iOS 16.4 — the floor
xcodebuild -project ResortPass.xcodeproj -scheme ResortPass \
  -destination "platform=iOS Simulator,name=iPhone 17 Pro" build
```

Both preview apps too, if they or their feature changed: `-scheme DetailsPreview`, `-scheme SearchPreview`.

## 3. Nothing debug-only shipped

Fixtures and preview helpers live behind `#if DEBUG`. Confirm a release build contains none of them:

```bash
xcodebuild -project ResortPass.xcodeproj -scheme ResortPass \
  -destination "platform=iOS Simulator,name=iPhone 11" -configuration Release build
APP=$(find ~/Library/Developer/Xcode/DerivedData/ResortPass-*/Build/Products/Release-iphonesimulator \
      -maxdepth 1 -name "ResortPass.app" | head -1)
for s in "Eden Roc" PreviewImageLoader RenderCheck Fixtures; do
  printf "%-20s %s\n" "$s" "$(strings "$APP/ResortPass" | grep -c "$s")"
done   # every count must be 0
```

## If something fails

Suspect stale build state **first** — see the `debug-ios16` skill and the *Stale build state* section of `CLAUDE.md`. `find . -name .build -maxdepth 4 -type d -exec rm -rf {} +` and `rm -rf ~/Library/Developer/Xcode/DerivedData/ResortPass-*`, then re-run before investigating the code.

Report failures with the actual output. Do not summarise a failure as a success.
