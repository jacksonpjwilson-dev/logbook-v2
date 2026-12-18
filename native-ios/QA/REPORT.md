## December 18 — theme materials restored; device verification blocked

Source **`90796a45e22bb111974af39d382bee81e7283189`**, tree `0e94849d18a9137137047968f3a0919158c27397`, published on the unmerged development branch. The user's latest appearance request supersedes the stronger category-background treatment: all app/native widget surfaces and primary typography now remain theme-owned; semantic colours are accents only. Central theme chroma adapts restrained versus colourful themes, separates slate analytics from champagne achievements, and preserves green completion. Daily Check-In colours each metric's icon separately. Empty rings hide the coloured zero-length stroke, tracks are neutral, native macro bars have distinct colours. Calendar retains dates, blue workout cells and all interactions, removing only the four icons' boxes/outlines/fills.

Signed iPhone **build-for-testing passed** and generic iOS Simulator **build-for-testing passed** with Xcode 27.2, including app/widget/Watch targets. No Simulator was booted/stopped/erased. Physical selection was **142 units + 7 UI = 149**, but **zero tests started**: Xcode waited for the locked iPhone. After a bounded wait only the affected waiting xcodebuild was interrupted; no completed results were discarded. **0 passed / 0 failed / 0 skipped; 149 blocked/unexecuted**. The expanded UI test covers four pages in all 17 existing themes; those new captures remain unexecuted. No visual acceptance is claimed.

Permanent deployment script stopped safely before building/installing because the paired phone's wireless link was unavailable. **This appearance update is NOT installed; deployment and launch verification remain pending** until the phone is connected and unlocked. Last normal installed source remains `d17b02a`, PID 69244 survived 15 seconds. Existing app/data and unrelated QA/Xcode changes remain intact. [Full CI #240](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/50354573240) and [Daily Journal #11](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/50354573247) are pending. Expected complete discovery: **142 unit + 51 UI = 193**. Preserve prior outstanding all-theme/manual integration gaps.

The previous `d17b02a` focused CI #10 SE / iOS 26.5 completed successfully: units **139/0/2**, targeted UI **14/0/1**. Its iPhone 16 peer was cancelled; the workflow is marked failure and does not establish both-device verification. Prior full #239 remains pending. Logs and build/test/deploy receipts are private in `artifacts/section-colours/` and `/private/tmp/widget-refinement-*`. Next: inspect exact-source CI and finish visual/device checks when available; then the queued Dashboard Polish package proceeds as a separate checkpoint, preserving this partial-verification boundary.

## December 18 — stronger section colours and Home swipe optimization installed

Published/deployed source **`d17b02ac3552cdac0bf9e4324b02d7a3e4b8b0a0`**, branch `codex/default-theme-gate1`, unmerged. Stronger theme-aware green Food, blue Training, purple Sleep, gold Progress and complementary section surfaces preserve existing geometry and data. Bounded thread-safe caches reuse immutable palettes, contrast results and protected surfaces; Home prewarms the active theme. Weekly Summary caches derived records and refreshes on food/sleep/weight/completed-session changes, local-day changes and significant time changes. Unrelated Progress widgets no longer enumerate exercise choices on appearance.

Exact-source physical tests on **iPhone 16 Plus / iOS 27.2.1 (24B156)**, Xcode 27.2: **units 140 passed / 0 failed / 1 skipped; targeted UI 3 passed / 0 failed / 0 skipped**. Includes all-theme numerical contrast, empty summary/History routing, twelve native swipes (two forward/back cycles), and four-page captures in Default, Gold and Midnight Glass. Total **143/0/1**, 144 executed. Swipe navigation stability is verified; frame-rate improvement and user's visual acceptance are not proven by XCTest. Full final-source UI remains unexecuted locally.

Permanent script built/signed app, widget and Watch targets and installed over the existing identity using actual **localNetwork Wi-Fi**. Normal PID **69244** survived **15 seconds**. Source proof matches **132 application/resource + 24 test inputs**, zero mismatches except the approved signing-copy App Group substitution. User data and unrelated QA/Xcode changes are preserved; HealthKit remains off.

Exact-source [full CI #239](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/50340424797) and [Daily Journal #10](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/50340424849) are pending, not passed. Expected discovery **141 unit + 51 UI = 192**. Prior all-theme page-readiness and manual widget/Watch/audio gaps remain open. See [focused QA report](STRONG_TINTS_AND_SWIPES_2026-12-18.md). Physical work is finished; queued CI can run with the Mac closed after this QA checkpoint is published. Next milestone: inspect final CI artifacts, resolve observed regressions, and obtain visual/perceptual approval.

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

[Daily Journal #2](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/49812819869) and [full #231](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/49812819827) are queued/pending, not passed. Prior #229 full UI passed 42/0/1 on iPhone 16 and SE; each unit suite 124/2/1 exposed simulator-specific audio-option/protection checks, now corrected without changing app behavior or physical assertions. Initial new workflow found no requested devices before XCTest; exact ephemeral-runner preparation is fixed. See [Phase 5 QA](PHASE_5_2026-12-16.md). Next: complete exact-source iOS tests, inspect before/after captures, repair observed navigation gaps, then install/launch once the phone is available. This phase remains partially verified and unmerged. Preserve unrelated QA/Xcode copies; HealthKit disabled, auth backend deferred.

## December 14 — Phase 4 checkpoint; four separate Lock Screen widgets

Application source `47605d1036169faef97b0ec92ff3794dff7940bb` adds Sleep, Weight, Supplements and Next Workout — Small, retaining combined Daily Check-In. Larger calendar symbol boxes/no legend, heatmap retirement and ambient silent launch are implemented. Final signed device and generic Simulator test builds passed; host tests **6 passed / 0 failed / 0 skipped**. Final physical tests are **blocked/unexecuted**, because the paired iPhone is unavailable. [CI #229](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/49451007632) is pending, not passed.

Previous source `37f71d3` is installed over Wi-Fi and launch-verified for 15 seconds; **the latest four-widget update is not yet installed**. The deployment script stopped safely on unavailable device. See [complete Phase 4 evidence](PHASE_4_2026-12-14.md) for per-candidate counts, prior failures/corrections, screenshots, actual audio observation and remaining manual checks. Next: reconnect/unlock, targeted four-widget UI/full units, install/launch, and finish independent CI. Preserve older QA/Xcode working copies; branch remains unmerged. Internal-page redesign and auth backend remain deferred; HealthKit disabled.

## December 14 — usability and food update installed

Source **`4e65faa0e2e5015bb3d9fde7b9a3ef39aeb77520`**: complete physical units **117 passed / 0 failed / 1 skipped**, seven targeted physical UI **7/0/0**, combined **124/0/1** on iPhone 16 Plus / iOS 27.2.1 (24B156). Host usability **10/0/0** and importer **13/0/0** overlap iOS units. Xcode 27.2 generic Simulator and signed-device builds passed. Installed via `ci/deploy-iphone.py` over actual **localNetwork Wi-Fi**; normal PID 41967 survived **15 seconds**. 120 app/resource +17 test inputs match source. No data reset/uninstall; unrelated working copies preserved.

Full exact-source [CI #225](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/49388576273) is pending, not passed. Local Simulator runtime and 31 other full UI cases remain unexecuted. Actual SpringBoard water-button invocation, Watch/rest and broader visual acceptance remain gaps. [Full device/source/test/screenshot and prior-failure record](USABILITY_REPAIRS_2026-12-14.md). A subsequent QA-only `[skip ci]` checkpoint changes no app inputs.


## December 12 — Settings Nutrition Targets and supplement repairs

Application `9b67268e2e50b9591cb107af79e99ba2275743a2` installed over actual wireless, normal launch survived 15 seconds. Physical iPhone 16 Plus / iOS 27.2.1: **19 passed, 0 failed, 0 skipped** (17 units + 2 UI); overlapping macOS host cases **12/0/0**. [Complete scope, source/OS, screenshots and limits](IMPORT_REPAIRS_2026-12-12.md). CI #223 queued; full suites on this source remain unexecuted locally. The newly reported History Training navigation crash and the user's expanded statistics/widget/calendar/weight-chart changes are a new IN PROGRESS scope, not covered by this checkpoint.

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

# Logbook QA report

## Phase 3 — installed and independently tested

Verified source **`30b00ecabdc409bc877ea0e94c9848b862d49e70`**, tree `50e173bd36f0ae3721dc9ab802983deae9ac5d7a`, on `codex/default-theme-gate1`. [Actions #217](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/49027458342) completed successfully. Scope, source-specific failures/corrections, licensing and screenshot evidence: [Phase 3 QA record](PHASE_3_2026-12-11.md). The branch remains unmerged.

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

Separate checkpoint `bc30d50ffed9c3edfb057bdd0c8a5dabda65df9b`; exact #211 tested source `36436e24192535c518ead77d32c05c9a9fa5bc0e`. Complete units on each available device **77/0/1**; complete UI SE **27/0/0**, iPhone 16 **25/2/0**; focused UI **3/0/0** each. Both suites completed naturally. Two capture-readiness failures remain recorded with their source-specific follow-up evidence; do not infer a green full visual matrix. Detailed history: [Phase 2 QA record](PHASE_2_2026-11-28.md).

## November 28 UI refinements — current scope

App source: `3829e887ab97c8433bf0f96cbdfc8d7cd3a8283e` on `codex/default-theme-gate1`. The branch is unmerged. The compact 14-point-inset Home uses the user's approved rectangular 2×4 grid, with four pages and the fixed dock. Functional widgets are shared across all 17 existing themes; preview selection/hit regions and persistent selection are corrected. The supplied MP4 fills safe areas with bounded playback. Nine-stage local setup supports manual goals, draft resumption and Settings revisit; field edits save synchronously, and current-step validation permits returning to invalid later input while full completion remains validated. Accounts/provider choice are explicitly deferred; HealthKit stays disabled.

[Actions #193](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/46143514699) ran the full available suites on the final app source, using the iOS 18.5 simulator runtime. P/F/S = passed / failed / skipped.

| Device | Units P/F/S | UI P/F/S |
|---|---:|---:|
| iPhone 16 | 67/0/1 | 18/1/0 |
| iPhone SE (3rd generation) | 67/0/1 | 17/2/0 |

The iPhone 18 Pro app-test step was skipped because the runner lacks that simulator: 68 unit and 19 UI tests were unexecuted, not passed. Local Xcode 27.2 / iPhone 18 Pro / iOS 27.2 passed 67 unit tests (0 failed, 1 skipped) and the focused setup UI test (1/0/0) on the matching final source tree. Earlier final-source-equivalent visual code passed both CI theme matrices; the local matrix attempt at `92c17aa` failed before the gallery after Head Quarter interrupted the Settings tap. The overnight local full attempt at `543cb66` retained 11 UI passes, 4 failures, 1 interrupted test and 3 unstarted refinement tests; its result bundle was unreadable after cancellation. These attempts are not a green full local run.

Full results, failures, root causes and screenshot limits: [UI refinements QA report](UI_REFINEMENTS_2026-11-26.md). The live-provider unit skip remains a skip. Remaining old QA failures stay open; remediation is still suspended. Existing Xcode and unrelated QA working copies remain excluded from task commits.

Final source passed simulator compilation, signed iOS build including widget and Watch companion, and strict signature validation. The installed source is `3829e887ab97c8433bf0f96cbdfc8d7cd3a8283e` on iPhone 16 Plus / iOS 27.2.1 (24B156), installed over the existing app via the connected local-network transport on November 28. Launch verification was explicitly deferred by the user and was not attempted. Data and installed identities were preserved.

Next milestone: automatically proceed with the November 28 Phase 2 package after publishing this separate checkpoint. Preserve the approved container sizing; redesign widget internals, wallpapers, onboarding, workout-cycle selection, gallery, personalized titles and internal-page styling. Reuse current shared components and profile persistence. Physical launch verification remains deferred; later Phase 2 builds follow the existing deployment workflow. Older QA findings remain recorded separately. Screenshots are review candidates, not approved baselines. The approved catalogue/reference gap (17 implemented IDs versus 19 designs) and real authentication/backend remain open.

**Branch:** `codex/default-theme-gate1`  
**Current source commit:** `705aec30376cbc9285c7cc4d4e1955666fab0160`  
**Last fully green app-source baseline:** Actions #128, `a79ee507422e7f09d4ad56b9a5a157da17743f39` ([run](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/42767782249)). Run #126 remains preserved as a historical baseline. Run #131 is a failed verification of earlier check-in source; later fixes have not completed a run.

## Runs

| Run | Commit | iPhone SE (3rd gen) | iPhone 16 | iPhone 18 Pro |
|---|---|---|---|---|
| [#126](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/42496892834) | `074ab167f4ea6826f6d9a7c5536257ea2c1bd395` | Passed build, 50/50 unit, 13/13 UI | Passed build, 50/50 unit, 13/13 UI | App tests skipped |
| [#127](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/42767506189) | `a56a882c30bbf9fb684244349a5b1daf71533905` | Passed build, 50/50 unit, 13/13 UI | Passed build, 50/50 unit, 13/13 UI | App tests skipped |
| [#128](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/42767782249) | `a79ee507422e7f09d4ad56b9a5a157da17743f39` | Passed build, 50/50 unit, 13/13 UI | Passed build, 50/50 unit, 13/13 UI | App tests skipped |
| [#129](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/42769523988) | `0acf4353f6f39b6f6597669cb34cbcc56a020c7a` | Build failed; no tests | Build failed; no tests | App tests skipped |
| [#131](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/42771133119) | `aaf18f155b4b713eaa1cc6bb0cf6b93a9e25461e` | Build passed; 54/55 unit, 11/14 UI | Build passed; 54/55 unit, 11/14 UI | App tests skipped |
| #132–#149 | Intermediate check-in, chart and test-fix commits through current source | Running/queued; no final pass yet | Running/queued; no final pass yet | App tests skipped by availability rule |

Run #131 failures:
- Both devices: `testLegacySleepAndWeightRecordsDecodeWithNewOptionalFields` failed because old weight JSON without an ID could not decode.
- Both devices: `testCheckInSleepNapWeightAndSupplementWorkflow` could not find the Recently Deleted sleep restore action while its row was below the visible list.
- iPhone 16: `testDailySmallWidgetRegionsOpenTheirMatchingCheckInSections` used obsolete visible labels instead of current stable accessibility identifiers; `testWorkoutSplitEditorSupportsReorderingExerciseSearchAndCustomExercises` checked an off-screen lazy workout row.
- iPhone SE: `testDailySmallWidgetRegionsOpenTheirMatchingCheckInSections` used the same obsolete labels; `testWorkoutCompletionHistoryEditingAndRecentlyDeletedRecovery` re-counted a lazy same-day label instead of verifying the retained session by ID.

Source and UI-test corrections, legacy supplement decoding, Default Progress widgets, strength/protein history series, selected heatmap-day navigation and a deleted-food trend regression test are committed through `705aec30376cbc9285c7cc4d4e1955666fab0160`. These corrections are pending Actions #132–#149; do not describe them as passing until an exact current-source run finishes green.

## Food evidence

- #127 verified Food date arrows/swipe, selected date and direct date-picker navigation on both available simulators.
- #126 verified Food History edit/recovery, manual entry and unknown-barcode fallback.
- Direct live endpoint probes outside Logbook returned CNF and OFF data. CNF code 1704 (raw banana) returned per-100-g values: 89 kcal, 1.09 g protein, 22.84 g carbohydrate and 0.33 g fat. OFF barcode `3017620422003` returned per-100-g data but no verified gram serving, so no serving conversion was inferred. OFF `/api/v2/search` returned HTTP 503; `/cgi/search.pl` returned HTTP 200.
- The app's network/parser/cache path has not been tested against those live responses; current simulator provider tests use controlled responses. OFF needs a configured contact-bearing User-Agent and usage declaration, with ODbL attribution/share-alike release review. The legacy CNF endpoint/source should be reviewed against the 2026 dataset and Open Government Licence – Canada. No API key was needed for direct probes.
- Physical camera permission and barcode scanning remain unverified without an actual iPhone.

## Current implementation and remaining work

Sleep/Weight/Supplement check-ins now have wake-date overnight sleep, naps, duration override, quality, one weight/day with conversions/comparison, configurable daily/weekday supplement schedules, Taken/Undo and 30-day soft-deletion recovery. Habits use overnight sleep, weight and due supplements with no-due days neutral. These are implemented but not simulator-verified at the current source SHA.

Default Progress Home now has data-derived Weight, Strength, Sleep, Calories and Protein 30-day metrics, strength exercise selection, numbered daily heatmap navigation, PRs This Month and Nutrition Adherence. History includes strength and protein charts; the calorie series excludes soft-deleted foods. The new screens have no current passing simulator capture yet. Remaining open: heatmap scoring regression coverage, complete category-specific History navigation/edit/recovery, and recalculation checks across edit/delete/restore/expiry for every trend.

## Screenshots and safety

Run #131 generated real Simulator candidates even though the run failed: [iPhone SE artifact](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/42771133119/artifacts/13743096416) · [iPhone 16 artifact](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/42771133119/artifacts/13742394589). They show earlier source and are not approved. Run #128 artifacts remain available: [SE](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/42767782249/artifacts/13741520414) · [iPhone 16](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/42767782249/artifacts/13741154325). iPhone 18 Pro has availability information only.

Keep the four Home pages, exact 2×2 × 4 widget geometry, five-icon dock and all existing theme designs. No visual baseline is approved by passing automation. HealthKit remains disabled. Tests use isolated synthetic data. No production configuration or `main` branch was changed.
