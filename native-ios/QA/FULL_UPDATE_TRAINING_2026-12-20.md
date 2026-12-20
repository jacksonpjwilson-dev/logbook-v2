# Full update — plan, anatomy and lower-page checkpoint

Status: IN PROGRESS. This is checkpoint 2 of the full package, not completion of catalog or themes. Published source **31bf96153537418cadfbe73a30c0c21a2b28b108**, tree **32a94bcf7a813909c84d930cb3a9c1739c2bb37f**, branch unmerged. Xcode 27.2 (27B52), iOS Simulator 27.2.

Explicit saved muscle targets now take precedence over exercise metadata, normalize aliases/case, and render immediately for zero-exercise plans. New plans do not guess anatomy from titles. A one-time migration preserves six known legacy split configurations; explicit neutral overrides remain neutral. Active/completed sessions retain target snapshots independently of future plan edits. Existing realistic masks are retained with stronger primary/secondary visibility; seven synthetic map captures were reviewed, including neutral and the six split combinations. The real empty Chest and Shoulders workflow passed editing and relaunch checks. Cross-theme/tiny-size review remains open.

Visible exercise menus support move, replacement and confirmed removal. Replacement retains row identity, sets, reps, rest and compatible settings. Active/completed snapshots and rotation remain independent. Empty plan Start and empty saved workouts are prevented; intentional Quick Workout drafts remain available. Edit targets has a complete tappable area, distinct summary and visible icon; Rename and Start are explicit controls.

## Evidence by device

- iPhone 16: TrainingPlanFixtureRepair.xcresult, complete units **164 passed / 0 failed / 2 skipped** (166); visible plan action UI **1/0/0**. This precedes the final count-label fitting change and Food footer styling.
- iPhone 18 Pro: TrainingLowerFinalSecondSize.xcresult, complete units **164/0/2**, empty-target UI **1/0/0**. Its new lower-route test failed because it launched an intentionally dock-free QA page. Retried route setup then used the wrong existing title capitalization. Those are test defects, not proven application navigation failures.
- Final lower-route repair: LowerJournalTitleLocatorRepair.xcresult, **1/0/0**, iPhone 18 Pro. Food History, Sleep History and Workout Calendar routes passed. Three actual lower-page captures inspected: clear day labels, theme-owned cards, readable controls; no claim of all-theme review.
- Final count-label fitting run: PlanHeaderFinal.xcresult, **1 passed / 0 failed / 0 skipped**, iPhone 16. Both final actual captures inspected; count now wraps fully and explicit chest/deltoid highlights are visible. The earlier actual detail capture exposed truncation, now allowed to wrap vertically at subheadline size.
- Two full-unit skips remain live food-provider workflow and Simulator hardware Data Protection; no skipped work counted as passed. Full UI/CI regression on final package remains pending.

Initial build-only fixture parameter-order errors executed no tests. Initial unit failures exposed old synthetic empty-plan fixtures and one overprecise Date equality assertion; fixtures now configure real exercises without changing expected rotation behavior, and repository timestamps use the existing millisecond tolerance. Native menu-origin confirmation may offer outside dismissal rather than Cancel; the UI asserts dismissal preserves the row before separately confirming removal. Completed results are preserved, not summed across retries.

## Chart and lower-page audit

| Area | Decision | Reason / preservation |
| --- | --- | --- |
| Training daily completed-workout graph | Removed | Binary spikes duplicate the calendar. Weekly actual count/calendar and full history remain. |
| Training volume | Retained only with eligible completed weighted sets | Actual kg or lb × reps; no empty filler. Mixed exercise volume is aggregate workload, not strength comparison. |
| Food seven-day chart | Consolidated | Actual records, logged-day averages, native range/selection and history retained; duplicate text list removed. |
| Shared time axes | Day-level date stride | Avoid duplicate intraday labels; roughly four date ticks, values/selection preserved. |
| Sleep trend | Retained when recorded data exists | No fabricated zeros; recorded-day averages and manual/history routes remain. |
| Weight / nutrition / performance / Home charts | Retained | Existing real-record, connected-point behavior, domain/units/selection preserved; final all-theme audit still pending. |

Lower Food hydration/history/library/recipe cards and advanced toolbar menu consolidate actions. Training lower tools expose history and program management. Sleep lower history is a clear navigable card; preferences remain in its menu. Upper logging/summary structures are preserved, but stable upper before/after captures remain a final acceptance gap. Training Exercise Library route is intentionally pending the catalog checkpoint, not falsely marked complete.

## Preservation and outstanding work

Unrelated QA/milestone/tracker/Watch scheme/workspace copies remain excluded. No production data or HealthKit access. Catalog expansion, licensed demonstration coverage, four theme retirements, fourteen new themes and mandatory visual comparisons remain NOT STARTED. Prior independent CI failures are preserved in the Food report/current milestone for final remediation. Device deployment and exact source receipt will be appended after observing the script result.

## Physical deployment receipt

Permanent script built/signed app/widget/Watch, passed strict codesign, over-installed on iPhone 16 Plus / iOS 27.2.1 (24B156) via actual localNetwork Wi-Fi; normal PID 11374 survived 15 seconds. All 180 frozen inputs match published/deployed source except established App Group substitution. Existing app data and unrelated QA/Xcode copies preserved; HealthKit stays disabled. Source **31bf96153537418cadfbe73a30c0c21a2b28b108**. Evidence: ignored `artifacts/full-update-2026-12-20/training-deploy/summary.json`. Installation and launch survival are verified; full physical workflows and visual approval remain distinct. Subsequent QA-only commit does not change the deployed app.
