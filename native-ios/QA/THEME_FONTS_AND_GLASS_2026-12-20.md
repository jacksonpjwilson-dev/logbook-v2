# Clearer shared glass and theme typography — December 20

Application source **`dc16b30f7baadc9fafaeea6962d69ef3211fc76f`**, tree `fe08b0f76b6f3e15c3ecc69198b3640700e3c6f4`, branch `codex/default-theme-gate1`, unmerged. Latest user request uses the bottom-right Daily widget as a transparency reference and asks for typography matching each theme, specifically a sharper Cybernetic face. [Request and mapping](../../docs/theme-transparency-typography-2026-12-20/REQUEST.md).

All four Daily widgets already used the same material renderer; wallpaper position and lighting made their apparent clarity differ. Shared cinematic surface opacity is now **0.76**, with the existing theme tint darkened by 30% to protect text contrast, restrained 0.04 reflection (0.06 metallic), and only **0.18** underlying material opacity. This produces visibly greater wallpaper detail without applying opacity to content/text. Every widget uses the same theme rules; no category background fills or size-specific opacity. Legacy non-solid materials also use lighter frosting; solid theme identity stays opaque. Equal material settings do not make different wallpaper regions optically identical.

## Theme fonts

System fonts retain existing sizes, weights, dynamic system text styles and fit rules, with no new downloads/dependencies. Shared palette typography is preserved through section palette caching, and its profile is included in the cache identity.

| Profile | Themes | Display face |
|---|---|---|
| Technical | Cybernetic, Neon Gradient | System monospaced — sharper headings and numbers |
| Editorial | Imperial, Midnight Luxe, Coastal Minimal | System serif |
| Modern | Modern Clean, Monochrome Pro, Premium Glass, Slate Glass, Monochrome, Event Horizon, Holographic, Glacier, Apex, Obsidian Flame | Standard system |
| Soft | Default, Sunset Vibes, Ocean Breeze, Soft Pastel, Mountain Dawn, Cherry Blossom, Arctic Mountain, Midnight Glass, Teal & Coral, Aurora | Rounded system |

Readable body text uses standard system treatment, rounded for the softer profile where inherited. Theme display faces replace hard-coded rounded headings/numbers in dashboard widgets, title, calendar, app detail screens, setup, native nutrition/next-workout widgets and theme previews. Privacy-only individual Lock Screen metrics retain their native system treatment. Existing layouts/content/navigation/records and Large-only macro-ring policy remain unchanged. No HealthKit enablement or production configuration change.

Actual screenshot review caught and corrected an inherited font-design override that was suppressing the display faces, then a monospaced weight value that truncated. Root font defaults now allow explicit themed display fonts to render; numeric check-in text can fit down to 0.5 without changing outer geometry. These issues were corrected before publication. An early UI run was intentionally interrupted only for this superseded candidate; its partial output is preserved and not counted as a final pass. No tests/assertions removed or weakened.

## Verification and visual evidence

Xcode **27.2 (27B52)**. Final source complete unit run on **iPhone 16 Simulator / iOS 27.2 (24B8117)**: **153 passed / 0 failed / 2 skipped**, 155 total, including a regression check that all section palettes retain each theme's typography and material values. Skips remain the dedicated live-provider workflow and hardware Data Protection unavailable on Simulator. Earlier candidate unit runs overlap and are not summed. Generic Simulator build-for-testing passed.

Final source UI on **iPhone 18 Pro Simulator / iOS 27.2**: **2 passed / 0 failed / 0 skipped**, covering ten representative Holographic/Imperial Food/Training/Sleep/Weight/History captures, all eight themes × four populated pages and eight empty Daily states (50 UI captures). All final Training/Nutrition/Progress/detail/empty contact sheets inspected. No structured runtime warnings in the final UI result. Combined final units + targeted UI: **155 passed / 0 failed / 2 skipped**, 157 executed. **66 other UI tests unexecuted locally**; canonical discovery 155 unit + 68 UI = 223. Do not infer a complete UI-suite pass.

Final source manual Daily captures on iPhone 16: all eight new themes plus Default, Midnight Luxe and Neon Gradient, isolated synthetic records. [All eleven styles](theme-fonts-2026-12-20/contact-sheet.jpg), [Cybernetic](theme-fonts-2026-12-20/cybernetic.jpg), [Imperial](theme-fonts-2026-12-20/imperial.jpg). All eleven contact-sheet views and the technical/editorial full-size images inspected: artwork detail is visible through large/medium/small cards; complete personalized title and numeric weight are visible with the intended different fonts. Macro colors/green completion, neutral text, empty tracks, original illustrations, page dots/dock and footprints preserved. Some narrow empty Habits labels/count clipping at the existing compact threshold remains a prior layout limitation, not claimed fixed here. User visual acceptance remains separate.

Private evidence: `artifacts/theme-fonts/VerifiedUnits.xcresult`, `VerifiedUI.xcresult`, `verified-daily/capture-manifest.json`, `final-source-manifest.json` (180 app/resource/test inputs), preflight/candidate images and interrupted UI result. JPEGs are format conversion only; contact sheet is presentation of original actual captures, not a rendering of the app. No artwork was regenerated or replaced in this task.

## Deployment and independent CI

Initial permanent-script attempts stopped safely at discovery while the phone was disconnected; no unavailable attempt is counted as an installation. Once reconnected, the permanent script completed signed app/widget/Watch build, strict code-signature validation and over-install on **iPhone 16 Plus / iOS 27.2.1** using actual **localNetwork Wi-Fi**. **This update is installed.** Normal PID **9533** remained alive for **15 seconds**. Source **`dc16b30f7baadc9fafaeea6962d69ef3211fc76f`**; all **180** inputs match the frozen final test/capture manifest, published source and installed copy except the established signing-copy App Group substitution. Independent generic signed build and strict codesign also passed while the phone was initially unavailable. Existing identity/data preserved. Installation, normal launch survival and functional/UI/user visual acceptance remain distinct evidence. Final receipt: `artifacts/theme-fonts/final-deploy/summary.json`. A subsequent documentation-only child records these results without changing application inputs.

Exact-source [Daily Home QA #248](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/50585489463) and [Daily Journal QA #19](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/50585489508) observed in progress, not passed. Outstanding prior CI/full UI/widget/AppIntent/Watch/Live Activity/audio/user visual gates remain. Unrelated older milestone/report/tracker edits, Watch scheme and workspace user data are preserved and excluded.
