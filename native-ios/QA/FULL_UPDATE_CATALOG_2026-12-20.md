# Full update — exercise catalog checkpoint

Source **c2821c8645575309731d81f417a8ce5ac2a6ec2e**, tree **2273c9e4040fed63ecfeb16df002bf079e14b03a**, existing development branch unmerged. **IN PROGRESS:** functional catalog checkpoint implemented; universal demonstration coverage is blocked by missing trustworthy licensed art. This is not full-handoff completion.

## Result and preservation

Training now exposes a real Exercise Library. Library, plan-add and plan-replace share A–Z results, multiword name/alias/muscle/equipment search, primary-muscle/equipment filters, practical technique disclosure, structured primary/secondary targets and actual per-exercise completed-session history. Explicit Add to Workout chooses the destination plan; add/replace screens retain direct selection and separate technique/history information. Custom exercise creation remains available. No exercise or workout is started merely by browsing.

The offline catalog has **361 stable entries**: all **158** existing builtin identities preserved plus **203** selected additions, with 361 unique exact names; aliases are fields, not extra exercises. Existing named machine variants remain for historical identity. A versioned append-only seed merge preserves personal definitions, custom same-name definitions, plans, completed history and active snapshots. New planned/active rows snapshot primary/secondary arrays, so later catalog/plan changes do not redefine their anatomy. No HealthKit access, new paid service, production identity or dashboard geometry changes.

## Demonstrations and provenance

**30/361 entries** have reviewed exercise-specific demonstrations: **59** unmodified source position images, **2,928,395 bytes**. **331 have no demonstration.** Every gap is enumerated in [coverage.csv](../../../ci/exercise-catalog/coverage.csv); no generic person or unrelated equipment image fills a gap. This is a disclosed incomplete requirement, not a universal illustration claim.

[Reproduction and licensing](../../../ci/exercise-catalog/README.md), pinned JSON revision/hash, selected IDs, corrections, image authors/license IDs/original URLs/downloaded thumbnail URLs/hashes and rejection decisions are committed under `ci/exercise-catalog/`. Added JSON data is explicitly Unlicensed by its source; its uncertain-rights image collection was not downloaded. Selected wger media retains image-specific CC BY-SA 3.0/4.0 attribution from Everkinetic (27 identities), cshep442 (2), utkb (1). Data and demonstration credits are shown in details. Official thumbnails are copied without pixel alteration and work offline; actual PNG/JPEG signatures determine bundled extensions.

All **46** initial candidates and **66** paired-position candidates were visually inspected. Rejected mislabeled leg-extension images offered as leg curls/hip thrust, uncertain/watermarked attribution, ambiguous fly movement, full sit-up mislabeled as isolated crunch, and bilateral images labeled one-arm. Normal barbell-row imagery is assigned to the normal Barbell row identity. There are no cross-identity duplicate source hashes. Unsupported anatomical regions remain correctly named without inventing an unrelated mask. Universal media coverage needs further original or specifically licensed exercise-matched art; no paid dependency introduced.

## Local evidence by device

Xcode **27.2 (27B52)** / iOS Simulator **27.2**. Only isolated synthetic records.

| Evidence | Device | Passed | Failed | Skipped | Scope |
| --- | --- | ---: | ---: | ---: | --- |
| CatalogBrowserBaseline | iPhone 18 Pro | 7 | 0 | 0 | Search/aliases/filters, legacy decoding, anatomy |
| CatalogMigrationAndBrowser | iPhone 18 Pro | 69 | 1 | 0 | 68 units + plan-actions UI passed; new Library locator failed |
| CatalogMediaAndBrowserRepair | iPhone 18 Pro | 68 | 1 | 0 | Units passed; actual Menu empty-center defect exposed |
| CatalogMenuHitRepair | iPhone 18 Pro | 1 | 0 | 0 | Full-width Add to Workout workflow |
| CatalogCheckpointValidation | iPhone 16 | 170 | 0 | 2 | Complete units **168/0/2**, Library persistence UI and demonstration UI **2/0/0**; its invalid dark alias is excluded from dark evidence |
| CatalogFinalSecondSize | iPhone 18 Pro | 2 | 0 | 0 | Final Library addition persists after relaunch; actual Default/Midnight Glass rendering |
| CatalogStableVisualInk | iPhone 18 Pro | 1 | 0 | 0 | Final full-screen Default/Midnight captures, actual black-line image-pixel assertion |

Counts overlap across candidates and must not be summed. The final app inputs match the complete-unit run; subsequent changes affect only UI capture/valid theme selection. All 30 illustrated items/59 assets resolve locally in the unit asset check. Two unit skips remain live food-provider workflow and Simulator hardware Data Protection. **76 canonical UI cases; only two unique catalog workflows covered here, 74 other final-source UI cases unexecuted locally.** Full package UI/CI regression remains pending.

### Failures diagnosed without weakening assertions

- iOS combines `LabeledContent` into “Primary, Quadriceps · Glutes”; the first new test incorrectly sought a standalone exact value. Explicit semantic label/value and stable identifier now preserve the exact muscle assertion.
- Add to Workout's apparent row included non-tappable empty space. Actual recording showed no menu after a center tap. Full-width content shape and bordered control repaired the application interaction; actual destination and persisted plan assertions passed.
- A `.png` media URL returned JPEG. The bundler stopped on its signature guard before declaring success, then was corrected to preserve original format/bytes. The intermediate 68-unit run did not represent complete media integration.
- A new test used `dark`, which is not a real theme ID; corrected to `midnight-glass`, without counting its earlier Default fallback as dark verification.
- Early app-only captures/large previews appeared blank or partial. Final captures use the full screen after bounded 0.5s settling; image-pixel assertions passed. Original PNGs, flattened review JPEGs and reduced review copies were inspected. Both actual themes show the paired bench demonstration, readable metadata and controls. No application image-rendering defect was established or claimed fixed. Full-size preview limitations must not be mistaken for an application bug.

Artifacts: ignored `QA/artifacts/full-update-2026-12-20/` named result bundles; `catalog-stable-visual-evidence/`, `catalog-final-evidence/`, first-size and failure evidence preserved. Full raw source/paired media review sheets remain in the private research cache. Frozen manifest covers **298** app/test/resource inputs. This is representative light/dark rendering, not every exercise in every theme or user visual approval.

## Independent CI / remaining package

Latest inspected prior source **31bf961**: Daily Journal **#21**, both iPhone 16 and SE/iOS 26.5 complete units **164/0/2**, focused UI **27/2/1**. Failures: Supplements per-item control expected without selecting a footprint that supports the full checklist; obsolete Phase 4 hardcoded 17-theme inventory after eight approved additions. Supported-size authority explicitly permits Medium checklist only where space allows and reserves fuller checklist/Mark All for Large; verify setup against that authority before changing application geometry. Daily Home **#250** complete UI jobs were still running when inspected; unavailable iPhone 18 Pro tests remain unexecuted despite wrapper success. Predecessor #20 failed/#249 cancelled. Do not count CI as passed.

Next: finish source deployment receipt; repair diagnosed CI setup/old-inventory defects with precise retained assertions, implement exactly fourteen themes/four safe retirements and grouped gallery, capture/compare actual screenshots on two sizes, run final full local/CI regressions. Existing older QA/milestone/tracker/Watch scheme/workspace changes remain protected and excluded.

## Deployment

Permanent script built/signed app/widget/Watch, passed strict codesign and over-installed on iPhone 16 Plus/iOS 27.2.1 (24B156) via actual wired USB. Normal PID12553 survived15 seconds. All298 frozen app/test/resource inputs match published/deployed source except established App Group substitution. App data, identity, HealthKit-off policy and unrelated QA/Xcode copies preserved. **The catalog checkpoint is installed.** Evidence: ignored `artifacts/full-update-2026-12-20/catalog-deploy/summary.json`. Launch survival is distinct from full functional verification. A subsequent QA-only child does not alter this deployed app.
