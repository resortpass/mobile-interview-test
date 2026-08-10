---
name: add-component
description: Add or change a DesignSystem primitive — where it belongs, tokens only, previews per state, and the tests that catch a blank render. Use when adding UI shared between screens or touching Palette, Typography, Spacing or a component.
---

# Add a component

## Does it belong in DesignSystem?

Only if it has **no domain vocabulary in it**. `RatingStars`, `RemoteImage`, `HighlightedText`, `EmptyState` do. `FavoriteButton` does not — "favourite a hotel" is product language, so it lives in `DetailsFeature` despite looking generic.

A single consumer is not a reason to keep something out, and it is not a reason to promote it either. Move a component up when a **second** feature needs it, not in anticipation.

## Rules

- **Tokens only.** No literal colour, padding, radius or font size in any component or feature. `Palette`, `Spacing`, `Radius`, `Size`, `Typography` — add to those rather than inlining a value.
- **Colours are defined in code**, in `Palette.swift`, with a light and a dark value. Do not add an asset catalogue: `swift build` does not run `actool`, so it resolves to nothing outside Xcode and renders screens blank with no error.
- **Type scales.** Use the system text styles (`Font.system(.body)`) so Dynamic Type keeps working. Fixed glyph sizes need `@ScaledMetric`, and anything sharing a line with text needs a cap — see `RatingStars`, whose stars stop growing at 20 pt.
- **Strings** go in `Resources/en.lproj/Localizable.strings` and are read with `Text(…, bundle: .module)`. One interpolation per key: `Text("k \(a)\(b)")` looks up `k %@%@`, not `k %@`.
- **Accessibility**: decorative imagery `.accessibilityHidden(true)`, composite rows `.accessibilityElement(children: .combine)`, controls labelled with a 44 pt target (`Size.tapTarget`).

## Previews

At the bottom of the component's own file, behind `#if DEBUG`, one per state as separate canvas entries — never a wrapper laying several out side by side. Cover what breaks it: the empty value, the longest string, `.accessibilityExtraExtraExtraLarge`, dark mode.

## Tests

- A `RenderCheck` assertion that it draws — `RenderCheck.colours(of:width:height:)` returns the distinct colours, and a blank view returns one. This catches what no state assertion can.
- `ImageRenderer` draws a `ScrollView` as an empty box, so render checks target the inner stack.
- A localisation test for any key added.
- If a colour was added, extend `PaletteTests` so it is resolved and contrast-checked.

Finish with the `verify` skill.
