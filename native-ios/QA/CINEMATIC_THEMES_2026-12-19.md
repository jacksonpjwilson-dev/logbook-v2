# Cinematic themes — December 19, 2026

Status: **Implemented and locally visually reviewed; independent CI and user visual approval remain open.** Previous continuous-chart work was checkpointed, tested and installed first (application source `ae4842f325960359fbc0fc22e30458e39b06e877`, QA child `240ab4a6dfa76e1899c08d9f471c83ec1ba244f8`). Both supplied theme prompts were read in full and all nine reference PNGs inspected before edits; preserved in [source package](../../docs/theme-expansion-2026-12-19/). Sakura and Monaco are excluded.

## Implementation and assets

Added Event Horizon, Imperial, Aurora, Holographic, Glacier, Cybernetic, Apex and Obsidian Flame with stable IDs. Existing 17 themes, default/selected theme, persistence and data remain. Central shared tokens implement smoked/metallic/silver/crystal/graphite/slate glass, controlled reflection/edges/shadows and semantic accents. No category card backgrounds or obsolete layout templates. Existing four-page grid, dimensions, bottom dots, complete personalized title, dock, calendar, anatomy, single-ring/bars and Large-only macro option are preserved.

Built-in imagegen produced independent standalone artwork, not dashboard/phone screenshots. [Exact prompts](../../docs/theme-expansion-2026-12-19/GENERATION_PROMPTS.json) and [asset manifest](../../docs/theme-expansion-2026-12-19/ASSET_MANIFEST.json) record native sizes and SHA-256 hashes. User explicitly chose modifying the generated wallpapers to meet the standard: `ci/prepare-theme-wallpaper.swift` uniformly resamples and focal-crops to **1290 × 2796**, sRGB JPEG quality 94. No stretching, letterboxing, baked-in UI or runtime remote dependency. Assets are bundled in `Resources/LogbookAssets.xcassets/{theme-id}.imageset/`. **Resampling meets pixel dimensions but does not add native detail.** CLI/API fallback was not used; no key is needed.

Source changes: Shared `LogbookModels`, `DashboardPresentation`, `SectionColours`, `LogbookWidgetViews`; app `HomeScreen`, `CheckInHistorySettingsScreens`, `DefaultDailyWidgets`, `DailyJournalScreens`, `CoreScreens`, `AnatomyReviewScreen`, `DynamicWorkoutWidget`; tests `LogbookStoreTests`, `RefinementUITests`, `SectionColourUITests`; asset preparation utility and eight asset sets. Theme previews use actual wallpaper/material and target color scheme. Existing whole-card selection remains tappable. Graphic accents use non-text contrast ≥3:1; text retains ≥4.5:1. Existing themes retain their accepted color outputs. Completion remains green; macro hues stay distinct. Prewarming reuses the bounded shared palette cache; no stacked blur or wallpaper animation introduced.

## Local test evidence — overlapping runs, never summed

Xcode **27.2 (27B52)**; iOS Simulator **27.2 (24B8117)**. Two existing Logbook-owned devices booted safely; no device erased/deleted and other projects' sessions untouched. Simulator execution is operational. Generic Simulator and signed iPhone app/widget/Watch build-for-testing passed on final inputs. Final source manifest contains **180** application/resource/test inputs; signed copy matches exactly except the existing App Group substitution required for device signing.

| Result bundle / source candidate | Device | Passed | Failed | Skipped | Coverage |
|---|---|---:|---:|---:|---|
| StableFinal — frozen final source | iPhone 16 | 153 | 0 | 2 | Complete 154 units: 152/0/2; existing visualization preference/return-to-bars UI: 1/0/0 |
| RefinediPhone18 — V2 before final graphic-role/muscle/cache refinements | iPhone 18 Pro | 2 | 0 | 0 | All eight × four populated Home pages, eight empty Daily states; ten Holographic/Imperial detail captures |
| RefinedGalleryiPhone16 — V2 | iPhone 16 | 1 | 0 | 0 | All eight real gallery choices, immediate selection and persistence after relaunch |
| RefinedUnits — V2 | iPhone 16 | 152 | 0 | 2 | Complete units before final role refinement |
| FinalColours — prior final-color candidate | iPhone 16 | 153 | 0 | 2 | Units + visualization preference UI before final muscle/cache wiring |
| iPhone16 — initial candidate | iPhone 16 | 156 | 0 | 2 | Units + four UI, including legacy theme selection regression |

Final skips: live provider requests reserved for dedicated provider-validation workflow; hardware Data Protection unavailable in Simulator. Neither counted as pass. No runtime warnings in these result summaries. Complete final **68-case UI suite is unexecuted locally**; candidate evidence is explicitly distinguished. Canonical discovery: **154 unit + 68 UI = 222**. No test removed or assertion weakened to produce passes.

Private raw bundles, input hashes, capture manifests and original screenshots are under `QA/artifacts/cinematic-themes/`. Initial blank cold-start capture is diagnostic only, not accepted visual evidence. Two empty captures caught a transient system color-scheme transition; bounded settled retakes were inspected and retained separately, with original images preserved.

## Actual visual comparison and iterations

Final frozen-source captures: all eight populated Daily and all eight empty Daily on **iPhone 16 (1179 × 2556 pixels)** and **iPhone 18 Pro (1206 × 2622)**, plus ten Food/Training/Sleep/Weight/History screens in Holographic and Imperial. Synthetic isolated storage only; no real records modified. All final Daily comparisons and empty/detail contact sheets inspected. Committed [iPhone 16 actual captures](theme-screenshots-2026-12-19/iphone16/) and [iPhone 18 Pro actual captures](theme-screenshots-2026-12-19/iphone18/) retain original pixel dimensions (JPEG format conversion only). Their manifests retain original PNG hashes. Side-by-side sheets pair the named approved reference with actual Simulator output.

| Theme | Compared on both sizes | Review / remaining difference |
|---|---|---|
| Event Horizon | [16](theme-comparisons-2026-12-19/iphone16/event-horizon.jpg) · [18 Pro](theme-comparisons-2026-12-19/iphone18/event-horizon.jpg) | Detailed luminous amber accretion ring and smoked black glass; generated orbit/crop differs from concept. |
| Imperial | [16](theme-comparisons-2026-12-19/iphone16/imperial.jpg) · [18 Pro](theme-comparisons-2026-12-19/iphone18/imperial.jpg) | Black marble/fine gold branching veins, restrained metallic glass; unique vein pattern rather than identical source photography. |
| Aurora | [16](theme-comparisons-2026-12-19/iphone16/aurora.jpg) · [18 Pro](theme-comparisons-2026-12-19/iphone18/aurora.jpg) | Regenerated after comparison to raise the snowy horizon to the upper quarter; green/teal curtains and midnight glass retained. Mountain arrangement differs. |
| Holographic | [16](theme-comparisons-2026-12-19/iphone16/holographic.jpg) · [18 Pro](theme-comparisons-2026-12-19/iphone18/holographic.jpg) | Realistic iridescent titanium folds and neutral silver glass; fold/reflection pattern differs. Controlled reflection and localized header shading improve readability. |
| Glacier | [16](theme-comparisons-2026-12-19/iphone16/glacier.jpg) · [18 Pro](theme-comparisons-2026-12-19/iphone18/glacier.jpg) | Brighter blue crystal surface after first comparison; sculptural refracted ice retained. More opaque/darker than brightest concept portions to protect white text. |
| Cybernetic | [16](theme-comparisons-2026-12-19/iphone16/cybernetic.jpg) · [18 Pro](theme-comparisons-2026-12-19/iphone18/cybernetic.jpg) | Detailed machined graphite/cyan seams; panel topology differs. Fine edge lighting remains restrained. |
| Apex | [16](theme-comparisons-2026-12-19/iphone16/apex.jpg) · [18 Pro](theme-comparisons-2026-12-19/iphone18/apex.jpg) | Rugged sunrise peaks with neutral smoky slate glass; generated skyline differs. |
| Obsidian Flame | [16](theme-comparisons-2026-12-19/iphone16/obsidian-flame.jpg) · [18 Pro](theme-comparisons-2026-12-19/iphone18/obsidian-flame.jpg) | Detailed basalt and glowing lava seams, warm-edged dark glass; fissure pattern differs. |

These are original generated artworks matched in subject/material/composition, **not pixel-identical recreations**. Standalone original wallpaper masters were not supplied. No generic gradient substituted for artwork. Semantic green/blue/purple/gold accents deliberately preserve the explicit product rule rather than copying the concepts' uniformly themed ring colors. Existing approved widget geometry/navigation/data take precedence over illustrative mockup layouts/sample values. Actual images show full wallpaper coverage and readable controls on both sizes. Small empty Habits labels can ellipsize at the existing fixed footprint; this pre-existing layout limitation is not claimed fixed by a theme expansion. User visual approval and native-detail equivalence remain separate from this inspected review.

## Successful USB deployment follow-up

Permanent `ci/deploy-iphone.py` completed on **iPhone 16 Plus / iOS 27.2.1** using actual **wired USB**. Signed app/widget/Watch build and strict code-signature verification passed; the update was installed over the existing application and normal PID **8656** survived **15 seconds**. **The cinematic-theme update is installed.** Deployed revision **`8cd72dc87c64bfa4b0525998bd5a528c677e5d24`** is the QA-only child of application source `3c3aa362be6708abe2c1f9028dc3d9f81bde5899`; all **180** frozen application/resource/test inputs match, allowing only the established signing-copy App Group substitution. Data, identity, HealthKit-off policy and unrelated working copies remain preserved; no main merge. Evidence: `native-ios/QA/artifacts/cinematic-themes-usb-final/summary.json`. Technical launch survival is distinct from user functional/visual approval. Previous disconnected attempts remain historical; no tests were rerun for this deployment-only follow-up. Independent CI and prior manual QA gaps remain as recorded below. A subsequent documentation-only commit records this receipt.

## Publication and historical pending deployment


Published application source **`3c3aa362be6708abe2c1f9028dc3d9f81bde5899`**, tree `9042b59b53a43b9e66a9560f06319af4c3d29726`, on unmerged `codex/default-theme-gate1`. All **180** app/resource/test inputs match the frozen final test/capture manifest and published commit, with zero mismatches. Signed build copy matches except the established App Group substitution. A subsequent QA-only commit records this result without changing application inputs.

Permanent deployment script executed with the existing team/bundle/paired iPhone selector. It stopped safely at device discovery: paired **iPhone 16 Plus / iOS 27.2.1** reports **localNetwork transport, tunnel disconnected**. No available USB fallback was detected by the script. **Theme update NOT installed; normal launch/15-second survival is BLOCKED/unexecuted.** No app build was installed or user data touched by this attempt. Last normally installed source remains `ae4842f325960359fbc0fc22e30458e39b06e877`. Reconnect/unlock the paired iPhone to resume; do not uninstall/reset it.

Exact-source [Daily Home QA #245](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/50562995622) observed **pending**, [Daily Journal QA #16](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/50562995620) **in progress**. No independent theme CI pass is claimed. Prior graph-source CI #244/#15 remains separate.

Preserved unrelated older 20-line milestone/report copies, H01/P02/P03 tracker edits, Watch scheme changes and workspace user data. No production configuration change, main merge, data reset or HealthKit enablement. Remaining gates: exact-source independent CI, user visual acceptance, dedicated live-provider/hardware protection checks, and prior real widget/AppIntent/Watch/Live Activity/audio findings. This package does not claim to resolve unrelated historical UI/keyboard issues.
