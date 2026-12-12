# Logbook QA report


## Phase 3 refinement candidate

Anatomy, Home clearance, themed Food/Sleep/Workout/History cards, semantic contrast and the shared Settings gallery are implemented as a runtime-unverified candidate. Preserve the separate Phase 2 checkpoint `bc30d50` and its two iPhone 16 capture failures. Current inventory: 85 unit / 31 UI cases; focused then complete independent CI checks are next. Physical deployment is pending; the installed phone still has Phase 2 app inputs. Detailed scope, license and verification boundaries: [Phase 3 QA record](PHASE_3_2026-12-11.md). HealthKit remains disabled and backend deferred.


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

Next: finish #211 and publish the completed separate Phase 2 checkpoint, then implement Phase 3. The complete Phase 3 prompt and all seven images have been inspected as preparation; no Phase 3 source changes have begun. Its latest professional visual direction controls that scope. Real accounts/backend remain deferred; HealthKit stays disabled. Preserve the branch unmerged and unrelated Watch scheme, xcuserdata, older QA paragraphs and H01/P02/P03 tracker working copies. Detailed evidence: [Phase 2 QA record](PHASE_2_2026-11-28.md).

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
