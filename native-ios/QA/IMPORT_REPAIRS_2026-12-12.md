# Nutrition Targets and imported supplement repairs — December 12, 2026

Application source: `9b67268e2e50b9591cb107af79e99ba2275743a2` (tree `2213205e15c133356211695ce218e9eea47ebaf9`), `codex/default-theme-gate1`, unmerged. Later QA-only checkpoints do not change application inputs.

## Findings and corrections

- The user's iPhone crash report records EXC_BREAKPOINT/SIGTRAP in `NavigationColumnState.boundPathChange(to:environment:)` through `swift_unexpectedError`. Settings pushed an editor owning another NavigationStack inside the typed root stack. Settings now presents the existing Nutrition Targets editor as a sheet. The same form/dated persistence remains in use. This is a verified fix for that route, not proof that every other nested navigation route is safe: the user subsequently reported History → Training, now queued for a full navigation audit.
- The first importer created supplements with `schedule=weekdays` and an empty day list. Those records were never due, Taken controls were disabled, and widgets correctly excluded them. Archive-proven active imported IDs with that exact invalid schedule are repaired to Daily. Valid schedules, names, IDs, dose descriptions, dose history and deleted originals are preserved. A byte-verified copy of the original persisted file precedes the atomic repair; the latest backup remains available after reopening. Failure preserves original state and disables edits with an error.
- Future imports reuse a unique active normalized-name match (Vitamin D/vitd and Omega/Omega 3 included), retaining native schedules/doses and matching dated dose IDs. Multiple matches remain archive-only; tombstones are never implicitly restored. New imported definitions default to Daily, editable in Check-in. Prior ignored Taken taps are not fabricated as recorded doses; the user may need to mark those supplements again.
- Synthetic repositories do not publish device notifications, widget timelines or Watch state. UI test launches do not activate/publish Watch connectivity. Test assertions never use production records.

## Verification

| Environment / scope | Passed | Failed | Skipped |
|---|---:|---:|---:|
| macOS: pure conversion/reconciliation XCTest | 12 | 0 | 0 |
| iPhone 16 Plus, iOS 27.2.1 (24B156): importer/repair unit class | 17 | 0 | 0 |
| Same iPhone: Settings target save/reopen + supplement widget UI | 2 | 0 | 0 |
| **Unique targeted on-device total** | **19** | **0** | **0** |

The 12 host cases overlap the 17 iPhone unit cases: do not report 31 unique passes. An earlier 19/0/0 device result is preserved in `Targeted.xcresult`; the final `RecoveryRetest.xcresult` also passed 19/0/0 after adding backup rediscovery/reopen assertions. Only the affected targeted group was repeated; no full suite or other simulator was restarted.

Xcode 27.2 (27B52): signed physical build-for-testing and normal app/widget/Watch builds passed; final simulator-target compilation passed without starting a simulator. XCTest verified alias/dose deduplication, ambiguous matches, tombstones, archive-only preservation, per-gram and whole-item scaling, invalid input, safety/save failures, idempotent schedule repair, raw backup equality and backup access after relaunch. UI saved 2200 to a synthetic target, reopened twice, and verified a synthetic three-imported-plus-Vitamin-C case changed from 0/4 to 4/4 and persisted after relaunch. Screenshots were exported and inspected; this is narrow functional evidence, not all-theme visual approval.

Normal deployment: `ci/deploy-iphone.py` installed the final source over the existing app using team `7HL7Y5SP24`, bundle `com.logbook.7hl7y5sp24` and existing App Group/companions. Actual transport: **localNetwork wireless**. Signature validation passed. Normal PID 30819 survived the script's **15-second** check. Test and deployed copies match 114 application/resource inputs and 15 test files, with only the approved signing-copy App Group substitution. No uninstall, reset, certificate revocation or reimport occurred. The production schedule repair is the intended application migration; tests use separate synthetic repositories. An optional direct CoreDevice app-group backup-directory listing failed with a StreamingAction error; it was not used as evidence of application failure or as a test result.

Local evidence (ignored, not published): `native-ios/QA/artifacts/import-repairs/`, `import-repairs-device-tests/RecoveryRetest.xcresult`, `import-repairs-device-tests/final-summary.json`, `import-repairs-device-tests/final-screenshots/manifest.json`, and `import-repairs-final-iphone/verification.json`. The private crash diagnostic stays outside Git; screenshots contain synthetic fixtures, not user records.

## CI and remaining scope

[CI #223](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/49065803682) is queued for this exact source, behind preserved [#220](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/49057403405) at prior source `07bfbd6`. Pending #221/#222 were superseded; no executed results from them are counted. Current expected full discovery: 102 unit + 34 UI cases (136); only 19 were executed locally, leaving 117 unexecuted locally. None are counted as skipped or passed. The live-provider gate is an intentional skip only when actually reported by a full run. Current-source CI/device-matrix results remain pending. Older #220 focused 27/0/0 and complete-unit 93/0/1 on each iPhone 16/SE are retained as prior-source evidence, not current-source passes. iPhone 18 Pro was unavailable there.

The iPhone workout Live Activity currently contains elapsed workout time, pause state and set counts; rest countdown fields are absent. The Watch companion is basic and does not yet implement the full set/rest workflow. Compatible iPhone Live Activities may appear in Watch Smart Stack ([Apple Developer](https://developer.apple.com/videos/play/wwdc2024/10068/)); presentation is controlled under Watch Settings → Smart Stack → Live Activities ([Apple Support](https://support.apple.com/guide/watch/view-live-activities-bz1vx4mwqbw9/27/watchos/27)). Mirroring and timed-rest behavior were not physically verified. N02/N03 remain IN PROGRESS; Health access stays disabled.

The user's next scope is recorded in CURRENT_MILESTONE: audit all navigation routes including History → Training, exclude absent food days from statistics, improve iPhone Home Screen nutrition/water and next-workout widgets in supported sizes, replace in-app calendar initials with tracked-category symbols, and give the 30-day weight chart an informative data-driven scale. These are not claimed fixed by this checkpoint. Older unrelated QA notes/rows and the Watch scheme/workspace remain uncommitted and unmodified.
