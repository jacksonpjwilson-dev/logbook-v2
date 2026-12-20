# December 20 full update — Food checkpoint

Status: IN PROGRESS. This is checkpoint 1 of the supplied full update, not completion of the package. Published source **`77bfe43433c859694b9a5dae6481f56b11cfb2e4`**, tree `5f2553c3c277a807a27bc8468b3a88d963b1efdb`. All 180 frozen application/resource/test inputs match the published tree.

## Implemented scope

- Separate dated diary deletion from recurring meal-template archiving. A meal deletion confirms the selected date, soft-deletes only matching log identities and recalculates calories/P/C/F through the existing shared state totals. Templates, recipes, food definitions and other dates remain intact.
- Visible per-entry actions, quantity/detail editor, explicit deletion and reversible orphan reassignment. Historical quantity edits scale that entry’s nutrient snapshot rather than the latest catalog definition.
- Guarded Undo uses a persisted deletion-operation UUID. Initial exact-record timestamp comparison failed after repository serialization; a regression exposed it and the corrected operation identity survives reopening and rejects a later conflicting deletion.
- Full saved Food Library, A–Z within weight, whole-item/serving and volume groups, no duplicate definition IDs, shared explicit arbitrary quantity confirmation, existing create/search/scan routes, editable reference values and reversible definition archives. Personal edits/archives cannot be overwritten by provider refreshes; historical snapshots are preserved.
- Initial theme-native lower Food cards. Upper banner, summary, quick logging and meal structure preserved except required deletion/edit controls. Further compactness/advanced-action consolidation belongs to checkpoint 2 alongside the remaining lower-page audit.

## Observed checks so far

Xcode 27.2; iOS Simulator 27.2 (24B8117), isolated synthetic repositories only.

| Run | Device | Passed | Failed | Skipped | Scope |
|---|---|---:|---:|---:|---|
| FoodStoreBaseline | iPhone 16 | 51 | 1 | 0 | 52 cases; two failing assertions in the new persisted-Undo case |
| FoodStoreRepair | iPhone 16 | 52 | 0 | 0 | Operation-ID repair |
| FoodCheckpoint | iPhone 16 | 55 | 0 | 0 | 53 store + two diary/template UI flows |
| FoodLibraryAndQuantity | iPhone 16 | 54 | 1 | 0 | 53 store + quantity UI passed; library navigation failed |
| FoodLibraryPositionRepair | iPhone 16 | 0 | 1 | 0 | Proper scrolling exposed an actual empty-center button hit region |
| FoodFinalValidation | iPhone 16 | 160 | 0 | 2 | Complete 160 units (158 pass, two skips) + two focused UI flows, before final editor/contrast refinements |
| FoodSecondDevice | iPhone 18 Pro | 58 | 0 | 0 | Final functional editor/store scope: 54 store + four UI workflows; before last contrast-only adjustment |
| FoodLibraryVisualFinal | iPhone 16 | 0 | 1 | 0 | Navigation/quantity/archive passed; restore test had not enabled native switch; final contrast screenshots captured |
| FoodArchiveToggleCheck | iPhone 16 | 1 | 0 | 0 | Complete library create/search route presence, quantity confirmation, definition archive/filter/restore; final contrast source |
| FoodSourceUnitsFinal | iPhone 16 | 158 | 0 | 2 | Complete unit suite against final compiled source |

Do not sum these overlapping runs into unique test counts. Final archive-filter check passed: 1 passed/0 failed/0 skipped; it also verified actual definition archiving and restoration. Final-source full units passed: **158 passed/0 failed/2 skipped**, 160 cases. Evidence: `FoodSourceUnitsFinal.xcresult`; final 180-input SHA-256 manifest retained in the same artifacts folder. Two full-unit skips remain live-provider integration and Simulator-only hardware Data Protection. All other UI suites remain unexecuted for this checkpoint.

The second-device archive/custom-food UI flow emitted one `Invalid frame dimension (negative or non-finite)` runtime warning during native keyboard focus, without an app source location. No failure or crash resulted; root attribution remains unresolved. Existing WatchBridge Swift 6 isolation warnings also remain. Do not describe these checks as warning-free.

## Failure diagnosis and visual evidence

- Library first failed with most of the card below the visible viewport. Corrected scrolling then still failed because `.buttonStyle(.plain)` left its empty center outside the hit region. Added a whole-card content shape; center tap now passes.
- Actual library screenshot revealed low-contrast primary-button text; explicitly applied the theme’s on-accent text and theme-native row surfaces. Final screenshots show white text against jade. Lower-card review also identified crowded short-range chart date labels and an overly narrow tools card; these are explicitly queued for the chart/lower-page checkpoint, not accepted as completed visual work. The upper-layout attachment is also a transition capture and is not a stable visual comparison.
- Recorded archive run showed its native switch still OFF after a semantic row-center tap. Updated test to hit the visible switch track and require value 1 before testing restoration; no weakened restore assertion.
- Evidence is retained under ignored `QA/artifacts/full-update-2026-12-20/`. One older editor capture caught a navigation transition; it is not accepted as a stable visual baseline. Later quantity-editor capture is stable and readable.

## Preservation and remaining package

Older milestone/QA copies, H01/P02/P03 tracker changes, Watch scheme and local Xcode workspace user data remain excluded. No app uninstall, data reset, identity change or HealthKit activation. No production/main merge.

Outstanding: final checkpoint/deployment receipts; lower Food compactness/chart consolidation; Training/Sleep lower sections; plan actions/empty-state safeguards; anatomical rendering/manual precedence; practical expanded catalog with exact licensed-image coverage; four-theme retirement/grouping; fourteen original high-resolution themes and actual two-size Simulator reference comparisons; final full regression/CI. Current installed app is still the prior dc16b30 version until a new deployment receipt is recorded.

## Device deployment receipt

`ci/deploy-iphone.py` was executed with the approved team/bundle/device identity. It stopped before build/install because device discovery found the paired iPhone unavailable. Follow-up CoreDevice info also reported `tunnelState: unavailable` with no booted device. An earlier read had shown a connected wired transport; that was not a successful deployment. No app was uninstalled or data changed. **Food checkpoint deployment remains pending; prior dc16b30 stays installed.** User was asked to reconnect/unlock while independent development continues. No signing/build/launch success is inferred from this preflight failure.

## Independent CI of preceding source dc16b30

Completed job evidence supersedes the stale top-level in-progress status. Xcode 26.6/iOS 26.5 (23F77): Daily Home #248 iPhone 16 units 153/0/2 and UI 63/4/1; SE units 153/0/2 and UI 59/8/1. iPhone 18 Pro wrapper succeeded but focused/full test steps were unexecuted. Daily Journal #19 both devices units 153/0/2 and focused UI 26/2/1. These are prior-source results, not Food checkpoint regressions.

Observed failing paths: native food keyboard focus; Program A switch locator; supplement gallery bulk-completion assertion; Phase 4 review entry assertion; SE additionally historical weight value, favorites filter and progression suggestions. Preserve meaningful assertions, inspect app versus test cause during the queued regression checkpoint. New source CI remains unobserved.
