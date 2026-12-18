# Stronger tints and Home swipe rendering — December 18, 2026

Source **`d17b02ac3552cdac0bf9e4324b02d7a3e4b8b0a0`**, tree `630303be2fa222f53c03d432af0f59a9c71aeb71`, development branch `codex/default-theme-gate1`, unmerged. A subsequent documentation-only checkpoint records these results.

The user requested more dramatic section colours and reported glitches while swiping. Section surfaces now carry visibly stronger pigment with each theme's accent contribution. Text/actions keep at least 4.5:1 numerical contrast and chart tracks 3:1 over protected wallpaper extremes. Immutable derived palette/contrast values use bounded thread-safe caches; Home prewarms the selected theme. Weekly Summary avoids repeated calendar/record scans during rendering, refreshing for relevant records and day/time changes. Native horizontal paging, long-press editing, dot navigation, four-page order and approved grid footprints remain intact.

## Exact-source physical evidence

Xcode 27.2 (27B52), iPhone 16 Plus / iOS 27.2.1 (24B156).

| Check | Passed | Failed | Skipped |
|---|---:|---:|---:|
| Complete existing unit suite |140|0|1|
| Focused section colour / summary / native swipe UI suite |3|0|0|
| Combined executed count (144) |143|0|1|

The live-provider unit gate is skipped, not passed. UI cases verify empty Summary values and History navigation; twelve native swipes across all four pages; and actual four-page screenshots in Default, Gold (Midnight Luxe) and Midnight Glass. These tests establish settled navigation and foreground survival, not a measured FPS improvement, exhaustive rendered-theme fidelity or user's visual approval. All meaningful contrast thresholds and existing workflow assertions are retained. Completed earlier results remain in SECTION_COLOURS_2026-12-18.md and are not added to this source's counts.

Signed build-for-testing and permanent normal device build passed for app/widget/Watch targets. Deployment used `ci/deploy-iphone.py`, existing team/bundle/App Group/companions, actual **localNetwork Wi-Fi**, over-installation and normal PID **69244** survival at **15 seconds**. Installation and launch survival are distinct from the synthetic functional tests. No uninstall/reset/signing revocation, HealthKit enablement, production change or main merge occurred. Real user data was never a test fixture.

Private ignored evidence: `artifacts/section-colours/device-tests/StrongTintsAndSwipes.xcresult`, `strong-tint-evidence/manifest.json` (14 attached screenshots), `strong-tint-source-proof.json` (132 app/resource + 24 test inputs, zero mismatches, approved App Group transform), and `iphone-strong-tints-wifi-20261218/` (build/sign/install/connection/launch receipts). Source inputs match the published revision. Screenshots inspected in Default/Gold/Dark show stronger green, blue, gold and purple surfaces with existing layout. All-theme numerical contrast is broader evidence than the three-theme rendered capture sample.

## Remaining verification

Exact-source [full CI #239](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/50340424797) and [Daily Journal #10](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/50340424849) are pending at this checkpoint. Expected discovery: 141 unit + 51 UI = 192. Previous-source #238/#9 were still queued when inspected; no observed CI pass is inferred. No local Simulator was booted, stopped or erased. Complete final-source UI is unexecuted locally; existing all-theme page-readiness failure and manual native widget/Watch/audio gaps remain open. Next: inspect CI results, remedy actual failures and confirm appearance/perceived smoothness with the user. Local iPhone work is complete.

Unrelated H01/P02/P03 tracker rows, twenty-line historical milestone/report additions, Watch scheme and xcuserdata are preserved and excluded from task commits.
