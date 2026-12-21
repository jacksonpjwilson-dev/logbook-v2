# Original performance and sculpted wallpaper sources

`render.swift` creates fourteen original full-bleed 1440 × 3200 sRGB wallpapers using deterministic Core Graphics geometry, material lighting, cast shadows, engraved fitness motifs and fine procedural grain. No source/reference screenshot pixels, text, app UI or stock media are incorporated. These are native renders, not enlarged concept-sheet crops.

The approved December 20 sheets determine the selected names, palette families and composition. Exactly five Performance Originals, Sandstorm and eight Sculpted designs are included. The other concepts are excluded.

Render on macOS:

```sh
swiftc -O ci/theme-art/render.swift -o /tmp/logbook-render-themes
/tmp/logbook-render-themes /tmp/logbook-original-themes
```

Outputs use JPEG quality 0.98. Their native dimensions and composition do not establish visual acceptance: inspect actual simulator captures at both supported review sizes and compare each against its specified reference position before marking the themes verified. Actual two-size integration captures and exact-position comparisons are recorded in `native-ios/QA/FULL_UPDATE_THEMES_2026-12-20.md`; final functional-suite and user visual acceptance remain distinct.

`compare.swift` lays the exact selected reference phone panels beside labelled **actual** Daily screenshots exported from XCTest. It creates QA comparisons only, never wallpapers or replacement evidence:

```sh
swift ci/theme-art/compare.swift /path/to/labelled-captures docs/full-update-2026-12-20/References /tmp/theme-comparisons
```

The native interface and real fixture data remain authoritative for layout/content; reference phone UI and sample values are not copied. Store reference-containing comparisons with QA artifacts rather than bundling supplied concept art into the app.
