# Logbook — cinematic theme expansion

Finish any current implementation and validation work first. Preserve uncommitted work and existing user data. Then implement this theme expansion in the existing native iOS project. Do not rebuild the app or revert approved improvements.

## Mandatory visual references
Inspect every PNG in References before coding. Original_Concept_Sheet.png establishes the approved art direction; the eight individual crops identify the approved themes. Sakura and Monaco appear only in the original sheet and must NOT be implemented. Treat these references as visual acceptance criteria, not loose inspiration. They are concept screenshots, not usable standalone wallpapers: never embed a screenshot of a phone or dashboard as a background. Produce clean, separate, high-resolution wallpaper assets matching the visible materials and composition. If suitable artwork cannot be produced with available tools, report the blocker rather than substituting generic gradients or claiming visual parity.

## Eight new themes
| Theme | Wallpaper | Widget material / chrome |
|---|---|---|
| Event Horizon | Cinematic black hole with luminous amber accretion ring, deep black space | Smoked black glass, restrained amber edges |
| Imperial | Polished black marble with fine branching gold veins | Black glass, champagne metallic detailing |
| Aurora | Green and teal northern lights above snowy mountains at night | Midnight glass, restrained cool reflections |
| Holographic | Liquid iridescent titanium, realistic prismatic reflections | Neutral silver glass, controlled contrast |
| Glacier | Large sculptural translucent blue ice crystals and refracted light | Cool frosted crystal glass |
| Cybernetic | Detailed machined graphite panels and fine cyan circuitry | Dark graphite glass, subtle cyan edge lighting |
| Apex | Dramatic rugged alpine peaks at sunrise | Neutral smoky slate glass |
| Obsidian Flame | Fractured dark volcanic basalt with glowing orange lava seams | Smoked obsidian glass, restrained warm edges |

## Implementation requirements
- Add all eight themes alongside existing options. Keep current default and selected theme unchanged until the user selects another. Use stable theme IDs and backward-compatible persistence.
- Use a centralized theme system with tokens for wallpaper, card material, border, shadow, primary/secondary text, controls, navigation, charts and semantic accents. Reuse the same widget components and layouts across all themes; never branch into obsolete templates.
- Preserve the existing dashboard geometry, calorie ring and three macro bars, workout anatomical illustrations, calendar, editable widgets, navigation, check-ins and all current data flows. The mockup layout is illustrative; only its visual styling is approved here.
- Keep card surfaces harmonious within each theme. Do not tint entire cards by category. Preserve meaningful nutrition green, training blue, sleep purple, habit/achievement amber and completion green in icons, charts, progress and status indicators where applicable. Adapt shades for contrast, not meaning. Ensure incomplete states are distinguishable from complete states and not by color alone.
- Use crisp full-bleed portrait artwork (target at least 1290 x 2796 pixels or equivalent high-resolution aspect ratio). Use aspect-fill cropping and safe focal placement across supported iPhones. No visible letterbox bands, stretched artwork, fuzzy edges, watermarks, baked-in text, UI or phone frames. Keep assets local, optimized and decoded efficiently. Static wallpapers only for this pass.
- Apply each theme consistently to dashboard pages, food, training, history, sleep, sheets, widget editing, onboarding where appropriate and navigation. Settings can remain restrained and functional. Respect accessibility contrast, Dynamic Type and Reduce Motion. Avoid heavy stacked blur effects and unnecessary rendering overhead.
- Add accurate theme previews using the actual wallpaper and theme tokens, not misleading placeholders. Entire preview card must be tappable; verify hit testing and immediate selection, persistence after relaunch, and correct rendering in both settings and dashboard. Preserve existing theme choices.

## Visual QA — mandatory before completion
1. Capture real simulator screenshots of the Daily dashboard for all eight themes, with populated representative data in a test fixture only. Capture additional Training, Food, Progress and detail screens for representative light and dark themes. Never overwrite real user records.
2. Compare each Daily screenshot side-by-side with its named reference. Check artwork subject, composition, materials, lighting, contrast and visual quality. Iterate on discrepancies rather than merely passing UI tests. Do not copy the mockup's altered navigation or sample values.
3. Check at least two supported iPhone sizes, including safe areas, clipping, wallpaper coverage and readable controls. Verify empty and populated states, theme selection, persistence, existing themes and core workflows.
4. Run relevant build, unit and UI tests. Save actual screenshots and a concise visual comparison report in a project QA folder. List remaining visual differences or missing assets explicitly; do not claim a match if it has not been inspected.
5. Report changed files, asset sources, test outcomes and any blockers. Do not mark the theme expansion complete until all eight themes are implemented and visually reviewed.
