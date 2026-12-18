## December 18 — stronger section colours and Home swipe optimization installed

Published/deployed source **`d17b02ac3552cdac0bf9e4324b02d7a3e4b8b0a0`**, branch `codex/default-theme-gate1`, unmerged. Stronger theme-aware green Food, blue Training, purple Sleep, gold Progress and complementary section surfaces preserve existing geometry and data. Bounded thread-safe caches reuse immutable palettes, contrast results and protected surfaces; Home prewarms the active theme. Weekly Summary caches derived records and refreshes on food/sleep/weight/completed-session changes, local-day changes and significant time changes. Unrelated Progress widgets no longer enumerate exercise choices on appearance.

Exact-source physical tests on **iPhone 16 Plus / iOS 27.2.1 (24B156)**, Xcode 27.2: **units 140 passed / 0 failed / 1 skipped; targeted UI 3 passed / 0 failed / 0 skipped**. Includes all-theme numerical contrast, empty summary/History routing, twelve native swipes (two forward/back cycles), and four-page captures in Default, Gold and Midnight Glass. Total **143/0/1**, 144 executed. Swipe navigation stability is verified; frame-rate improvement and user's visual acceptance are not proven by XCTest. Full final-source UI remains unexecuted locally.

Permanent script built/signed app, widget and Watch targets and installed over the existing identity using actual **localNetwork Wi-Fi**. Normal PID **69244** survived **15 seconds**. Source proof matches **132 application/resource + 24 test inputs**, zero mismatches except the approved signing-copy App Group substitution. User data and unrelated QA/Xcode changes are preserved; HealthKit remains off.

Exact-source [full CI #239](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/50340424797) and [Daily Journal #10](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/50340424849) are pending, not passed. Expected discovery **141 unit + 51 UI = 192**. Prior all-theme page-readiness and manual widget/Watch/audio gaps remain open. See [focused QA report](../native-ios/QA/STRONG_TINTS_AND_SWIPES_2026-12-18.md). Physical work is finished; queued CI can run with the Mac closed after this QA checkpoint is published. Next milestone: inspect final CI artifacts, resolve observed regressions, and obtain visual/perceptual approval.

## December 18 — Phase 5 and section-colour update installed; CI pending

**Installed source `1ffc9d9f6e836e92abec62c3990a105179accbc1`**, on `codex/default-theme-gate1`, unmerged. Permanent deployment script built/signed app, widget and Watch targets, installed over the existing identity on **iPhone 16 Plus / iOS 27.2.1 (24B156)** using actual **localNetwork Wi-Fi**, and normal PID **69170** survived **15 seconds**. All **132 tracked application/resource inputs** match the published source and deployment copy, allowing only the approved signing-copy App Group substitution. Existing unrelated QA/Watch scheme/workspace copies remain excluded.

Functional repairs checkpoint `86bc11fa651960a4b6fe6438295f786044578a1a`: seven outstanding Food/Training/native-widget journeys passed across the preserved targeted runs. Section colours now adapt to every theme, with readable foregrounds and section-tinted app/native Home Screen widgets. Weekly Summary fills the former vacant heatmap row once, preserves occupied custom slots/removal choices, and derives real workouts, logged food days, recorded-night average and recorded weight change; it opens History.

Physical unit suite at `f2759b23f9e9949fa52609279beb9aaafd3c78cf`: **140 passed / 0 failed / 1 skipped**. Candidate `694b113` targeted UI: **5/2/0**; the failed first-open case was obstructed by PiP, and the summary button's accessible label was corrected. Final two physical retries at `f2759b2`: **2/0/0**. The deployed child source only qualifies a palette property to compile with CI's older Swift compiler; local signed build/install/launch passed, but exact-source CI is not yet observed. Counts overlap; do not sum candidate retries as unique full-suite passes.

Final-source [full CI #238](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/50336412148) and [Daily Journal #9](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/50336412384) are **pending**, not passed. Expected discovery **141 unit + 50 UI = 191**. Long all-theme page-readiness verification, complete final-source UI, visual approval and real widget/Watch/audio checks remain open. No local Simulator sessions were started/stopped/erased. See [complete December 18 QA](../native-ios/QA/SECTION_COLOURS_2026-12-18.md). Next: inspect exact-source CI and remedy observed failures; user can close the Mac after this published QA checkpoint because no local test/deploy process remains necessary. HealthKit stays off; authentication backend remains deferred.

## December 17 — paused at user request; partially verified

Resume the active Phase 5 repairs before the queued section-colour request in `docs/SECTION_COLOUR_REQUEST_2026-12-17.md`. Latest compiled/published application source is **`1472701023bf5b1ce0beeefe1ad3b73d0d85cd84`**, tree `298066107199d78a67927b5ef7a9fe511eabd3b9`. This pause checkpoint additionally gives the Training edit-mode button a unique accessibility identifier and updates its test query; that small follow-up is **uncompiled/unexecuted** and must be checked next. No redesign or deployment is part of this pause.

- iPhone 16 Plus / iOS 27.2.1, source `5e9303d`: complete units **134 passed / 0 failed / 1 skipped** (live provider); five journal UI cases **5/0/0**, small-widget UI **1/0/0**. Real hardware protection passed. Sixteen fresh journal screenshots retained in `native-ios/QA/artifacts/phase5/screenshots-iphone-final/`, synthetic records, Default and Midnight Glass. Visual approval remains separate.
- Source `5e9303d`, Daily Journal #5: iPhone 16 and SE each complete units **133/0/2**, targeted UI **11/0/1**. Audio and hardware protection are skipped on Simulator, not passes.
- Physical full UI at `5e9303d` was interrupted only after the user confirmed a floating video overlay: **2 passed / 5 failed / 0 skipped**, one case interrupted and remaining cases unexecuted. Preserve the result bundle; do not call this a completed full suite. Unobstructed targeted retry: **3/1/0**. Both Settings tests and the sleep/nap/weight/supplement workflow passed; category history still failed because the test left the Weight saved alert up.
- Source `1472701`, signed build passed, 127 application and 22 test inputs match with zero mismatches. Latest physical targeted run: **4 passed / 2 failed / 0 skipped**. Category history, Home routing, personal/recent/search selected-date preservation, and light/dark/Ocean internal navigation passed. Workout reorder assertions passed but ending edit mode hit two Done buttons; the follow-up unique identifier in this checkpoint is not yet tested. Whole-item quantity confirmation now closes, but the next Manage tap did not open Manage meals before Remove Meal 4; the snapshot still shows Meal 4 with one item / 500 kcal. Investigate and wait for actual foreground navigation rather than weakening retention/removal assertions.
- Earlier full #234 focused iPhone 16 gate at `5e9303d`: units **57/0/1** (58 executed), UI **21/4/1** (26 executed), overlapping other results. Its four failures were ambiguous Done/recent queries, old Food title, and nested quantity dismissal. These have follow-ups; complete-suite results are still pending. Do not aggregate overlapping cases.

No local xcodebuild remains running. CI is left intact: current-source Daily Journal #6 (`50221995836`) running; full #235 (`50221995875`) queued behind #234 (`50217326364`). Inspect their actual final logs/artifacts on resumption. Do not restart successful suites wholesale. The current-source complete local UI suite remains outstanding; prior full attempt is incomplete.

The phone reconnected over actual **localNetwork Wi-Fi** and was unlocked; USB was not detected. The permanent deployment script had stopped safely while unavailable, before later reconnection. **Final Phase 5 update has not been installed via the deployment workflow or launch-survival verified.** Signed synthetic XCTest copies ran under the existing identity; this is not normal-app deployment acceptance. Last normal deployment/15-second launch evidence remains `37f71d3`. Resume relevant checks, run `ci/deploy-iphone.py` over the existing app when connected, verify 15-second normal launch, and record exact source/transport. Preserve all user data, HealthKit-off policy and unrelated QA/Xcode work. Branch remains unmerged.

Local evidence: `native-ios/QA/artifacts/phase5/device-tests/{NavigationRepairUnits,NavigationRepairJournals,NavigationRepairUI,NavigationRepairFullUI,UnobstructedNavigationUI,FinalFollowupTargeted}.xcresult`; corresponding logs `/private/tmp/phase5-device-{units,journals-ui,navigation-ui,full-ui,unobstructed-ui,final-targeted}.log`. Interrupted overlay evidence and unobstructed attachments are separately exported. Final follow-up build: `/private/tmp/phase5-final-followup-build.log`. No automatic reminder or new implementation is scheduled.

## December 17 — Phase 5 navigation repair; final checks running

Source `5e9303de94e89540b00940aa7d37b8dae6f8e2bf` fixes Sleep dock routing, preserves My Foods access, separates workout editor/card identities and updates test journeys without weakening data assertions. Signed app/widget/Watch/test build passed; 127 application and 22 test inputs match. Full prior-source iPhone 16 results: units **133/0/2**, UI **33/14/1**; failures remain under remediation. Current-source Daily Journal #5 and full #234 are running, not passed. See `native-ios/QA/PHASE_5_2026-12-16.md` for device-specific evidence and source history.

**Phase 5 is not installed.** The user reported USB/unlock, but Xcode still reports the iPhone unavailable, with no USB iPhone detected; deployment script stopped safely before installation. Last confirmed installation remains `37f71d3`. Continue current-source CI and fix observed failures, then deploy/verify 15-second survival when reachable. Preserve unrelated QA/Xcode changes; no HealthKit enablement, reset or main merge.

## December 16 — Phase 5 implemented checkpoint; iOS verification pending

Application implementation `b5aa753d584b524b3665bb1e0208f65602f6f447`; latest CI/test revision `53b5f3994d47894b81c3519df5c2b0933dc308f1` has identical app inputs. Daily first-open, confirmed quantity entry and purpose-built internal journals are implemented; management/recovery remains accessible. Signed app/widget/Watch/test build passed. Host checks **34 passed / 0 failed / 0 skipped**, overlapping iOS units. Signed build inputs: 127 app/resource and 22 tests matched. **Phase 5 is not installed**; deployment stopped safely on unavailable iPhone. Last confirmed installed app remains `37f71d3`.

[Daily Journal #2](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/49812819869) and [full #231](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/49812819827) are queued/pending, not passed. Prior #229 full UI passed 42/0/1 on iPhone 16 and SE; each unit suite 124/2/1 exposed simulator-specific audio-option/protection checks, now corrected without changing app behavior or physical assertions. Initial new workflow found no requested devices before XCTest; exact ephemeral-runner preparation is fixed. See [Phase 5 QA](../native-ios/QA/PHASE_5_2026-12-16.md). Next: complete exact-source iOS tests, inspect before/after captures, repair observed navigation gaps, then install/launch once the phone is available. This phase remains partially verified and unmerged. Preserve unrelated QA/Xcode copies; HealthKit disabled, auth backend deferred.

## December 14 — Phase 4 checkpoint; four separate Lock Screen widgets

Application source `47605d1036169faef97b0ec92ff3794dff7940bb` adds Sleep, Weight, Supplements and Next Workout — Small, retaining combined Daily Check-In. Larger calendar symbol boxes/no legend, heatmap retirement and ambient silent launch are implemented. Final signed device and generic Simulator test builds passed; host tests **6 passed / 0 failed / 0 skipped**. Final physical tests are **blocked/unexecuted**, because the paired iPhone is unavailable. [CI #229](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/49451007632) is pending, not passed.

Previous source `37f71d3` is installed over Wi-Fi and launch-verified for 15 seconds; **the latest four-widget update is not yet installed**. The deployment script stopped safely on unavailable device. See [complete Phase 4 evidence](../native-ios/QA/PHASE_4_2026-12-14.md) for per-candidate counts, prior failures/corrections, screenshots, actual audio observation and remaining manual checks. Next: reconnect/unlock, targeted four-widget UI/full units, install/launch, and finish independent CI. Preserve older QA/Xcode working copies; branch remains unmerged. Internal-page redesign and auth backend remain deferred; HealthKit disabled.

## Phase 4 entry — December 14

Previous implementation is installed and checkpointed at `69c2be8` (app `4e65faa`). CI #225 completed: iPhone 16 full 155/0/1; SE full 154/1/1, with a Settings test scrolling failure; focused navigation timeout passed in the full iPhone 16 run. A bounded-list-drag test correction retains all assertions and awaits CI. Preserve those exact results and the older unrelated working copies. Automatically proceed with the approved Phase 4 package: remove only redundant Monthly Activity heatmaps, shared four-indicator/blue-workout calendars across themes, native Daily Check-In Lock Screen widget and noninterrupting silent launch playback. Internal-page redesign is explicitly deferred.

## December 14 — usability and food update installed; independent verification pending

Application source **`4e65faa0e2e5015bb3d9fde7b9a3ef39aeb77520`**, tree `61ebf2e41b3debce1a195a949ee6b305644690fb`, on `codex/default-theme-gate1`, unmerged. Installed on **iPhone 16 Plus / iOS 27.2.1 (24B156)** using actual **localNetwork Wi-Fi**. Normal PID 41967 survived **15 seconds**. All 120 app/resource inputs and 17 test inputs match the published source and signed test/deployment copies, with only the approved signing-copy App Group substitution. A later QA-only checkpoint changes no application inputs.

Implemented and physically checked: navigation audit including History → Training, unlogged-day food statistics, informative 30-day weight scaling, five recorded-category monthly calendar symbols/exact-date routing, small/medium/large native calorie/macros/water and next-workout content, three default meals, removable/restorable meal slots retaining history, top-level custom-food entry and Whole item nutrition/quantity default 1 (grams/mL default 100). Existing imported extra meals are retained until the user removes them; stable import mappings respect removed slots on newer exports. Earlier Nutrition Targets and supplement repairs remain verified.

Final complete unit suite **117 passed / 0 failed / 1 skipped**; seven targeted physical UI tests **7/0/0**. Combined **124/0/1**, 125 executed cases. Host usability **10/0/0** and importer **13/0/0** overlap iOS units. Generic Simulator and signed device app/widget/Watch/test builds passed with Xcode 27.2 (27B52). Local Simulator runtime and 31 additional full UI cases remain unexecuted by the user's CI preference; no other simulator was stopped or erased. Full exact-source [CI #225](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/49388576273) is **pending** behind preserved #224, not passed. Expected full discovery 118 unit + 38 UI = 156. Prior #223 failures and reproduction/correction bundles are preserved in the [scoped QA report](../native-ios/QA/USABILITY_REPAIRS_2026-12-14.md).

Next milestone: complete exact-source CI on available devices and resolve observed failures; verify actual SpringBoard gallery/water AppIntent and remaining Watch/rest/visual acceptance gaps. Six shared widget view layouts and chart/calendar/meal screenshots were inspected as candidates, distinct from actual SpringBoard invocation or user visual approval. HealthKit remains disabled; authentication backend remains deferred. Preserve unrelated H01/P02/P03 rows, older 20-line QA/milestone notes and Watch scheme/workspace changes. No merge or production configuration changes.

## December 12 — Per-gram import correction installed and launch-verified

Application source **`2bbbd23781fe697db924d76c0971e826f999452c`**, on `codex/default-theme-gate1`. A later QA-only checkpoint changes no application inputs. The user's clarification exposed a missing legacy nutrient basis: **Per 1 g/mL** is now selectable alongside per-100 and per-serving choices. Gram/millilitre values scale directly by the logged amount; whole-item foods always retain a one-item basis. The existing two basis choices and stable identities are preserved. Re-selecting the correct basis creates an explicit conflict preview rather than duplicate records; existing values remain protected unless incoming conflicts are selected, and tombstones stay deleted.

The preview now shows mapped food calories for the entire source file, excluding unresolved archive-only entries and existing native records. Synthetic regression coverage includes 12.5 g, 125 mL and two whole items; correction of a previously mistaken per-100 import; repeat import; and deleted-record protection. The import UI test now checks that 50 g at 4 kcal/g previews 200 kcal. No real backup was used as a test fixture or applied to the device.

| Evidence / source | Passed | Failed | Skipped | Remaining limit |
|---|---:|---:|---:|---|
| Current source: macOS conversion XCTest | 8 | 0 | 0 | Synthetic data; not iOS/UI runtime proof |
| Current source: Xcode 27.2 (27B52) build-for-testing | n/a | n/a | n/a | App, widgets, Watch and tests compile; local Simulator suites not executed, per user preference |
| Current source: iPhone 16 Plus / iOS 27.2.1 (24B156) | signed build, install, launch survival | 0 observed build/install/launch failures after unlock | n/a | Functional import not performed; user must preview and confirm |
| Current source: CI #221 | 0 observed | 0 observed | 0 observed | Queued behind preserved #220; iOS tests unexecuted so far |
| Prior source `07bfbd6`: #220 iPhone 16 / iOS 26.5 | focused 27; complete units 93 | 0 in those completed suites | focused 0; complete units 1 | Complete UI suite still running at this checkpoint |
| Prior source `07bfbd6`: #220 iPhone SE (3rd generation) / iOS 26.5 | focused 27; complete units 93 | 0 in those completed suites | focused 0; complete units 1 | Complete UI suite still running at this checkpoint |

Focused and complete-unit counts overlap; do not add them as unique passes. The one complete-unit skip is the existing live-provider gate. The iPhone 18 Pro remains unavailable in #220: its successful wrapper is not an app-test pass. Prior-source results do not verify the per-gram correction. Current expected full discovery is 96 unit + 32 UI cases (128), including 11 importer unit tests and one importer UI test; all are unexecuted locally. CI [#221](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/49062620174) verifies the exact source above. Workflow concurrency now queues new revisions instead of cancelling active suites; [#220](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/49057403405) was left running and its completed focused/unit artifacts were retained.

Deployment: `ci/deploy-iphone.py` built and signed with the existing team, bundle, App Group, widget and Watch identities, verified strict/deep signing and installed over the existing app over actual **localNetwork wireless**. The initial launch was rejected as Locked. After the user unlocked the phone, a launch-only retry started PID 30110; it remained present after the required **15 seconds**. The failed original receipt is preserved separately. All 114 application source/resource inputs match the published source (only the approved signing-copy App Group substitution applies). No uninstall, reset, signing revocation, real-data import, Health access or production configuration change occurred. Evidence is retained in ignored `native-ios/QA/artifacts/per-unit-import/` and `per-unit-iphone/`.

D03/D04 remain **IN PROGRESS**; general restore/Replace/CSV and existing archive-only mapping gaps are unchanged. Unsupported source fields remain recoverable rather than fabricated. The user's original export and unrelated older QA edits, Watch scheme and workspace changes are preserved and excluded. Next: review **Per 1 g/mL** and file totals before explicitly importing; collect queued correction-specific CI/UI evidence and screenshots after #220 finishes. Installation and launch survival are verified; functional import and visual approval are distinct outstanding checks.

## December 12 — Legacy JSON importer: installed, partially verified

Application source: **`07bfbd6e7658fa0e75e4603d84257a3333ca773f`** on `codex/default-theme-gate1`. Any subsequent QA-only checkpoint does not change these application inputs. The Files-picker workflow requires unit/basis choices, previews counts and conflicting values, preserves current data by default, protects tombstones, verifies a durable pre-import safety backup and saves atomically. Repeated imports with the same choices are no-ops; corrected unit choices can be explicitly previewed and applied. Existing dated target history is retained, imported date-only workouts use their original local date, and reminders/widgets/Watch snapshots refresh after import.

| Verification | Passed | Failed | Skipped | Pending / limits |
|---|---:|---:|---:|---|
| macOS pure conversion XCTest (same six methods in iOS unit target) | 6 | 0 | 0 | Synthetic data only; not iOS/UI proof |
| Local Xcode 27.2 build-for-testing | n/a | n/a | n/a | App, widget, Watch and test targets compile; no local Simulator execution requested |
| iPhone 16 CI #220 | 0 observed | 0 observed | 0 observed | Focused gate running; no runtime results available yet |
| iPhone SE (3rd generation) CI #220 | 0 observed | 0 observed | 0 observed | Focused gate running; no runtime results available yet |
| iPhone 18 Pro CI #220 | 0 | 0 | 0 test cases | Device job completed without application testing; simulator availability gap, not an app pass |
| iPhone 16 Plus / iOS 27.2.1 (24B156) | signed build + install | 0 build/install | n/a | Launch and 15-second survival blocked by device lock |

CI: [run #220](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/49057403405), exact source above; nine importer unit cases and one synthetic import UI case are included in the focused gate and complete suites. Expected full discovery is 94 unit + 32 UI cases (126); these are unexecuted locally, not passes. The live-provider case remains an intentional full-unit skip when the suite runs. Earlier #218/#219 were superseded by correctness fixes; do not aggregate their incomplete executions into this source's totals or inherit Phase 3's successful results.

Device: the deployment script initially stopped while the phone was unavailable, then succeeded at signed build and installation after it reconnected over actual **`localNetwork` wireless**. Strict/deep signature validation passed; 114 application source/resource inputs match the published source, with only the script's approved App Group substitution in `SharedStateFile.swift`. The app was updated over its existing identity (`com.logbook.7hl7y5sp24`, team `7HL7Y5SP24`); no uninstall, reset, identity change or user import occurred. The script exited at launch with an explicit iOS Locked rejection. Installation is complete; launch survival and functional import remain unverified. The original launch receipt and a launch-only retry are preserved; both were rejected as Locked. No rebuild/reinstall was used for the retry. Evidence: ignored `native-ios/QA/artifacts/json-import-build/`, `json-import-signed-final/`, and `json-import-iphone-connected/`.

All original non-cloud sections are retained in a portable legacy archive. Inactive Firebase configuration is secured in the device-only Keychain, never connected or copied into portable state; retain the untouched original file for portability. Missing food definitions, unsupported schedule fields, absent timestamps, incomplete workout rows and sidecar data absent from the export are disclosed, not fabricated. Imported templates are available in the separate Imported web split program. See `native-ios/MIGRATION.md` for exact mapping and recovery instructions. Tests use synthetic data; the user's real export is unchanged, uncommitted and not uploaded to CI.

D03/D04 remain **IN PROGRESS**: general native backup restore/Replace, per-category CSVs, individual conflict choices, schedule activation and manual resolution of unavailable definitions remain follow-up work. Technical conversion evidence, installation, launch survival, functional import, screenshots and user visual approval are distinct. Existing QA findings, authentication deferral, disabled Health access and visual gates remain unchanged. The older QA edits (including H01/P02/P03), Watch scheme and user workspace are preserved and excluded from commits. Next: finish CI evidence, verify unlocked launch and review the in-app preview before the user applies real records.

# Current Logbook milestone — Daily Tracking & Progress

## Phase 3 — installed and independently tested

Verified source **`30b00ecabdc409bc877ea0e94c9848b862d49e70`**, tree `50e173bd36f0ae3721dc9ab802983deae9ac5d7a`, on `codex/default-theme-gate1`. [Actions #217](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/49027458342) completed successfully. Scope, source-specific failures/corrections, licensing and screenshot evidence: [Phase 3 QA record](../native-ios/QA/PHASE_3_2026-12-11.md). The branch remains unmerged.

CI used Xcode 26.6 / iOS 26.5 (23F77). P/F/S = passed / failed / skipped:

| Device | Focused gate | Complete units | Complete UI | Complete unique total |
|---|---:|---:|---:|---:|
| iPhone 16 | 17/0/0 | 84/0/1 | 31/0/0 | 115/0/1 |
| iPhone SE (3rd generation) | 17/0/0 | 84/0/1 | 31/0/0 | 115/0/1 |

The focused gate repeats eight unit and nine UI cases; it is not added to the unique total. The existing live-provider unit remains skipped. iPhone 18 Pro is unavailable on the runner: **116 unique app cases unexecuted**, despite its infrastructure wrapper succeeding. Local installed Xcode **27.2 (27B52)** passed application and 85-unit/31-UI target compilation. Local XCTest is **0/0/0, 116 unique cases unexecuted** under the user's CI preference; earlier local Simulator startup issues have not been revalidated. Five host infrastructure guards and 408 native contrast calculations passed separately from XCTest.

The updated app is **installed on iPhone 16 Plus / iOS 27.2.1 (24B156), via actual localNetwork wireless**. The reusable script passed the signed app/widget/Watch build, strict deep signature validation and over-installation. Its first launch was blocked by lock; after unlock, a launch-only retry succeeded and the same process was alive **102.1 seconds** later. Build checkout `9f045390f06bed2a1e6523487df6784a4f271991` has the same 112 application source/shared/resource inputs as verified `30b00ecabdc409bc877ea0e94c9848b862d49e70`; the intervening commit changes only UI tests and QA documentation. Installed-build comparison allows only the existing App Group identity transformation. User data and app/companion identities were retained; no uninstall/reset or certificate revocation occurred. Ignored deployment receipts: `native-ios/QA/artifacts/phase3-work/followup-iphone-deployment/`.

Targeted and full checks cover Sleep restore/delete/permanent removal, exact-date heatmap/calendar routing, Workout History/edit/recovery and rest-timer recovery, Food entry/history/copy/goals/hydration/recipes, manual workout rotation, setup/theme persistence and widget editing. Realistic anatomy, spacing, themed internal pages, contrast and shared gallery changes are implemented. App accessibility, offscreen Add Exercise and read-only preview regressions were corrected. Test input delivery and compact-viewport scrolling were synchronized while preserving exact expected values and meaningful assertions.

Reviewed 78 exact-source captures (62 focused +16 complete-suite Default Home frames), all 14 individual native anatomy renders, and 272 earlier Home captures whose renderers/assets/geometry are unchanged. Final full suites exported 270 library and 136 theme/page PNGs per device, plus eight page-readiness captures and workflow evidence. Screenshots remain review candidates. Outstanding: user's visual acceptance, full-screen contrast/VoiceOver/Dynamic Type audit, physical camera/system-widget/Watch/Live Activity workflows, local iOS 27.2 runtime verification and the existing 17-versus-19 reference/catalogue gap. Backend choice stays deferred; HealthKit stays disabled. Older QA findings remain recorded.

Next milestone: on-device review of the installed Phase 3 interface against the approved direction, then close the remaining scoped Daily Tracking & Progress requirements and physical/local verification gaps. Preserve the user's unrelated Watch scheme, xcuserdata, older QA paragraphs and tracker H01/P02/P03 working copies. The following checkpoint changes QA/requirements documentation only; the tested and installed application inputs remain the source above.

## Preserved Phase 2 checkpoint

Separate checkpoint `bc30d50ffed9c3edfb057bdd0c8a5dabda65df9b`; exact #211 tested source `36436e24192535c518ead77d32c05c9a9fa5bc0e`. Complete units on each available device **77/0/1**; complete UI SE **27/0/0**, iPhone 16 **25/2/0**; focused UI **3/0/0** each. Both suites completed naturally. Two capture-readiness failures remain recorded with their source-specific follow-up evidence; do not infer a green full visual matrix. Detailed history: [Phase 2 QA record](../native-ios/QA/PHASE_2_2026-11-28.md).

## November 28 UI refinements — current scope

App source: `3829e887ab97c8433bf0f96cbdfc8d7cd3a8283e` on `codex/default-theme-gate1`. The branch is unmerged. The compact 14-point-inset Home uses the user's approved rectangular 2×4 grid, with four pages and the fixed dock. Functional widgets are shared across all 17 existing themes; preview selection/hit regions and persistent selection are corrected. The supplied MP4 fills safe areas with bounded playback. Nine-stage local setup supports manual goals, draft resumption and Settings revisit; field edits save synchronously, and current-step validation permits returning to invalid later input while full completion remains validated. Accounts/provider choice are explicitly deferred; HealthKit stays disabled.

[Actions #193](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/46143514699) ran the full available suites on the final app source, using the iOS 18.5 simulator runtime. P/F/S = passed / failed / skipped.

| Device | Units P/F/S | UI P/F/S |
|---|---:|---:|
| iPhone 16 | 67/0/1 | 18/1/0 |
| iPhone SE (3rd generation) | 67/0/1 | 17/2/0 |

The iPhone 18 Pro app-test step was skipped because the runner lacks that simulator: 68 unit and 19 UI tests were unexecuted, not passed. Local Xcode 27.2 / iPhone 18 Pro / iOS 27.2 passed 67 unit tests (0 failed, 1 skipped) and the focused setup UI test (1/0/0) on the matching final source tree. Earlier final-source-equivalent visual code passed both CI theme matrices; the local matrix attempt at `92c17aa` failed before the gallery after Head Quarter interrupted the Settings tap. The overnight local full attempt at `543cb66` retained 11 UI passes, 4 failures, 1 interrupted test and 3 unstarted refinement tests; its result bundle was unreadable after cancellation. These attempts are not a green full local run.

Full results, failures, root causes and screenshot limits: [UI refinements QA report](../native-ios/QA/UI_REFINEMENTS_2026-11-26.md). The live-provider unit skip remains a skip. Remaining old QA failures stay open; remediation is still suspended. Existing Xcode and unrelated QA working copies remain excluded from task commits.

Final source passed simulator compilation, signed iOS build including widget and Watch companion, and strict signature validation. The installed source is `3829e887ab97c8433bf0f96cbdfc8d7cd3a8283e` on iPhone 16 Plus / iOS 27.2.1 (24B156), installed over the existing app via the connected local-network transport on November 28. Launch verification was explicitly deferred by the user and was not attempted. Data and installed identities were preserved.

Next milestone: automatically proceed with the November 28 Phase 2 package after publishing this separate checkpoint. Preserve the approved container sizing; redesign widget internals, wallpapers, onboarding, workout-cycle selection, gallery, personalized titles and internal-page styling. Reuse current shared components and profile persistence. Physical launch verification remains deferred; later Phase 2 builds follow the existing deployment workflow. Older QA findings remain recorded separately. Screenshots are review candidates, not approved baselines. The approved catalogue/reference gap (17 implemented IDs versus 19 designs) and real authentication/backend remain open.

**Updated:** 2026-11-13 18:42 UTC  
**Development branch:** `codex/default-theme-gate1`  
**Current app-source commit:** `7d968256207bdeadd637ed415036b200b81c009b`  
**Last fully green app-source baseline before the current fixes:** Actions #128, `a79ee507422e7f09d4ad56b9a5a157da17743f39`. Actions #183 is pending; do not treat the new source as verified yet.

## Verification state

- [Actions #173](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/43459404652) failed on the restored Sleep Delete visibility and heatmap exact-date UI assertions. The iPhone SE build and unit suite passed; the iPhone 16 result was incomplete when this run was superseded. iPhone 18 Pro app tests were skipped.
- [Actions #175](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/43463934555), source `912ddff34f94550499dfcd8f7222b070ce0713ab`: iPhone SE passed build and 64 unit tests (1 skipped, 0 failures), with 14/16 UI tests passing; iPhone 16 passed build and 64 unit tests (1 skipped, 0 failures), with 13/16 UI tests passing. Both devices passed category-history/check-in editing and Habits/Check-in widget taps. Remaining UI failures included restored Sleep reachability and heatmap date navigation; Food History also failed on iPhone 16. iPhone 18 Pro app tests were skipped.
- [Actions #177](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/43465365651) was canceled; it produced no app verification.
- [Actions #182](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/43475359926), source `0a753e6d27cab6ff77187e39d096e795152f23b2`: iPhone 16 build passed, 64 unit tests ran (1 skipped, 0 failures), and 16 UI tests ran with 3 failures (Sleep restore visibility, Food History route, heatmap 2026-11-01 selection). The iPhone SE job was canceled; iPhone 18 Pro ran only its availability check, not app tests.
- [Actions #183](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/43483155422) tests source `7d968256207bdeadd637ed415036b200b81c009b`; it is queued. This source targets the three still-failing UI paths without relaxing the acceptance assertions.

## Diagnosis and current fixes

- **Restored Sleep control:** Actions #182 found the restored record and its Delete button in the accessibility tree, but the row remained off-screen (not hittable). The issue is list visibility after the restored active list changes, not a missing Delete action or a test locator. The fix waits for the restored record to enter the active list, scrolls to that exact row and its Delete target, and makes the UI test wait for hittability.
- **Heatmap date:** Actions #182 tapped the button whose stable ID was `activity-day-2026-11-01`, while History displayed `2026-11-02`. The exact date requirement remains in the test. The fix stores each cell's date key and day label together, uses the key directly in the tap action, and reapplies an explicit History route date on appearance to avoid stale SwiftUI route state.
- **Food History:** iPhone 16 Actions #182 did not show the Food History destination after the tap. The fix replaces the ambiguous list link with a state-driven navigation destination, retaining the same screen and record editor.

## Coverage already exercised

- Sleep/Weight/Supplement category History navigation and editing, and Habits/Check-in widget region navigation passed on both iPhone SE and iPhone 16 in #175; these paths also passed on iPhone 16 in #182.
- Unit tests in #182 passed for sleep wake-date/naps/recovery, weight unit comparisons and recovery, supplement schedule/undo/expiry, Habits streak and neutral no-due handling, deleted-food chart aggregation, activity scoring, same-day records, and persistent restore/expiry behavior.
- The Progress UI test reached its chart metric selection and calendar month controls before failing only on the selected-day value. The #183 run must confirm the corrected route and all end-to-end screens.

## Screenshots and safety

Screenshots are simulator-generated review candidates, not approved baselines. Prior complete captures are available in [#175 iPhone SE artifact](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/43463934555/artifacts/14061556277) and [#175 iPhone 16 artifact](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/43463934555/artifacts/14060254423). #182 has a full iPhone 16 artifact at [artifact 14063903278](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/43475359926/artifacts/14063903278); its iPhone SE job was canceled and did not produce a full capture set. Await #183 for refreshed candidates.

Keep the four Home pages, exact 2-column × 4-row grid, widget dimensions, five-icon dock and all approved themes unchanged. HealthKit stays disabled. Tests use isolated synthetic data. No production settings were changed and nothing was merged to `main`.

# Archived prior milestone notes (historical; superseded by current status above)

**Development branch:** `codex/default-theme-gate1`  
**Current app-source commit:** `705aec30376cbc9285c7cc4d4e1955666fab0160`  
**Last fully green app-source baseline:** Actions #128, `a79ee507422e7f09d4ad56b9a5a157da17743f39` — [run #128](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/42767782249). Run #126 (`074ab167f4ea6826f6d9a7c5536257ea2c1bd395`) remains preserved as the prior accepted baseline; repository evidence shows #128 is the newer complete green run.

## Verification status

Run #131 tested source commit `aaf18f155b4b713eaa1cc6bb0cf6b93a9e25461e`. Build succeeded on iPhone SE (3rd generation) and iPhone 16, but the run failed on both: **54/55 unit tests and 11/14 UI tests passed per device**. The unit failure exposed a genuine legacy WeightLog decode issue (records without an `id`). UI failures involved Recently Deleted visibility, stale button-label assertions, a lazy same-day history row check, and a workout row that was off screen. The source and test corrections are committed after #131; they are not verified yet.

- [Run #131](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/42771133119) and its actual, unapproved simulator candidates: [iPhone SE artifact](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/42771133119/artifacts/13743096416) · [iPhone 16 artifact](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/42771133119/artifacts/13742394589). [iPhone 18 Pro artifact](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/42771133119/artifacts/13741268275) contains availability information only; app tests were skipped.
- Follow-up Actions #132–#149 were triggered by incremental commits. As of this report #132–#134 are running and #135–#145 are queued; none is evidence of a pass. [Actions list](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/workflows/daily-home-qa.yml?query=branch%3Acodex%2Fdefault-theme-gate1).

Run #128 passed iPhone SE and iPhone 16 builds, 50/50 unit tests and 13/13 UI tests on each. Its iPhone 18 Pro app tests were skipped. The SE and iPhone 16 screenshot artifacts are [here](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/42767782249).

## Food

Food date-picker day navigation, arrows/swipe and selected-date UI assertions passed on both available devices in #127. Food History editing/recovery, manual-entry flows and the unknown-barcode fallback were exercised in #126. Those successes do not establish live-provider use through the app.

Direct live probes outside Logbook returned real source data:
- Health Canada's legacy 2015 Canadian Nutrient File endpoint returned 5,690 foods; code 1704 (raw banana) returned 89 kcal, 1.09 g protein, 22.84 g carbohydrate and 0.33 g fat per 100 g.
- Open Food Facts product lookup for barcode `3017620422003` returned per-100-g nutrition. Its `/api/v2/search` endpoint returned HTTP 503 in the probe, while the legacy `/cgi/search.pl` route returned HTTP 200. The app uses explicit search submission, the legacy route and bounded retry/backoff; simulator provider tests use controlled responses, so real in-app parsing, response error behavior, offline cache and data integrity remain unverified.
- OFF requires an identifiable contact-bearing User-Agent and asks API users to declare usage. No product contact email is configured. OFF data is subject to ODbL attribution/share-alike conditions; release attribution and database obligations need review. No API key was required in the probe.
- The 2015 CNF is legacy. Review the [2026 CNF dataset](https://open.canada.ca/data/en/dataset/1b6139bd-ed7e-4043-bc28-ff00e10f3109) and Open Government Licence – Canada before changing source data. Consult [Health Canada's CNF information](https://www.canada.ca/en/health-canada/services/food-nutrition/healthy-eating/nutrient-data/canadian-nutrient-file-about-us.html), [OFF API docs](https://openfoodfacts.github.io/documentation/docs/Product-Opener/api/) and [OFF terms](https://world.openfoodfacts.org/terms-of-use).
- Physical barcode-camera permission and scan tests require an iPhone with camera access. They remain untested; this does not block other app work.

## Sleep, Weight, Supplements and Habits

The current source implements wake-date overnight sleep, separate naps, duration overrides, optional 1–5 quality, historical edits, daily weight with lb/kg conversion and previous-entry comparison, scheduled supplements, Taken/Undo, and eligibility-aware check-ins/streaks. Synthetic unit tests cover wake-date attribution, naps, expiration/recovery, weight conversion, supplement weekdays and no-due days. Run #131 did not pass overall. The latest source additionally adds custom legacy decoders for WeightLog, Supplement and SupplementDose; a legacy taken dose defaults to an explicitly recorded completion. Follow-up UI assertions now use stable identifiers and scroll to deleted rows.

The last green baseline #128 did not contain this feature implementation. Do not call these flows verified until a complete run for the current source passes.

## Progress & History

The current source adds a data-backed Default Progress Home chart with Weight / Strength / Sleep / Calories / Protein, exercise selection for weighted strength trends, numbered 30-day activity cells with day navigation, PRs This Month and a 30-day Nutrition Adherence ring. Full History now includes selectable exercise-specific strength and protein charts; calorie trend aggregation excludes deleted foods. Activity score uses an equal-weight presence signal for Training, Food, Sleep and Weight, plus Supplements as a fifth category only when one is scheduled that day. This is an implementation choice recorded for validation, not a separately approved visual design.

These new widgets, history aggregations and cross-feature day navigation have no passing simulator evidence yet. Remaining work includes regression tests for heatmap eligibility/score, complete category-specific History editing/recovery and confirmation that every derived trend refreshes after edit, delete, restore and expiry. Visual approval remains pending.

## Guardrails

Preserve the four Home pages, exact 2-column × 4-row widget geometry, five-icon dock and all existing themes. Do not expand themes or approve/replace screenshot baselines. HealthKit remains disabled. Continue using synthetic test data; do not modify production configuration or merge to `main`. iPhone 18 Pro app tests remain untested.
