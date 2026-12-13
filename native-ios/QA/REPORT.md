## December 12 — Legacy JSON importer checkpoint

The user's original web-app JSON format now has an explicit Files-picker import, required unit/basis choices, preview counts and conflicting values, merge with tombstone protection, a verified pre-import safety backup and atomic application. All non-cloud original sections remain in a portable archive; unsupported schedules, incomplete rows and missing food references are retained rather than fabricated. Inactive Firebase configuration is secured in the device-only Keychain; the untouched original remains necessary for portability. See `native-ios/MIGRATION.md` for exact mapping and limits. No real records were imported during development.

Validation: local Xcode 27.2 build-for-testing succeeded for app/widget/Watch and test targets; five pure conversion XCTest cases ran on macOS, **5 passed / 0 failed / 0 skipped**. Eight iOS importer unit tests (including three persistence cases) and one import UI test are added to the focused CI gate. Simulator execution remains delegated to CI by user instruction; other projects' simulators were preserved. New CI results are pending and must not inherit Phase 3 results.

The paired iPhone 16 Plus / iOS 27.2.1 is currently unavailable (`tunnelState: unavailable`, DDI services unavailable). Importer installation and launch verification are **PENDING**; the previously installed app and data remain untouched. The authorized deployment script was executed and exited before building/installing because no selected phone was connected; evidence is in ignored `native-ios/QA/artifacts/json-import-build/deployment.log`. No transport is claimed for a deployment that did not occur.

D03/D04 remain **IN PROGRESS**: this is a legacy merge importer, not completion of general native restore/Replace/CSV requirements. Functional import limitations are explicit in the preview and migration guide. Existing QA findings, authentication deferral, disabled Health access and visual approval gates remain unchanged. Unrelated older QA edits and the Watch scheme/user workspace are excluded from the checkpoint.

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
