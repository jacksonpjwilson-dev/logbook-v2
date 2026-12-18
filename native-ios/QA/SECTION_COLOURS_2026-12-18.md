# Section colours, Weekly Summary and resumed Phase 5 — December 18, 2026

**Installed and launch-verified; full independent verification remains pending.**

## Exact source and deployment

Published/deployed source **`1ffc9d9f6e836e92abec62c3990a105179accbc1`**, tree `c07f82800db18e29ba52b83dd06da4b67c825ac1`, branch `codex/default-theme-gate1`, unmerged. `ci/deploy-iphone.py` completed the signed app/widget/Watch build, strict/deep signing validation, over-installation and normal launch on iPhone 16 Plus / iOS 27.2.1 (24B156). Actual transport **localNetwork Wi-Fi**; USB was not used. Normal PID **69170** remained alive at **15 seconds**. Team `7HL7Y5SP24`, bundle `com.logbook.7hl7y5sp24`, App Group `group.com.logbook.7hl7y5sp24` and existing companion identities were preserved. No uninstall, data reset, HealthKit enablement, certificate revocation, production change or main merge occurred.

Evidence is retained privately in ignored `artifacts/section-colours/iphone-final-wifi-20261218/`: summary, device connection, install, signing/build and launch receipts. `deployed-source-proof.json` matches **132 tracked source/resource inputs**, zero mismatches, with only the existing signing-copy App Group substitution. The dirty worktree in the receipt consists of preserved unrelated QA/Xcode copies, not changed application inputs. The first deployment attempt stopped safely on a disconnected device; a bounded read-only device probe recovered the existing wireless link before the successful run.

## Implemented scope

- Preserved the approved Home grid, page order, widget sizes, dock, existing themes, offline records, nutrition/training systems and companion targets.
- Training blue, Food green, Sleep purple, Weight teal, Supplements amber, Hydration cyan and History gold are adapted to each theme's palette. Pure section pages share a tint; Daily combines widget-specific colours. Page identity is inferred from content, so renaming/reordering does not change section assignment. No persisted theme replacement or fabricated new theme was introduced. Native Nutrition and Next Workout Home Screen widgets share these palettes; OS rendering modes still apply.
- Text/actions meet 4.5:1 contrast and tracks 3:1 against both wallpaper-extreme composites. Existing explicit theme foregrounds are also checked over the new surfaces. Tint does not compound inside nested panels. Existing readable system typography remains intact.
- Medium Weekly Summary replaces the vacant former activity-heatmap row and is available in the existing gallery. It derives current local-calendar-week data from actual completed sessions, actual food entries, recorded main sleep nights and valid weigh-ins. Missing observations stay missing, naps/deleted/future records are excluded, and a single weigh-in never becomes an invented zero change. Preferred weight units are respected. Tapping opens History.
- One-time layout introduction uses an optional backward-compatible flag. Existing IDs/records and occupied custom slots are preserved; removing the new widget does not cause it to reappear. Original 38 widget kinds remain, with one approved addition (39); all 17 existing themes remain.
- Food meal-management controls use actual daily-page layout rather than legacy List headers. Advanced tools retain separate accessibility identities. Regression journeys select the intended meal, respect the pinned Undo banner, dismiss confirmations and wait for the actual foreground Back control. Copy/replace still asserts 900 kcal and unrelated-meal retention; whole-item removal still asserts the retained 500 kcal. No tests or meaningful assertions were removed.
- Hosted XCTest startup now uses the isolated QA repository rather than normal app startup/integration publication. UI fixtures remain synthetic. Real backups were never test fixtures or uploaded.

## Physical results by source

Xcode 27.2 (27B52), iPhone 16 Plus / iOS 27.2.1 (24B156).

| Source / check | Passed | Failed | Skipped | Limits |
|---|---:|---:|---:|---|
| Functional repair candidate, eight targeted regressions |5|3|0|Food recovery hit the Undo footer; Back query saw an invalid transition frame; theme sweep exceeded its initial five-minute allowance. Completed results preserved.|
| `86bc11f` follow-up: recovery, program switching, exhaustive themes |2|1|0|Recovery and switching passed; 743-second theme sweep reached a Daily page-frame readiness failure. Not a full-theme pass.|
| Seven repaired functional journeys, across the two runs above |7 distinct passes|—|—|Union of named successful workflows, not another suite and not additive test counts.|
| `694b113` complete units |140|0|1|141 executed; live-provider gate skipped. Includes five summary tests and all-theme colour contrast.|
| `694b113` seven targeted UI cases |5|2|0|All eight journal pages in Default/Dark, Dock, quantity/Undo and three-theme Home captures passed. PiP covered Skip in daily sequence; summary accessible label needed correction.|
| `f2759b2` exact physical unit rerun |140|0|1|141 executed; hardware snapshot protection passed; live-provider gate skipped.|
| `f2759b2` only two failed UI cases retried |2|0|0|Daily sequence/persistence and empty summary/History navigation passed, unchanged expected results.|
| `1ffc9d9` normal signed build/install/launch |n/a|0 observed deployment failures|n/a|The child source explicitly qualifies the same palette property for older Swift. Local build and launch are verified; exact-source suites are pending in CI.|

Do not sum repeated/overlapping candidate counts as full-suite totals. Physical XCTest result bundles and logs are under `artifacts/phase5/device-tests/Resume*` and `artifacts/section-colours/device-tests/`, plus `/private/tmp/phase5-resume-*.log` and `/private/tmp/section-*.log`. A host-only harness did not execute due to its XCTest framework setup; the actual model/contrast methods subsequently passed on iPhone, which is the evidence reported here.

## Independent CI

At predecessor `1472701`, full #235 completed on iPhone 16 and SE / iOS 26.5: **units 133/0/2 and UI 41/6/1 on each device**. The failures drove the repaired Food, program and widget journeys above. The iPhone 18 Pro wrapper skipped app testing because its exact device was unavailable; this is not a pass.

At `694b113`, Daily Journal #7 iPhone 16 and full #236 SE failed **before XCTest**: Xcode 26.6 rejected a closure that shadowed the panel palette. **Zero tests executed** in those failed builds; the other paired jobs were cancelled. The compatibility fix at `1ffc9d9` explicitly uses `self.palette`, with unchanged rendering behavior. Local Xcode 27.2 compilation passed; do not claim that the older-compiler gate has passed before observing its final run.

Exact-source [Daily Journal #9](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/50336412384) and [full #238](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/50336412148) are **pending at this checkpoint**. Expected final discovery is **141 unit + 50 UI = 191** cases. No unexecuted/cancelled/unavailable case is counted as passed. Local Simulator suites were not started, respecting the user's existing CI preference; generic Simulator build-for-testing passed on the colour/summary implementation. No local simulator was stopped or erased.

## Screenshots and remaining gaps

Before: `artifacts/phase5/screenshots-before/` retains four actual source-47605d1 SE captures. After: `artifacts/section-colours/final-targeted-evidence/manifest.json` retains source-694b113 screenshots of all eight journal pages in Default/Midnight Glass and all four Home pages in Default/Gold (Midnight Luxe)/Midnight Glass. Subsequent changes were accessible-label ownership and the explicit palette property reference, not layout redesign. Different-source/device candidates are not a pixel baseline or user visual approval. PiP-containing recordings remain private/local and were not committed or uploaded as reference art.

Outstanding: final-source full CI; the long all-theme page-readiness failure and complete rendered-theme acceptance; independent visual approval; real SpringBoard widget rendering/taps/privacy/rollover, Watch installation/runtime, and external-audio observation on this final source. Native preview and hardware-unit evidence do not prove these manual integrations. Health access stays disabled and the authentication provider remains deferred. No local test/deploy process needs the Mac to stay awake now; queued GitHub jobs can run remotely. Review their final artifacts and fix any actual failures on resumption.

The unrelated H01/P02/P03 tracker edits, twenty-line historical milestone/report additions, Watch scheme and xcuserdata remain preserved and excluded from commits.
