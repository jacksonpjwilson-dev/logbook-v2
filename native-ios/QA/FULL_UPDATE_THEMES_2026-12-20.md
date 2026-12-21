# Full update — fourteen themes and regression checkpoint

Status: implemented; final full-suite, independent CI and physical deployment pending. Candidate based on a137945. No final completion or user visual approval claimed.

Exactly fourteen original native 1440×3200 sRGB themes are integrated: Ironworks, Blueprint, Olympian, Pulse, Titan, Sandstorm, Dune, Ember Clay, Olive Stone, Cocoa, Glacial Drift, Indigo Veil, Copper Coast and Basalt. Four retired selections remain decodable and migrate only the selected theme to Default. There are 35 selectable /39 decodable IDs across four gallery collections. Artwork sources, dimensions, hashes and provenance are in `ci/theme-art/`; no concept pixels, upscaling, baked UI or external stock images.

## Technical evidence

Xcode27.2, Simulator iOS27.2. PerformanceContrastFinal18: complete unit suite 171 passed/0 failed/2 skipped; targeted visual UI3/0/0. Captured14×4 dashboard states plus42 representative empty/populated internal states. PerformanceFinalVisual16:5 UI passed/0 failed/0 skipped, including all14×4 dashboard captures and gallery persistence. Earlier two-size full units170/0/2 predate the additional footer contrast test.

RemainingCIRepairs16: complete173 units171/0/2 and4 targeted UI4/0/0. Program rotation, deleted-water recovery including exact875mL after relaunch, workout editing/catalog selection and custom-water keyboard arithmetic passed. A non-failing invalid-frame warning remains in the custom-water keyboard run. Final capsule radius and two explicit untargeted-water assertions postdate that bundle. CompleteFinal16 is now running against those final inputs; no pass inferred while pending. Two unit skips are external live-provider and unavailable Simulator hardware Data Protection.

## Root causes and preservation

The expanded alphabetic catalog virtualizes old broad-search target rows; the test now verifies broad results then selects its exact existing exercise. Program tests scroll the actual off-screen program into view before asserting independent rotation. Supplements tests explicitly choose the Large footprint required for individual controls, retaining MarkAll/Undo/persistence assertions. Theme tests assert all35 exact selectable IDs rather than the historical17.

A real lower-Food regression removed access to the existing water-record editor. Hydration history now exposes dated exact-ID navigation to that editor, preserving delete/Undo and all other records. Custom adds honor the selected date. Unconfigured water goals show “Goal not set” rather than a fabricated3000mL target. Existing quick-add UI assertions now verify that precise untargeted contract.

Compact Habits/Check-In typography switches before the137pt cards overflow; content and footprints remain unchanged. Theme-owned surfaces preserve semantic accents and neutral primary text. Separate wallpaper header/footer colors, protective controls and narrow top lighting correct Cocoa and other mixed light-card/dark-art contrast.

## Visual comparison

[Actual fourteen-theme iPhone18Pro Daily contact sheet](full-update-themes-2026-12-20/post-implementation-18pro.jpg). Actual iPhone16 and18Pro four-page captures are retained under ignored `artifacts/full-update-2026-12-20/performance-final16`, `performance-final18` and latest contrast captures in `performance-contrast18`. Exact-position reference comparisons are in `performance-comparisons16`; supplied reference art is not bundled into the app or published as original artwork.

All14 original compositions, exact-reference iPhone16 comparisons, all four iPhone16 page contact sheets, two-size Daily sheets and representative Blueprint/Olympian internal captures were inspected. Cocoa Home/Food were separately inspected at readable full-image scale and iterated for header/footer/status contrast. The latest18Pro Daily sheet was re-inspected after those changes. Original contours/veins and illustration details differ from the concepts; material/palette/composition are compared, not claimed pixel-identical. Reference sample data/layouts are intentionally not copied. User aesthetic approval remains separate. Further final internal-page review remains in progress.

## Independent CI and limits

Prior catalog source c2821c8: Journal#22, both16/SE units168/0/2 and focused UI27/2/1. Home#251 SE full UI63/12/1; iPhone16 completed67 cases59/7/1 before cancellation, nine unexecuted. iPhone18Pro test steps unexecuted despite successful wrapper. Old-source results are not final-theme evidence. Full Home CI now retains complete suites while reducing duplicated preflight cases and allowing240 minutes; no meaningful assertions or suites removed.

New source publication, final local full-suite result, exact-source CI and physical overinstallation/15s normal launch remain pending. Last installed source remains c2821c8. Existing exercise-art limitation remains30 illustrated entries/59 reviewed images out of361,331 without verified licensed imagery. Preserve unrelated QA/Xcode/Watch changes and HealthKit-off policy. Queued workout-interface and lbs/kg audit starts after this checkpoint.

### Resume evidence
Checkpoint b552a7fad94f1f14dc9d5857e053540c389c1d89 published, tree f1b1f4a155df2cef8fee74e0770eb2fd513681de. Home#252/run50704403955 and Journal#23/run50704403860 started;18Pro CI test steps unexecuted despite green wrapper. NavigationReadiness18 passed1/0/0, covering all six history categories and Settings routes after explicit destination readiness assertions. Original full-suite failure remains in its bundle. Full-suite is still progressing, not restarted.

Latest18Pro four-page contact sheets, all42 representative internal states, final readable-scale Cocoa Sleep and exact Ironworks/Sandstorm comparison panels inspected. Final Cocoa History review revealed dark native range-selector text directly over dark wallpaper; shared neutral protection added to the existing selector without geometry/data changes. Focused five-theme selection/screenshot check running. Original Ironworks is subtler/less heavily aged than its reference; contour/texture details remain different rather than claiming pixel identity.

HistoryContrast18 completed1/0/0 on Simulator27.2, checking all five affected themes, selecting7d and capturing actual screens. All five captures inspected: neutral protection restores range-label contrast without changing layout. [Final History capture sheet](full-update-themes-2026-12-20/history-range-18pro.jpg). This scoped production visual correction postdates the active complete-suite build; retain that source distinction and use this targeted follow-up rather than restarting completed checks.

### Physical receipt and final unit run
Published/deployed source **088aabe62422fbfc371be37ecfcbe21427b47079**, tree e420af692368c8a709d96dad84f7c78f662dc0bc. Permanent script built/signed app, widgets and Watch, passed strict codesign, over-installed on iPhone16Plus via actual **wired USB**, launched normal PID15667 and confirmed survival after15 seconds. Existing data/identity remain intact. All326 frozen inputs match published source and signing copy except the established SharedStateFile App Group substitution. Evidence: `artifacts/full-update-2026-12-20/performance-deploy-usb-final/summary.json`. Installation/launch survival do not prove all functional or aesthetic acceptance.

Exact published-source FinalUnits18 complete173 units: **171 passed/0 failed/2 skipped**. Final History contrast follow-up UI1/0/0; navigation readiness repair UI1/0/0. CompleteFinal16 still running against b552a7f production inputs before the isolated History selector protection; preserve each bundle's exact scope. No final complete UI/CI success claimed.

Final-source independent CI: [Home#253](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/50705127792) and [Journal#24](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/50705127736) observed pending. Earlier b552a7f runs remain active; do not confuse their results with088aabe. Host CI startup guards5/0/0; assertions/build failures and already-started cases are never automatically replayed.
