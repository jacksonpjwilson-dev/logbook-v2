# Dashboard Polish and Dynamic Widgets — December 18, 2026

**Installed source `7398d578ffd1aefa50c6097a8125dcf19f4f66dd`**, tree `720dcc4f25c530851a847891ae2abc2589961ee9`, branch `codex/default-theme-gate1`, unmerged. A subsequent documentation-only commit records this evidence.

## Implemented

Shared sentence-case headers put restrained semantic icons at the trailing edge. The compact named selector under the personalized header replaces dots/current-page duplication, stays synchronized with swipes, supports additional/renamed/reordered pages and preserves the five-item dock. A narrow one-time migration renames original default Food/Progress titles while preserving IDs, widget positions and non-default names. Original bar/ring and concentric macro visualizations share the existing totals/dated targets; preferences persist per widget and are available in gallery/customization. Missing/zero progress stays neutral; consumed/target/remaining/over-target values remain explicit.

Theme presets centralize frosted, satin and solid materials, transparency, highlights, borders, shadows and unblurred wallpapers. Semantic colours never own backgrounds or primary typography. Matte front/rear artwork was made with the imagegen skill from retained MIT source art; original alpha silhouettes clip the new art and original region masks remain independent. Metadata, manual targets, all six known splits and neutral unknowns retain existing mapping rules. No new dependency or data source was added.

Workout cards derive undecided/planned/rest/active/completed states from actual journal intentions, active drafts and chronological completed history. Active clocks respect pause time; completion shows actual exercises/sets/duration/PRs and opens that session. Rest does not advance a cycle. Captured plans stay valid only within the active program, and explicit workout starts synchronize the daily intention. Native workout/check-in presentations share the same derived state; rollout and real SpringBoard/Watch presentation remain separate verification.

## Test evidence and limits

Xcode 27.2 (27B52), iPhone 16 Plus / iOS 27.2.1 (24B156).

| Run | Passed | Failed | Skipped | Scope |
|---|---:|---:|---:|---|
| Initial candidate units (147 executed) |145|1|1|Only the old default page-name expectation failed; updated to the user's approved names, preserving inventory assertions.|
| Initial candidate UI (8 executed) |7|1|0|New states, custom pages, rest, preference persistence, anatomy, swipes/native previews passed. Old page helper depended on the removed current-page static label; it now verifies selected control and actual page content.|
| Next candidate complete units (147) |146|0|1|All model/contrast cases passed.|
| Next candidate UI (4) |1|3|0|Native previews passed. Recorded PiP covered Edit/selector and a notification interrupted Back; no assertions weakened.|
| Only affected UI retries |3|0|0|Daily routing, visualization persistence, 68 four-page captures across 17 themes. A separate local-only PiP-tuck assistance case passed; it is not counted as an app test.|
| Final-source complete units (148) |147|0|1|Includes saved-plan/program consistency, optional preference decoding, theme invariants, real progress and duration.|
| Final-source focused UI (2) |2|0|0|Planned/active/completed/unconfigured states and session navigation; concentric Small/Medium/Large footprints.|
| macOS domain smoke |15|0|0|Actual model/contrast/summary tests before final compact styling; not iOS UI evidence.|

Do not sum overlapping retries as full-suite totals. A Wi-Fi-unavailable destination attempt started zero tests before the final successful run. Physical synthetic storage never uses real user records. No local Simulator was booted/stopped/erased. Signed device builds passed throughout the final implementation; full exact-source iOS UI and exhaustive custom-widget/theme/size combinations remain CI/manual work.

Evidence (private/ignored): `artifacts/section-colours/device-tests/DashboardPolish*`, `dashboard-unobstructed-evidence/manifest.json` and four contact sheets, `dashboard-state-size-evidence/manifest.json`, `dashboard-source-proof.json`. Obstructed PiP/notification recordings remain local, are not committed, and are not reference art. Header/capture changes preserve all meaningful quantity, layout, navigation and persistence assertions. The shared all-theme UI allowance is bounded at 600 seconds; CI's maximum was raised to 900 to accommodate the expanded 17-theme capture method while other tests retain their default allowance. New dashboard tests are included in focused CI.

## Deployment

`ci/deploy-iphone.py` built and signed app/widget/Watch, validated signing, installed over existing identity via actual **localNetwork Wi-Fi**, and normal PID **782** survived **15 seconds**. All 138 application/resource and 26 canonical test inputs match source; only the existing signing-copy App Group substitution is allowed. A local-only test assistance class in the ignored copy is excluded from canonical counts. Bundle/team/App Group/companions, data and HealthKit-off policy remain unchanged. No uninstall/reset/certificate revocation, production change or main merge occurred.

## Independent CI and remaining findings

Exact source [full #241](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/50399720104) and [focused #12](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/50399719915) are pending. Expected canonical discovery **148 units + 56 UI = 204**. No pending, skipped or unavailable execution is a pass.

Prior appearance source `90796a4`: full #240 / iOS 26.5 on **iPhone 16 and SE**: each complete units **140/0/2**, UI **48/2/1**. Remaining UI failures: program-switch selector snapshot on both; Food targets/hydration/favourites/recents/recipe on 16; historical weight editing on SE. Focused subset units **64/0/1** and UI **28/0/1** on 16, **27/1/1** on SE (superset relationship label). Complete all-theme page-readiness tests subsequently passed on both devices. iPhone 18 Pro was unavailable and its testing skipped despite a successful workflow wrapper.

Focused #11: units **140/0/2** on each device; SE UI **13/1/1** (simulator app termination failed during the 17-theme sweep). iPhone 16 runner exited unexpectedly and restarted with zero remaining tests; its final aggregate is not inferred from partial log output. This is an infrastructure gap, not a zero-test pass. Exact-source CI/new practical flows and user's visual approval remain open, as do real widget/Watch/audio acceptance. The queued Daily Interaction package will address overlapping food, historical editing and training usability findings without discarding successful evidence.

The unrelated H01/P02/P03 rows, historical milestone/report additions, Watch scheme and xcuserdata remain preserved and excluded. An automatic staging review rejected folder-wide staging; explicit verified file staging succeeded, with no unrelated files committed.
