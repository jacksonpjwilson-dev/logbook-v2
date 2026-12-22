# Workout interface, rest configuration and weight-unit audit

Status: IN PROGRESS; no new functional change implemented yet. Approved request: [December20 workout refinements](../../docs/WORKOUT_INTERFACE_REQUEST_2026-12-20.md). Preserve master spec §4–5, all stored kg values, session snapshots, timer recovery, Watch/Live Activities and HealthKit-off policy.

Preceding checkpoint5440bfb published, local targeted follow-ups passed, full CI pending. Installed d1a653f launch-verified;5440bfb deployment pending because phone unavailable. Keep unresolved SE CI Dune page-selection counterexample and331 missing licensed exercise demonstrations in their prior QA records.

Root audit: Settings/onboarding persist home.preferredWeightUnit. Body-weight screens convert lb; active training field is hardcoded kg and binds directly to weightKg. History editors, volume summaries, previous performance, PR and some strength graphs likewise hardcode kg. Thus this is both a displayed-unit and input-interpretation gap, not a label-only correction. Canonical storage and calculation fields explicitly use kg; do not rewrite old records or infer intended historical units. Existing historical-set editor will be the safe manual correction path. Import conversion, preference persistence and supported Watch payload must be audited separately.

Implementation scope: centralized exact conversion at display/input boundaries; compact collapsed rows/name+set badge; adaptive accessible Sets/Reps/Rest controls and validated minute/second/preset/default rests; standalone themed Start/Resume; bottom secondary management; preserve anatomy and all edit/reorder/replace/remove/superset flows. Retain canonical calculations and immutable completed snapshots.

Verification pending: synthetic100lb≈45.359237kg storage/display/relaunch/switch tests, history/PR/volume/suggestion correctness, import boundaries, per-exercise rest and recovery, before/after actual Glacier/light/dark screenshots and control contrast. No user production data in tests. Physical overinstallation/15s launch after working build, or report pending if inaccessible. Separate development checkpoint; do not merge.
