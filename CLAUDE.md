@AGENTS.md

# Claude Code specifics

The canonical rules live in `AGENTS.md` (imported above) and are shared with other CLIs. This file
only adds the Claude-Code-specific mechanism for acting on them.

- **Invoke skills before writing Swift.** For any task in the §4 skill table of `AGENTS.md`, call the
  matching skill via the `Skill` tool *before* implementing. That table is the source of truth — don't
  restate it here.
- **Build / run / test with `flowdeck`.** Invoke the `flowdeck` skill for the workflow; never call
  `xcodebuild` or `xcrun simctl` directly (a guard hook blocks them).
- **Explore before broad changes.** For codebase-wide questions or unfamiliar areas, use the `Explore`
  subagent rather than ad-hoc searching.

> Skill steering assumes the referenced skills (`pfw-*`, `swiftui-pro`, `swift-concurrency-pro`,
> `flowdeck`, `xcode-*`, …) are installed in your environment. If one is missing, use `find-skills` or
> proceed with the convention stated in `AGENTS.md`.
