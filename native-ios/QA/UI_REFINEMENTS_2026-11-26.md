# UI refinements and local first-launch setup

The November 26 request authorizes sharing the current functional widgets across themes and replacing the opening artwork with the supplied MP4. The user's subsequent decision defers account-provider selection and real registration. Account authentication and cloud synchronization remain unimplemented. Apple Health permission remains disabled, with an informational optional setup stage.

The dashboard now puts date, title, page name and Edit in a compact header. The November 27 user decision allows rectangular cells: column width and row height are calculated independently from the safe available space. The grid fills the width with 14-point side insets while retaining four rows, four horizontal pages and the fixed dock without vertical scrolling. The geometry assertions now check side insets and logical row/column spans in place of superseded square-only assertions. This explicit product decision is recorded in AGENTS.md and the approved handoff.

The old renderer selected updated widgets only when the theme was Default and the page exactly matched a stock layout. Shared widget selection now follows widget kinds and variants across themes and customized layouts. Background artwork, palettes, borders, materials and shadows remain theme-controlled. The repository currently exposes 17 theme IDs. Earlier requirements describe 19 distinct designs, so complete reference coverage remains a separate pre-existing gap.

Theme preview images previously had a fixed height but unconstrained aspect-fill width, permitting drawing and interaction geometry beyond their apparent card. Previews now constrain the image width to their grid cell, clip it, give the preview label an explicit hit shape and keep the preview image inside that tappable label. The decorative dashboard backdrop does not intercept touches. A first attempted fix incorrectly disabled hit testing on the image; the persistence test exposed that mistake. The corrected test requires the gallery to close before checking the selected theme, preventing its visible title from producing a false pass.

The supplied 720 × 1264 MP4 runs for approximately 6.04 seconds. Playback uses a full-screen aspect-fill AVPlayerLayer, completion and failure callbacks, and a nine-second fallback. The center logo fits within the iPhone portrait crop in the inspected sample frames. Physical playback and user visual approval remain separate verification gates.

Setup has nine stages, back navigation, optional steps, persistent draft progress, manual nutrition targets, preferences, optional workout creation, theme selection and a Settings entry for revisiting setup. Preferences are initialized from existing data. Completion saves goals, selected units, optional workout/supplement and completion state in one transaction. Missing setup data decodes from older backups without replacing records. Accounts are explicitly marked deferred.

## Source and verification boundary

Current app source: `3829e887ab97c8433bf0f96cbdfc8d7cd3a8283e` on `codex/default-theme-gate1`. The full-width geometry and shared theme rendering were last changed in `543cb663c39b795d59cdbb1dfff64d9bdc0b417d`; `92c17aa` changes setup edit persistence and its input precondition assertion; `3829e88` additionally scopes validation to the current stage while retaining full validation before completion. A later QA/documentation commit must not be described as a different installed app build.

The SE result in Actions #191 restored a truncated name after immediate termination. Setup originally saved in a deferred SwiftUI `onChange` callback. The final fix saves each field binding synchronously and saves step changes directly, closing the termination window. The UI test now confirms complete input before interruption and still requires the exact full name after relaunch. No expected value was relaxed.

Review also found that global validation on every Continue could trap a user on an earlier stage after navigating Back from invalid later input. Current-stage validation now permits returning to the relevant fields, and final completion still validates every preference. A new regression test covers invalid future nutrition/sleep/hydration values without blocking earlier steps.

## Test results

Counts below describe individual runs; retries are not added together as distinct coverage. `P/F/S` means passed / failed / skipped. Unavailable devices and interrupted/unexecuted tests are separate.

| Source / run | Device / OS | Units P/F/S | UI P/F/S | Limits |
|---|---|---:|---:|---|
| `3829e88`, local focused (matching source tree `02a4c25`) | iPhone 18 Pro, iOS 27.2, Xcode 27.2 | 67/0/1 | 1/0/0 | All units, including validation navigation, and exact-input setup interruption/resume/completion passed. |
| `3829e88`, Actions #193 | iPhone 16, iOS 18.5 | 67/0/1 | 18/1/0 | All refinement tests passed; remaining full-suite failures are listed below. |
| `3829e88`, Actions #193 | iPhone SE (3rd generation), iOS 18.5 | 67/0/1 | 17/2/0 | All refinement tests passed; remaining full-suite failures are listed below. |
| Actions #193 | iPhone 18 Pro | Unexecuted | Unexecuted | Runner lacks this simulator; 68 unit and 19 UI tests unexecuted, not passes. |
| `92c17aa`, local focused | iPhone 18 Pro, iOS 27.2 (24B8117), Xcode 27.2 (27B52) | 66/0/1 | 1/0/0 | All units plus exact-input immediate setup interruption/resume/completion passed. |
| `92c17aa`, local themes and launch | iPhone 18 Pro, iOS 27.2 | — | 1/1/0 | Launch passed; matrix failed before the first preview. Log shows Head Quarter interrupting the Settings tap, then Food appeared instead of Settings. Local focus interference limits this attempt. |
| `92c17aa`, Actions #192 | iPhone 16, iOS 18.5 | 66/0/1 | 18/1/0 | All three refinement tests passed. Existing Sleep workflow failed the permanent-deletion postcondition. |
| `92c17aa`, Actions #192 | iPhone SE (3rd generation), iOS 18.5 | 66/0/1 | 18/1/0 | All three refinement tests passed, including exact setup input restoration. Existing Add Supplement navigation failed. |
| Actions #192 | iPhone 18 Pro | Unexecuted | Unexecuted | Runner lacks this simulator; app-test step skipped, not a pass. |
| `543cb66`, Actions #191 | iPhone 16, iOS 18.5 | 66/0/1 | 17/2/0 | All-theme, setup and video checks passed. History Back and Workout Calendar navigation assertions failed. |
| `543cb66`, Actions #191 | iPhone SE (3rd generation), iOS 18.5 | 66/0/1 | 17/2/0 | All-theme and video passed. Add Supplement navigation failed; setup name restored truncated, corrected in `92c17aa`. |
| `543cb66`, local targeted retry | iPhone 18 Pro, iOS 27.2 | 0 executed in this retry | 3/0/0 | Geometry + setup + video passed; XCTest additionally recorded one unit-host attachment error. The overall invocation exited 65. |
| `543cb66`, local full attempt | iPhone 18 Pro, iOS 27.2 | 66/0/1 | 11/4/0 logged | Split-editor test interrupted; three refinement tests not started. Host suspended overnight. Result bundle is unreadable after cancellation; counts come from the retained log. |

The live-provider test is the single deliberate unit skip. It is not counted as a pass. Actions #191 ran all 19 UI tests on each available CI device, including 17 themes × two data states × four pages: **136 theme/page screenshots per device**. Both devices passed the full-width layout workflow and all six small Daily-widget navigation regions.

Local full-attempt failures at `543cb66`:
- Food Copy: confirmed items did not leave the picker available for additional entries.
- Food Manual Entry: multiple matching `food-option-search` elements.
- Food Targets/Recipes: no matching `food-option-search` element.
- Workout History: one same-day session was found where two were expected. The test crossed an overnight suspension and date change, so a fresh focused rerun is needed before classifying this assertion as an application defect.

The old Food failures remain open on iOS 27.2; all three passed on both iOS 18.5 devices in #191. This difference alone does not prove simulator-only defects. History and calendar navigation failures likewise remain open until independently reproduced and classified. Outstanding QA remediation remains suspended by the user's instruction. No unrelated QA working copy was incorporated.

A prior complete local candidate run at `35b2528` recorded units 65/0/1 and UI 11/7/0 (18 UI tests; matrix excluded and attempted separately). It is historical evidence, not verification of the final source. Earlier preview attempts exposed and corrected the Settings row and image-label hit targets; an interrupted matrix is not counted as a theme-suite pass.

## Working-tree preservation

Pre-existing changes remain excluded from the task commits: the Watch scheme and Xcode workspace user data, the Weight-saved/Add Supplement helper edits in DailyHomeUITests, earlier milestone/report notes, and H01/P02/P03 tracker working copies. Their relevant difference is a local alert dismissal and scroll before Add Supplement; that unverified QA change was not silently folded into the UI work. Older cloud working copies were unavailable for comparison and were not merged.

## Build and iPhone deployment

Final source `3829e88` passed the simulator test build, the signed iOS device build including widget and Watch companion, and `codesign --verify --deep --strict`. The temporary device project uses the existing deployment script's modern Watch target configuration; the repository's legacy standalone Watch scheme still has the previously observed duplicate-executable build limitation. This is not physical Watch functional verification.

The final source **`3829e887ab97c8433bf0f96cbdfc8d7cd3a8283e` is installed** on **iPhone 16 Plus / iOS 27.2.1 (24B156)**. The November 28 installation used the connected **local-network transport**, replacing the existing application in place. To honor the user's **“Verify launch later”** decision, only installation was performed using the validated signed bundle; launch survival was not attempted. Evidence: `native-ios/QA/artifacts/ui-refinements-20261128/deployment-status.json`.

Earlier source `543cb66` was installed over wired USB on November 27 but its launch was blocked by the lock screen. Source `c68747e` survived a 15-second launch check before that; it does not verify the later builds. The current source’s physical functional/launch verification remains deferred. Existing app data was never uninstalled or reset. App, widget and Watch identities remain `com.logbook.7hl7y5sp24`, `.widgets` and `.watchkitapp`; App Group remains `group.com.logbook.7hl7y5sp24`. HealthKit access remains disabled.

## Screenshots and remaining gates

Local evidence is preserved under `native-ios/QA/artifacts/ui-refinements-20261128/` (ignored evidence files, not approved baselines). This includes Default's four final-width pages and video, reviewed SE empty Default / populated Ocean / bottom-gallery Teal & Coral captures, and exact focused-test summaries. Actions #191 artifacts are available from [the workflow run](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/46026558552), with retention through December 27, 2026. The iPhone 16 display-specific launch, all four Home pages, empty Default and populated Ocean captures are preserved in the `iphone-16-191` evidence directory.

The retained Default and Ocean SE screenshots fit the 14-point side insets, retain the ring beside three bars and working-content arrangement, and show the bottom row above the dock. The inspected iPhone 16, SE and local iPhone 18 Pro launch captures fill both safe areas without letterboxing and keep the central logo intact. Physical playback and user visual approval remain distinct from the bounded launch test. All four iPhone 16 Home captures were inspected for exterior fit and dock clearance; detailed visual fidelity remains unapproved. UI-test headers deliberately show November 4 while synthetic fixture/calendar dates follow the run date; that test-only heading is not evidence of an application date-routing defect.

Next milestone: automatically proceed with the November 28 Phase 2 development package after this separate checkpoint. The user accepts the current exterior container sizing and explicitly supersedes the calorie widget’s side-by-side arrangement with a centered ring above full-width macro bars in Phase 2. Shared rendering, profile data, completion status and durable setup are reused. Deferred physical launch and older QA findings remain recorded. Real authentication, backend/provider selection, complete approved-theme reference coverage and physical Watch/Health/manual acceptance remain separate open work. The branch stays unmerged.

## Final CI #193 findings

- iPhone 16: error: -[LogbookUITests.DailyHomeUITests testFoodManualEntryOptionsHistoryCorrectionAndRecovery] : XCTAssertTrue failed - Food History navigation opens the persistent record screen
- iPhone SE (3rd generation): error: -[LogbookUITests.DailyHomeUITests testCheckInSleepNapWeightAndSupplementWorkflow] : XCTAssertFalse failed - Permanent deletion removes the record from recovery; error: -[LogbookUITests.DailyHomeUITests testWorkoutCompletionHistoryEditingAndRecentlyDeletedRecovery] : XCTAssertTrue failed

All three refinement UI tests passed on both available CI devices: every theme in empty/populated states, exact-input setup resumption/completion, and launch. Full-suite failures remain separate open QA work. Final-source CI artifacts are linked from [Actions #193](https://github.com/jacksonpjwilson-dev/logbook-v2/actions/runs/46143514699). A subsequent QA-only commit changes no application source, assets, test expectations, signing or production configuration.
