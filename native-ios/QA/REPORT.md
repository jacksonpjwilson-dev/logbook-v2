# Logbook QA report — Daily Tracking & Progress

## Phase 2 — December 4 regression verification

[Actions #200](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/47155987729), source `988bd2a87ecfaea17542090b13f6912419a88661`, SE / iOS 26.5: focused units **77/0/1**, UI **8/6/0**; full UI **17/7/0** plus a unit-runner startup error (**78 units unexecuted** in that phase). Full summary **17/8/0** includes the harness failure. iPhone 16 cancelled before runner assignment; iPhone 18 Pro unavailable; each has **102 unexecuted cases**. Library capture stopped at **124/270**. Compiled follow-up fixes native search/dismissal, precise record reachability, date-label legibility, missing-target presentation and review-surface accessibility; all assertions and full suites remain. Complete units and UI now run separately to isolate the persistent combined-runner error. Final-source runtime verification is pending. Local XCTest remains unexecuted per user instruction. iPhone disconnected: Phase 2 **not installed**, launch unverified; last installed `3829e88`. See [the detailed record](PHASE_2_2026-11-28.md). Unrelated Xcode and old QA working copies remain preserved.

## December 5 verification checkpoint

[Actions #201](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/47479405901), source `ca21e8e1d32cb6ca60a8ffe710b085c31bc0e7ac`, iOS 26.5 (23F77): focused units 77/0/1 on iPhone 16 and SE; focused UI 3/5/0 on iPhone 16 and 2/6/0 on SE. Complete UI 17/8/0 on each. Separate complete-unit invocations hung before connection: 78 unit cases unexecuted per device, plus one harness error per invocation. iPhone 18 Pro unavailable: all 103 cases unexecuted. Local current runtime 0/0/0 per the user's CI instruction.

Source `ca21e8e` passed local app/test compilation, signed app/widget/Watch build and strict signature validation. Its deployment script found the physical iPhone disconnected; no Phase 2 installation or launch occurred. Follow-up fixes address observed accessibility labels, gesture conflicts, offscreen test interactions and query replacement; every original assertion remains. CI-only unit isolation and lossless evidence splitting will be verified in the next run. Detailed causes, counts and remaining capture gaps are recorded in `native-ios/QA/PHASE_2_2026-11-28.md`. The branch remains unmerged and unrelated Xcode/older QA copies remain excluded.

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
