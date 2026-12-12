# Current Logbook milestone — Daily Tracking & Progress


## Phase 3 refinement candidate

Anatomy, Home clearance, themed Food/Sleep/Workout/History cards, semantic contrast and the shared Settings gallery are implemented as a runtime-unverified candidate. Preserve the separate Phase 2 checkpoint `bc30d50` and its two iPhone 16 capture failures. Current inventory: 85 unit / 31 UI cases; focused then complete independent CI checks are next. Physical deployment is pending; the installed phone still has Phase 2 app inputs. Detailed scope, license and verification boundaries: [Phase 3 QA record](../native-ios/QA/PHASE_3_2026-12-11.md). HealthKit remains disabled and backend deferred.


## Phase 3 implementation — in progress after checkpoint

Phase 2 partial-verification checkpoint published as `bc30d50ffed9c3edfb057bdd0c8a5dabda65df9b` (documentation only; exact tested source `36436e2`). #211 completed naturally, no restart/cancellation: SE UI 27/0/0; iPhone 16 UI 25/2/0; both units 77/0/1 and focused UI 3/0/0. Two iPhone 16 capture-readiness assertions remain open. No stalled CI process remains.

Phase 3 working changes now include reserved Home indicator clearance, larger page-selector hit areas, Settings routing to the shared modern gallery (page management retained), bundled MIT-licensed realistic front/rear anatomical bases and sixteen independent native masks, exact six-split target mapping, neutral unknown workouts and optional backward-compatible manual target configuration. Four meaningful unit regression cases cover mapping, legacy decode/round-trip, all fourteen mask regions/anterior-posterior correctness and native path parsing. App/test compilation passed Xcode 27.2 before the final defensive mask-filter change; runtime and visual validation are pending. These are implementation candidates, not approved or fully verified changes. No Phase 3 installation or push yet.

Continue the full Phase 3 package: internal Food/Training/Sleep/History layouts, semantic/composited contrast, modern page management, accessibility fit, exact failure attachments, targeted tests then complete verification and deployment. Preserve pre-existing Watch scheme/xcuserdata and older QA working copies. The last installed source remains equivalent to `590e25f`, wireless launch-survival verified, not the current Phase 3 working tree. Anatomy source/license are in `native-ios/Resources/ThirdParty`; bundled license retained. Local temporary directories were externally cleaned during this session; keep new diagnostics under ignored `native-ios/QA/artifacts/phase3-work/`.


### December 11 — final #211 suites completed; partial verification checkpoint

Verified source `36436e24192535c518ead77d32c05c9a9fa5bc0e`, Xcode 26.6 / iOS 26.5 (23F77). Both GitHub-hosted suites completed naturally; no cancellation, simulator reset or suite restart was performed. UI steps elapsed 64m20s on SE and 62m39s on iPhone 16. Earlier returned logs were stale; completion proves neither suite remained stalled. Runner process-level live access was unavailable through the connector. Local read-only process inspection found no xcodebuild/XCTest/Logbook process and no booted simulator; CoreSimulator services were idle. Local state is distinct from the hosted runners.

| Device | Targeted UI P/F/S | Complete units P/F/S | Complete UI P/F/S |
|---|---:|---:|---:|
| iPhone SE (3rd generation) | 3/0/0 | 77/0/1 | 27/0/0 |
| iPhone 16 | 3/0/0 | 77/0/1 | 25/2/0 |

The iPhone 16 failures are `testEveryThemeKeepsSharedDailyWidgetsAndSelectionPersists` (Progress & History capture readiness) and `testHomePageCapturesShowMatchingContent` (Daily capture readiness), both at RefinementUITests.swift:114. They are assertion failures, not infrastructure timeouts; app-versus-test cause remains unresolved pending attachment review. All 16 Daily Home functional cases and all six Phase Two cases passed on both devices. Do not claim a complete green visual matrix. SE's complete matrix passed. Both targeted restoration/navigation regressions passed on both devices. The unavailable iPhone 18 Pro has 105 unique cases unexecuted; local runtime remains unexecuted by the user's CI preference. Previously successful results are retained, not rerun unnecessarily.

Application inputs remain identical to installed `590e25f`: iPhone 16 Plus / iOS 27.2.1, wireless localNetwork, launch survival 15 seconds passed. This checkpoint is PARTIALLY VERIFIED. Preserve the two capture-readiness findings for Phase 3 geometry/capture investigation and proceed with the queued package rather than repeat the complete matrix. HealthKit remains disabled and backend choice deferred. Evidence: Actions #211 summaries and ignored `artifacts/phase2-20261130/ci211-final/`.

## Phase 2 checkpoint verification — December 11

Published candidate **`36436e24192535c518ead77d32c05c9a9fa5bc0e`**, tree `9145661ccca37b71d7c914a2d777e6337894c0e5`, is running [Actions #211](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/48918722788). Local Xcode 27.2 (27B52) passed simulator compilation of the application and **78 unit / 27 UI targets**, the signed physical-device build including widget and Watch, and strict signature validation. Local runtime is **0 passed / 0 failed / 0 skipped, unexecuted**, respecting the user's instruction to keep other Simulator sessions running and use CI.

Latest completed [Actions #207](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/48723913140), at `d47bbc0307cffe800921df146f8856a7571f78e4`, Xcode 26.6 / iOS 26.5 (23F77), P/F/S:

| Device | Focused units | Focused UI | Complete units | Complete UI |
|---|---:|---:|---:|---:|
| iPhone 16 | 77/0/1 | 10/1/0 | 77/0/1 | 25/1/0 |
| iPhone SE (3rd generation) | 77/0/1 | 10/1/0 | 77/0/1 | 25/1/0 |

The only failing UI case was Category History after restoring a supplement dose. Recording review confirmed an **application bug**, correcting the earlier navigation-only diagnosis: tapping Restore also opened Permanent Delete because the two buttons shared automatic List row handling. The current patch makes both actions independent in the remaining Weight/Supplement/Dose recovery rows and asserts restoration cannot expose the destructive confirmation. Native Back readiness/departure checks remain strict. No scenario or failed assertion is retried. #211 passed all three targeted UI cases on both available devices and runs all complete suites, then all 78 unit and 27 UI cases; it removes duplicate broad focused execution without removing complete-suite coverage. The unavailable iPhone 18 Pro had 104 unique cases unexecuted in #207; the current suite has 105 unique cases.

**Current application inputs are installed and launch-verified on the iPhone.** On December 11, `ci/deploy-iphone.py` built, signed and installed the restoration patch over the existing app on **iPhone 16 Plus / iOS 27.2.1 (24B156)** via **localNetwork wireless**. The latest PID **23337** survived the 15-second check. The latest script built `9fe9466` plus the nonvisual page-header identifier; installed Sources and Resources were subsequently verified byte-for-byte against published **`590e25f`**. Original deployment metadata and source-hash mapping remain in ignored QA artifacts. Identities and user data were preserved. Launch survival is distinct from functional testing and visual approval.

All 272 #206 normal-state theme/page frames (136 per device) were inspected as contact-sheet geometry candidates. Some headers/content were captured before page transitions settled; capture success is not a complete correct visual matrix. The current helper explicitly verifies the selected header and page-specific widget bounds before capture. No new container/dock overlap was observed in the reviewed frames; contrast compliance and visual approval remain unverified.

Targeted #208 results: iPhone 16 **2/1/0**, with the restored-dose independence and small-widget workflows passing; SE **1/2/0**, with Category History blocked before its workflow by a native activation-point query and screenshot readiness failing. The correct Training screen was visible; the screenshot query matched dock text rather than the header. Current verification uses a unique page-header identifier and retains valid geometry, exact page-content and setup-absence assertions. Full #208 phases are superseded; no unavailable result is counted as a pass.

Current #211 targeted UI is **3/0/0 on each device**, including correct four-page captures in populated/empty states. Complete units/UI remain pending. Published application inputs match installed `590e25f` exactly; subsequent commits only change tests and QA records.

Next: finish #211 and publish the completed separate Phase 2 checkpoint, then implement Phase 3. The complete Phase 3 prompt and all seven images have been inspected as preparation; no Phase 3 source changes have begun. Its latest professional visual direction controls that scope. Real accounts/backend remain deferred; HealthKit stays disabled. Preserve the branch unmerged and unrelated Watch scheme, xcuserdata, older QA paragraphs and H01/P02/P03 tracker working copies. Detailed evidence: [Phase 2 QA record](../native-ios/QA/PHASE_2_2026-11-28.md).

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
