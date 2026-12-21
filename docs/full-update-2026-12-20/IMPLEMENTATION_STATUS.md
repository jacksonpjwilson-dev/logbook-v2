# Full update — implementation status

Starting checkpoint: e3aa8b94e11d17116cb576137f9cb177d332b00a (QA-only child of installed dc16b30f7baadc9fafaeea6962d69ef3211fc76f).

Read both supplied prompt copies in full and confirmed byte identity. Inspected all five reference images. Latest explicit package controls scoped conflicts; existing upper Food, Training and Sleep layouts and dashboard geometry remain protected.

## Planned checkpoints

1. Food date-scoped deletion, guarded undo, orphan reassignment, explicit controls, complete library and lower Food cards (A–C).
2. Plan editing, anatomical rendering/metadata, lower Training/Sleep, chart audit and control clarity (D–F, H–I).
3. Practical exercise catalog with individually reviewed licensed media and exact coverage accounting (G).
4. Four specified theme removals with safe migration, grouped gallery, fourteen original high-resolution themes (J–K).
5. Targeted regressions, actual Simulator comparisons on two sizes, signed physical deployment and consolidated QA (L).

## Current evidence

- Prior task complete: source dc16b30 installed on iPhone 16 Plus/iOS 27.2.1, actual localNetwork transport, 15-second launch survival. Prior unit/UI totals 155 passed, 0 failed, 2 skipped; 66 other UI tests unexecuted. See existing typography/glass QA.
- Prior source CI Daily Home #248 and Daily Journal #19 completed with UI failures; device-specific counts and unresolved findings are preserved in the Food report/current milestone.
- Food root cause: removeMeal archives a global template while keeping log snapshots; ScrollView entry swipe actions lack a reliable visible deletion control. Preserve archive semantics and add separate selected-day log deletion.
- IN PROGRESS: dated deletion/undo/reassignment store APIs, explicit entry/day-meal controls and clarified template archiving. Initial store run: 50 passed/2 failed assertions within 52 tests, exposing exact-Date equality after repository serialization. Replaced timestamp equality with a persisted deletion-operation UUID; repair run: **52 passed/0 failed/0 skipped**, iPhone 16 Simulator/iOS 27.2, Xcode 27.2. This proves the store subset only, not visual or device behavior. Evidence: ignored `QA/artifacts/full-update-2026-12-20/FoodStoreRepair.xcresult`.
- IN PROGRESS: saved Food Library with A–Z unit groups, search, shared explicit quantity confirmation, editable reference values and reversible definition archiving. Lower Food now uses theme cards for hydration, seven-day trends/history, library and recipes/tools. Upper summary/logging/meal structure retained. New build and targeted UI checks running; no visual completion claimed.
- All other package work NOT STARTED. No theme or catalog coverage claimed.

## Preservation

Pre-existing QA/milestone working copies, H01/P02/P03 tracker edits, Watch scheme and local Xcode workspace user data remain outside this task. No data erasure, uninstall, signing identity changes or HealthKit activation.

## Checkpoint 1 validation

Final compiled source: complete units 158/0/2 and complete library archive UI 1/0/0 on iPhone 16/iOS 27.2. iPhone 18 Pro 54 store +4 focused UI 58/0/0 before final contrast-only changes. Published source 77bfe43433c859694b9a5dae6481f56b11cfb2e4; deployment attempted but pending paired-iPhone availability. Initial lower Food cards are implemented; compactness, chart date-label spacing and advanced-action consolidation remain with checkpoint 2. Full package remains IN PROGRESS. Prior dc16b30 CI jobs completed with UI failures; see current milestone and Food QA.

## Checkpoint 2 in progress

Published checkpoint 2 source 31bf96153537418cadfbe73a30c0c21a2b28b108, tree 32a94bcf7a813909c84d930cb3a9c1739c2bb37f. Added explicit-target precedence and case normalization; one-time migration of six approved legacy empty splits; active-session target snapshots; consistent Home/Training/detail consumers and secondary/neutral behavior. Realistic masks retained, primary/secondary visibility refined. Six map captures passed UI assertions and all seven maps (including neutral) were inspected; actual zero-exercise Chest and Shoulders detail editing/relaunch also passed.

Plan rows now expose visible move/replace/remove menus with confirmation, preserve row/set/rest identity, protect active/completed snapshots and rotation, and reject empty-plan starts/empty saved workouts while preserving explicit Quick Workout drafts. Native iOS 27 menu-origin confirmations may omit a Cancel button; UI check verifies outside dismissal preserves the row before explicit removal. Full units currently 164 passed/0 failed/2 skipped (166 cases), and plan controls UI passed on iPhone 16. Second-size full units passed, as did the zero-exercise target UI.

Lower Food/Training/Sleep cards and chart audit underway: daily completed-workout graph removed, volume retained with kg/lb×reps, day-level date ticks, empty chart filler suppressed, secondary data actions in menus. Lower-history smoke test initially used a QA-only screen with no Home dock, then the wrong title capitalization (Food history vs existing Food History). Those were test setup/locator defects, not established app navigation bugs. A full-width Food history control was added as a usability improvement; final corrected route check passed 1/0/0 on iPhone 18 Pro. Three lower-page captures inspected. Final empty-plan header fitting check passed 1/0/0 on iPhone 16; two captures inspected.

No catalog expansion or fourteen-theme implementation yet. Checkpoint 2 is installed on iPhone 16 Plus/iOS 27.2.1 via actual localNetwork Wi-Fi. Signed build/strict codesign passed; normal PID 11374 survived 15 seconds; all 180 frozen inputs match source/deployed copy except established App Group substitution.

## Checkpoint 3 in progress — exercise library

Published catalog source c2821c8645575309731d81f417a8ce5ac2a6ec2e (tree2273c9e4040fed63ecfeb16df002bf079e14b03a), based on bb564fe QA child of deployed31bf961. Shared Library/add/replace browser now has aliases, primary-muscle/equipment filters, technique disclosure, actual personal history, explicit Add to Workout and snapshot-safe primary/secondary arrays. Versioned catalog merge appends new stable IDs without replacing personal definitions or duplicate custom names.

Catalog: 158 preserved builtin identities +203 selected additions =361 entries (361 exact unique names; aliases not counted). JSON data is pinned to free-exercise-db a304abf2afcf2d2e89db658431f2a1ae52b5ebf1 under its explicit Unlicense; its uncertain-rights images are excluded. Selection/normalization/target/mode corrections and reproducible scripts are in ci/exercise-catalog. Reviewed licensed wger media: 30 entries,59 unmodified original/official-thumbnail position images, ~2.8MiB;331 entries lack accurate licensed demonstrations. coverage.csv records every gap. All46 initial candidates and66 selected-author paired positions were visually inspected. Rejected wrong leg-extension images under leg-curl/hip-thrust labels, uncertain/watermarked images, ambiguous fly and bilateral images under a one-arm label. Corrected normal barbell-row media mapping. Image formats follow signatures, not misleading URL suffixes. Attribution/rights are exposed in details.

Local evidence: CatalogBrowserBaseline7/0/0. CatalogMigrationAndBrowser68 units passed, plan-actions UI passed; Library UI failed an incorrect standalone-label locator because iOS combines LabeledContent accessibility. CatalogMediaAndBrowserRepair68 units passed; Library then exposed an actual empty-center Menu hit defect. Full-width bordered Add to Workout fixed it, CatalogMenuHitRepair1/0/0. CatalogCheckpointValidation complete170 units168/0/2 plus Library persistence UI passed on iPhone16. Its demonstration test used an invalid dark alias; the dark claim is rejected. CatalogFinalSecondSize2/0/0 on iPhone18Pro uses actual Default/Midnight Glass and persistence; raw captures show one blank Default canvas. Earlier first-size capture was a transient narrow application crop, whereas another Default capture renders images. Final CatalogStableVisualInk passed1/0/0 with actual Default/Midnight Glass full-screen captures and a black-ink pixel assertion. Both flattened/reduced review copies inspected with visible paired diagrams and readable controls. No application image defect was established; earlier partial/blank preview evidence excluded.

Frozen298-input manifest matches published source. Source is pushed and installed: iPhone16Plus/iOS27.2.1, actual wiredUSB, normalPID12553 alive15s, all298 inputs matched. Update scoped QA/tracker and publish the QA-only child. Preserve unrelated older QA/Xcode working copies. Do not include untracked reference art automatically.

Latest prior-source CI inspected: 31bf961 Daily Journal#21 (50640939160) both iPhone16/SE iOS26.5 units164/0/2, targetedUI27/2/1 (30cases). Failures are supplements per-item control and old Phase4 hardcoded17-theme count. Daily Home#250 (50640939170) both complete UI jobs still observed running;18Pro tests unexecuted despite successful wrapper. Food predecessor #20 failed/#249cancelled. Preserve old findings; final package CI remains required. Supported-size requirements explicitly permit Medium supplements to show compact checklist only where space permits and reserve full checklist/MarkAll for Large; diagnose test setup against this authority rather than forcing overflow into the fixed medium footprint.

No theme source or art edits yet. Four-retirement/fourteen-addition checkpoint remains next, followed by full regressions and actual reference comparisons. Three theme sheets reread visually during this checkpoint for planning only.

Observed catalog deployment: Permanent script built/signed app/widget/Watch, passed strict codesign and over-installed on iPhone 16 Plus/iOS 27.2.1 (24B156) via actual wired USB. Normal PID12553 survived15 seconds. All298 frozen app/test/resource inputs match published/deployed source except established App Group substitution. App data, identity, HealthKit-off policy and unrelated QA/Xcode copies preserved.

## Checkpoint 4 in progress — native artwork and grouped themes

Fourteen original native1440×3200 sRGB wallpapers rendered using deterministic Core Graphics geometry, fine grain, bevels/shadows and original corner relief. No reference pixels/upscaling, baked UI or stock imagery. Sources and checksums: ci/theme-art. All fourteen artwork-only compositions inspected as a contact sheet; Titan machining stroke corrected. Integrated exact approved names, separate neutral sculpted/performance materials, centralized header/card foregrounds and typography. Four retired IDs remain decodable but are excluded from selection and migrated to Default only; other preferences/layouts preserved. Shared gallery is grouped into four collections.

Local iPhone16/iOS27.2 ThemeIntegrationBaseline: complete171 units169passed/0failed/2skipped; two targeted UI cases2passed/0failed/0skipped. Both prior CI failures reproduced first: old17-theme assertion and a Medium supplements test expecting Large-only checklist controls. Updated exact35-theme selectable inventory and explicitly selected Large with space, preserving individual/MarkAll/Undo/persistence assertions. One intermediate repair had a wrong Other-vs-CollectionView locator; corrected with type-independent identifier lookup. A sandbox-restricted Xcode attempt was stopped individually and rerun with host services; no Simulator resets or other project shutdowns.

First actual Olympian18Pro capture inspected: readable light neutral surfaces and distinct progress. Preliminary CLI batch used a fixed2s startup delay and captured launch blanks for several themes; these are rejected as visual acceptance evidence. XCTest visual capture now waits for actual Home controls and captures all four pages for each theme, plus grouped-gallery persistence. Final two-size screenshot comparison, internal pages, full UI/CI and device deployment still pending. Do not mark theme visual work complete from the unit/build pass.

Gallery selection/persistence passed1/0/0 on iPhone16. First new capture flow failed a StaticText-only title locator; existing title is exposed as a generic accessibility element. Corrected to the same type-independent identifier query used by existing title tests, retaining existence and geometry assertions. Rerunning only that affected flow; no full-suite restart. ThemeIntegrationBaseline application inputs precede the additional import/transact retirement normalization; final units will be repeated against the eventual frozen source. Added a native-asset dimension/exact14-name unit check for final validation.

## Queued after this package

Read the complete new workout interface/units request and inspected all three supplied screenshots (expanded clustered steppers/white-on-white controls, oversized target/start containers, collapsed rows). Archived verbatim as docs/WORKOUT_INTERFACE_REQUEST_2026-12-20.md. User explicitly says to finish current/previous work first, then implement automatically as a separate checkpoint. Do not start that redesign or lbs/kg investigation until this package's checkpoint and verification are complete. Preserve all rest/session/history/Watch/Live Activity behavior and do not reinterpret historical weights without evidence.

Final-art candidate target runs: iPhone16 fiveUI5/0/0; iPhone18Pro complete172units170/0/2 plus3UI3/0/0. Each captured all14×4 pages;18Pro also empty/populated Olympian/Blueprint/Cocoa internal upper/lower Food/Sleep/Training and History. Both completed and exported. Daily/contact/reference review exposed additional Cocoa footer/date contrast issues; corrective iteration remains required, so not yet visually complete. All326 frozen inputs still match that candidate.

Catalog-source independent CI Journal#22 complete both16/SE170units168/0/2, focused30UI27/2/1. Home#251 wrappers cancelled: SE complete76UI63/12/1 before evidence packaging timeout;16 partial completed67UI59/7/1, nine other cases interrupted/unexecuted;18Pro all test steps skipped/unexecuted. Actual completed logs read. Additional Food copy/manual, program switching, water recovery, split editing/catalog, custom-water keyboard, SE progression/check-in/plan-row findings queued for targeted diagnosis. Two local focused reproduction runs now active, not full-suite restarts. Device info probe established actual wired CoreDevice tunnel without resetting configuration; reassess at deployment time.

## Reproduced CI findings and repairs underway

RemainingCIFailuresBaseline16: sixUI2passed/4failed/0skipped. Food copy and manual-food edit/history/recovery passed (the manual workflow progressed for409s, not a simulator stall). RemainingCIFailuresBaseline18: fourUI4/0/0 (check-in, progression accept/decline and plan actions). Four failures diagnosed from hierarchy/log evidence: expanded alphabetical catalogue virtualizes the Flat bench result under broad “bench” search; program selector rows virtualized after returning from a workout; custom-water test still sought removed Tools disclosure; and the consolidated Hydration screen had lost access to the existing water editor. First three corrected as test navigation/setup, preserving exact values and rotation/search assertions. App fix restores dated water-history navigation to the existing editor, selected-day quick/custom logging and real unset-goal presentation (no invented3000mL target). Recovery test now also checks exact875mL restoration and relaunch. Retired “250 of” fixture assertions were replaced with exact250mL/unset-goal checks because that fixture never configured a goal.

RemainingCIRepairs16 currently active: complete173units171/0/2 passed; program switching repair passed. Three remaining targeted cases in progress. Later one-line standalone-control material radius fitting and the two unselected fixture assertions postdate that build and require final compilation; no whole-final-source claim yet.

PerformanceContrastFinal18 completed:173units171/0/2 and3UI3/0/0. All14×4 Home captures and42 representative light/dark/empty/populated internal captures exported. Cocoa footer white, date foreground and narrow status lighting protection inspected; standalone Food controls now have neutral protection. Fourteenth native artwork and all three original reference sheets inspected; full comparison/final artifact indexing still underway. This visual build precedes hydration-only restoration; record scope accurately.

CI orchestration: old Home#251 ran53 focusedUI then the full suite in the same180min job and timed out during/after complete UI. Keep a small preflight, retain complete unit/UI suites unchanged, and allow240min for35-theme coverage. Daily Journal retains its independent broader focused flow. YAML parsed; actual new-source CI remains pending. No tests removed, no meaningful assertions weakened, no production/signing changes.

### Resumed final checks
RemainingCIRepairs16 completed173 units171/0/2 and4 UI4/0/0. CompleteFinal16 launched once against frozen production inputs; preserve results. First navigation case failed at stale CollectionView during initial History transition; explicit destination readiness assertions added and isolated NavigationReadiness18 running. No full-suite success inferred. New theme deployment still pending.
