# Approved Phase 3 request — source record

This records the user's supplied `CODEX_PROMPT.md` for the Phase 3 finishing pass. Apply its scoped product decisions through the authority order in `AGENTS.md`; implementation status and observed evidence are in `native-ios/QA/PHASE_3_2026-12-11.md`.

Original prompt SHA-256: `81a576d34212397c6e58e9c1125f7b8732a8f9f559cadfadd729cd467fce0b3a`.

The three approved direction images and four issue screenshots were inspected from `Logbook_Codex_Handoff.zip`. Original local references are retained in ignored `native-ios/QA/artifacts/phase3-work/handoff/Logbook_Codex_Handoff/`; they are design direction, not approved screenshots of the implementation. Future work must record a reference gap when those originals are unavailable. Current application screenshots and their exact source/device evidence are indexed in the QA record.

---

# Logbook — Phase 3: finishing pass and visual refinement

## Execution order
Finish your current Logbook task first. Inspect the working tree, existing changes and previous requirements; preserve in-progress work. Complete and verify the current implementation, resolve outstanding issues and create a separate Git checkpoint before starting this package. Then proceed automatically with the requirements below. Reconcile overlap rather than implementing the same feature twice. Do not reset data, restart the app from scratch, revert unrelated changes, or wait for another approval between phases. If a genuine blocker prevents completion, document it accurately and continue independent work where safe. Use the existing repository and app architecture.

## Reference hierarchy
- `approved_mockups/01_food_log.png`: approved direction for richer internal screens, typography, food summaries, semantic colors and practical cards.
- `approved_mockups/02_workout_detail.png`: approved direction for realistic anatomy, workout summary and exercise rows.
- `approved_mockups/03_muscle_graphic_direction.png`: approved visual treatment for a muscle-highlight illustration. This is a close-up concept, NOT a replacement for the medium dashboard widget or a pixel-accurate anatomical reference.
- `current_screenshots/`: actual app screenshots with current problems; retain the existing dashboard structure and user-approved themes.

Use the latest dark mockups as design direction rather than forcing a dark theme on all users. They deliberately dial back the earlier cartoon-like style. All mockup values, exercises, dates, images and charts are examples, not seed data. Do not copy the mockup screenshots as functional screen backgrounds. Build actual native controls and data-bound components. Avoid excessive neon, glow, glossy 3D icons, cartoon illustrations, oversized decorative graphics and marketing-style filler.

## 1. Replace the workout muscle illustration
The current Next Workout widget uses a simplistic person icon. Replace it with a professional, realistically proportioned anatomical model with distinct muscle regions, neutral grayscale or slate shading, and restrained colored overlays. Use front and rear views or a suitable three-quarter view when appropriate. The model should look like a fitness anatomy visualization, not an emoji or stick figure. Keep the medium widget footprint unchanged; fit a meaningful illustration on the right without crowding the text or action buttons. Larger front/back views can be used on workout detail screens.

Implement a reusable muscle map renderer with stable anatomical region identifiers, front/back base artwork and separately controllable masks or vector paths. Use bundled, properly licensed or original assets, not a network image dependency. Highlight primary muscles with the stronger accent and secondary muscles with a distinct subdued accent if reliable secondary-muscle data exists. Add accessible text labels; color alone must not carry meaning. Derive targets from planned exercises and existing muscle metadata. For workouts with no exercises, use explicitly configured target groups or a reliable mapping of known workout titles; for ambiguous custom names, show a neutral model rather than guessing. Allow manual target configuration if needed. Never infer exercise completion from targets.

Validate the user's six-day split: Back and Hamstrings; Chest and Shoulders; Back and Biceps; Shoulders and Triceps; Quads and Hamstrings; Arms and Calves. For back and biceps, show the back from the rear and biceps on the anterior upper arm from the front. Do not reproduce the concept art's incorrect posterior biceps highlights. For legs, distinguish anterior quadriceps from posterior hamstrings and calf regions. Do not highlight unrelated muscle groups. Test all supported muscle regions and custom workouts.

## 2. Refine dashboard spacing
See annotated screenshot 02. The Daily/Edit controls in the upper-right header and the widgets/page indicators/navigation dock at the bottom feel crowded. Preserve the personalized title, date, four default dashboard pages, customizable two-column/four-row grid, supported widget sizes, horizontal swipe navigation and fixed five-item dock. No vertical dashboard scrolling under normal supported text sizes.

Make the header controls deliberate: vertically align the date and page label and give Edit sufficient separation from the title and first card. Give the page indicator its own reserved layout band with comfortable clearance above and below, separate from the bottom cards and dock. Suggested starting values: 8–12 pt between header and first widget; 8–12 pt between bottom widgets and indicator band; 8–12 pt between indicator band and dock, adjusted to actual available safe-area height. Compute the grid from the remaining space; avoid hard-coded device coordinates, duplicate safe-area insets or overlay collisions. Preserve substantial widget coverage and normal internal margins; do not revert to the old narrow dashboard. Support long names, editing controls and different page content. Respect accessibility text sizes; use an accessible fallback if necessary rather than clipping.

## 3. Redesign internal pages as a coherent fitness product
The current Sleep & Check-ins screenshot demonstrates the issue: generic grouped white form rows, disconnected decorative cards, weak hierarchy, and a date row obscured by the navigation header. Replace the generic settings-style structure with purpose-built themed layouts, not just new icons inserted into existing Form sections. Settings itself may remain a conventional system-style screen.

### Training
Use the approved workout detail mockup as the visual direction. Provide a realistic muscle illustration, workout name and cycle position, compact exercise/set/duration summary, target muscle labels, and designed exercise rows with planned sets/reps and previous performance where available. Use small realistic exercise thumbnails only where suitable assets exist. Keep Start Workout and Set as Next Workout accessible; preserve manual cycle selection, workout editing, rest timers, supersets, active logging, Apple Watch and Live Activities if already implemented. Prioritize logging speed; no redundant overview cards or invented exercise details.

### Food
Use the approved food log mockup as the reference: prominent calorie ring, macro bars, clear Add Food/Scan/Recent/My Foods actions, designed meal cards, hydration controls and nutrition trends as appropriate. Retain user-defined meal names/counts, date navigation, barcode scanning, manual entry, personal foods, copy/edit workflows and goals. Do not force Breakfast/Lunch/Dinner or generic food photos; use actual food imagery if reliable and neutral icons otherwise. Trend data must be real; missing data should have useful empty states. Avoid duplicating dashboard analytics if it obstructs logging.

### Sleep & Check-ins
Apply the same restrained design language. Place date and daily summary below a properly safe-area-aware header, with a sleep duration/goal graphic based on real data. Use a distinct overnight/nap selector, visually grouped time inputs, a simple quality selector, and a clear primary Save action. Place weight and supplements in separate purpose-built cards with appropriate icons, completion state and quick actions. Preserve manual entry, optional duration override, overnight versus nap semantics, local date handling and HealthKit permissions/deduplication. Do not invent sleep stages, recovery scores or historical results. Remove redundant explanatory blocks and keep important help text near relevant controls.

### History and other widget destinations
Apply the same system to all user-facing destinations, including history, trends, adherence, PRs, workout calendar, meal details, food logging and check-ins. Use charts, summary cards, relevant metrics, consistent navigation and clear primary actions. Empty states should be specific and actionable. Internal pages may scroll naturally; the dashboard should remain paged. Keep Settings conventional, but ensure its links open the current redesigned destinations.

## 4. Increase color contrast without making the app cartoonish
The current light theme is too washed out: pale blue actions and indicators blend into glass surfaces. Strengthen blues, purples and other semantic accents selectively. Use richer blue for primary actions and training, mint/green for protein or nutrition, blue for carbohydrates/hydration, purple for fat or sleep, and restrained gold for achievements where appropriate. Preserve established semantic mappings where already used; do not change meaning arbitrarily between screens. Use dark navy text on pale backgrounds, stronger secondary text, distinct selected/unselected states, visible chart tracks and readable progress fills. In light themes, use deeper shades for text and controls; in dark themes, use brighter readable equivalents. Apply the selected theme to all screens, including sheets and gallery previews. Avoid blanket saturation increases and exaggerated gradients. Aim for WCAG AA contrast (4.5:1 normal text, 3:1 large text and essential UI boundaries where applicable) against actual composited surfaces. Retain the approved sharp wallpaper designs and use subtle glass rather than heavy blur or shadows.

## 5. Unify widget editing entry points
Home > Edit > Add already opens the updated gallery. Settings still routes to the legacy Pages & Layout management view (screenshot 04). Inspect all navigation paths, sheet presenters and legacy views. Route Settings widget customization to the same shared modern gallery/editor used from Home, with identical components, state and persistence. Keep page management (rename/add/remove/reorder pages, smart tidy and undo where currently supported) available through a coherent modern editor; do not silently delete these features. Separate page-level management from adding widgets. Do not reintroduce redundant installed-widget deletion lists; removal belongs to the red minus controls in home editing mode. Preserve placement validation, supported size previews, drag/reorder, resize and existing layouts. Ensure changes from either entry point immediately appear on the dashboard and survive relaunch. Verify settings links open the intended destination rather than a stale duplicate view.

## 6. Acceptance and delivery
- Finish and checkpoint the previous work; avoid duplicating already completed changes.
- Inspect current source before editing; identify actual root causes rather than assuming them.
- Verify all four dashboard pages on iPhone 16 and supported sizes: header spacing, indicator clearance, dock and widget fitting, normal/long names and edit mode.
- Verify correct front/rear muscle mapping for the six-day split, unknown workouts and empty plans.
- Verify internal pages in light, dark and other existing themes, including populated and empty states, keyboard handling, scrolling and safe areas.
- Verify all logging and navigation actions, real data, manual next-workout selection, and existing integrations remain functional.
- Compare Settings and Home widget editing entry points; test add/remove/resize/reorder, page operations and persistence.
- Run relevant existing unit/UI tests and Xcode build checks. Add regression tests where feasible. Inspect simulator screenshots if available. Report physical-device checks that cannot be performed.
- Preserve existing user data, onboarding status, goals, workouts, nutrition records, preferences, themes, authentication and sync. Do not introduce fabricated data or new paid dependencies without approval.
- Commit the completed refinement as a separate Git checkpoint and push to the existing branch if available and authorized. Do not force-push. Report changes, files/components touched, tests and results, screenshots, asset licensing/source, outstanding blockers, and any unverified behavior. Do not claim completion of tests or integrations that were not run.
