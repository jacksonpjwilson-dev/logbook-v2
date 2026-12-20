# Logbook — Logging reliability, usability, exercise catalog and theme collection
## Development handoff · December 20, 2026

### Execution and scope

Finish the current and previously queued Logbook work before this phase. Inspect the working tree and existing code, preserve in-progress changes, and checkpoint prior work. Implement in the existing native app and reconcile overlapping requirements. Do not recreate Logbook, reset user data, or undo previously approved designs, functionality, imports, settings, themes, authentication, sync, integrations, dashboard layouts, shared widgets, daily check-in, workout cycle, calendar, Lock Screen widgets, or audio coexistence.

Prioritize data correctness first, then UI and catalog, then artwork and theme gallery. Use separate checkpoints so progress is preserved if usage or simulator availability interrupts the task. Continue independent work where practical; honestly document outstanding blockers. Do not claim completion on compile alone.

## A. Food logging and meal deletion (critical)

Reference: References/04_Current_Food_Page.png. The current UI explicitly says food from removed meals still contributes to totals because removing a meal hides the slot. This is not the desired behavior when deleting that day's logged meal.

1. Every logged food entry must expose an obvious Edit Quantity and Delete action (e.g. swipe-to-delete with a visible contextual menu fallback). A delete must affect the selected entry ID and selected local date, not every instance of a food. Handle duplicates, recipes, mixed meal slots, individual units and grams.
2. When a user deletes a meal from a particular day's diary, show a clear confirmation if it contains logged items, then remove that meal's associated logged entries from that date and recalculate its calories, protein, carbs and fat immediately. Do not silently hide the meal while retaining counted food. Keep saved food definitions, recipes, unrelated meals and all other dates intact.
3. Separate editing/removing a recurring meal template or layout slot from deleting that day's actual entries. Make the consequences explicit. Never silently cascade template changes across historical days. If a template is removed, keep any historical entries accessible in their original daily record, with a sensible historical label.
4. Existing orphaned entries under "Logged food from removed meals" must be visibly manageable: edit, delete or reassign them to an available meal. Do not automatically erase existing orphans during migration. Use an explicit user action. Prevent new unintended orphans.
5. Offer undo for reversible deletion; ensure it restores correct records and totals without duplicates. Handle persistence, sync conflicts, and any supported Health integration safely without deleting unrelated third-party records.
6. After add/edit/delete/reassignment, invalidate or recompute all relevant totals, widgets, charts, meal summaries, tracking status, historical journal, streaks and calendar. Use one shared source of truth rather than subtracting from multiple cached counters. Refresh external widgets when appropriate.
7. Add regression tests for single-entry deletion; deleting one of two duplicate entries; meal with multiple foods; empty meal; deleting a historical meal without changing today; mixed-unit quantities; legacy orphan handling; undo; persistence/relaunch; and sync where applicable. For the pictured 195 kcal entry, removing exactly that entry must reduce the applicable day's total by 195 kcal and its actual recorded macro amounts, not change any other record.

## B. Food page — preserve top, redesign bottom only

The user likes the existing upper Food page: keep its current layout, daily calorie and macro summary, meal arrangement, logging interface, useful graphics, primary actions and spacing. Do not redesign it. Only add the necessary deletion/edit controls from A.

Replace the lower area in the reference screenshot with purposeful compact cards rather than unstyled words or sentences against the wallpaper:
- Water and hydration: current intake/goal, meaningful progress graphic, obvious quick-add and custom amount actions. Use real values and an actionable empty/untargeted state.
- Nutrition history: compact meaningful seven-day calorie trend, clear date/units and target only if configured, one obvious action to open full history. No synthetic data. Do not duplicate the chart if an equivalent meaningful one is already visible nearby.
- Food library: clear dedicated button/card opening the complete library (C).
- Recipes and useful existing nutrition tools: distinct recognizable buttons or cards. Keep rarely used settings, goal configuration, data management etc. in Settings or a small secondary menu. Consolidate duplicate paths, preserve all real features.
- Keep the lower section compact, readable, theme-native, visually consistent and navigable. A card must not suggest irrelevant actions or be a generic list with rounded rectangles. Do not add decorative text to fill space.

## C. Complete food library

Create or improve a first-class Food Library destination, not merely Recent Foods.
- Search across all saved foods immediately; expose two clearly labeled sections or tabs: **Per gram / weight** and **Whole item / serving**. Alphabetical A–Z ordering within each, including sensible case-insensitive sorting and a useful empty/search state. Include all saved definitions, custom foods and existing library data; preserve liquid/volume definitions in a suitable clearly labeled unit grouping, rather than pretending mL equals g. Respect entries that support more than one unit without duplicating records.
- Rows show name, reference unit/quantity (e.g. per 100 g or per serving), calories and P/C/F for the same reference amount, with clear edit and quick-add controls. Provide an obvious Create Food action and access to existing scanning/search integrations.
- Quick add always opens the shared custom quantity entry sheet, suggests last quantity without saving it, allows arbitrary valid decimal quantity and unit, shows live calculated macros, and only records on confirmation. Preserve the food definition and meal/date selection.
- Editing a food definition must not retroactively mutate historical food log snapshots unless an existing explicit user-approved workflow does so. Distinguish delete/archive a library definition from delete a logged entry.
- Use existing persistence and unit metadata, and verify alphabetical ordering, unit filters, search, duplicate prevention, historical accuracy and cancellation.

## D. Training and Sleep pages — lower sections only

Apply the same lower-section redesign to Training and Sleep. Keep upper page layouts and primary workflows that are already approved; targeted fixes below are allowed. Inspect the actual lower sections and distinguish daily actions, meaningful summaries/history, management, and niche settings.

- Training: replace bare text links with identifiable purpose-built buttons/cards for relevant training history, exercise library, program management and useful reports. Keep starting/resuming a workout and viewing the current plan prominent. Program configuration should be secondary.
- Sleep: replace plain text controls at the bottom with clearly actionable cards for sleep history and relevant trends or management; use a useful duration/goal chart if it adds information. Keep the existing upper sleep experience, manual entry and Apple Health workflows. Move niche sleep preferences into Settings, not a long form at the bottom.
- For both, preserve real routes and functionality; do not create duplicate pages or display irrelevant settings in large cards. Keep buttons and information visually distinct, even with busy wallpapers. Use theme-matched neutral surfaces with semantic accents. Avoid resetting the current upper-page designs.

## E. Audit graphs across the app

Remove the Training Trends per-day completed workouts graph over 7/30/etc. days (typically 0 or 1 each day), because the calendar already communicates completed dates. Preserve the calendar, training history and records. Audit dashboard and all internal charts for redundancy, unclear axes, weak information value, empty filler or incorrect data.

Prefer genuinely informative measures where records support them:
- Workouts per week (aggregated counts) rather than binary daily spikes, only where useful.
- Training volume over time, with consistent unit and exercise-specific comparison when appropriate.
- Selected-exercise performance progression: comparable recorded weights, reps, or clearly labeled estimated 1RM using existing definitions.
- Sets per muscle group by week, with documented treatment of compound movements to avoid misleading double counts.
- Sleep duration trends, nutrition trends, weight trends only where they add information.
These are candidate replacements, not a mandate to add every graph everywhere. Remove redundant/unhelpful ones rather than replacing each with another. Verify actual stored data, proper time aggregation, meaningful labels, no misleading zero vs missing values, and no fabricated values or charts. Keep shared chart interaction and existing history access. Report specifically which charts were removed, retained, consolidated or replaced and why.

## F. Workout plan editing

Add clear removal, replacement and reordering of exercises from a workout plan. Use existing editing/versioning logic. Every exercise row should expose accessible action(s), even if swipe is unavailable.
- Removing a planned exercise affects future plan version only; not the shared exercise catalog, historical completed sessions, or unrelated plans. Reordering/replacement preserves intended sets, reps and rest settings where compatible; do not silently discard logged work.
- Planned exercise/set counts and displayed target-muscle state update immediately. Support undo or a safe confirmation where destructive.
- Handle active sessions separately: preserve already logged sets; require clear confirmation if removing an exercise with logged data. Do not destroy history or change training-cycle pointer because a plan is edited.
- If there are zero exercises, show an actionable Add Exercises empty state. Do not present a misleading Start Workout button for an empty plan: disable with concise reason or support a genuinely intentional existing freeform session flow. No phantom completed workouts.

## G. Large exercise library with actual demonstration images

Expand the native exercise catalog substantially: target 300–500 distinct, practical exercises, with a quality gate rather than padding the count through synonyms. Group and browse by primary muscle group (chest, shoulders, upper back/lats, traps, biceps, triceps, forearms, quads, hamstrings, glutes, calves, core, etc.) and equipment (barbell, dumbbell, cable, machine, kettlebell, bodyweight, bands, other). Support search by aliases and clear filters. Exercise library must be reachable from the Training page and add/replace exercise flows.

Each individual catalog item must have:
- Stable ID, proper exercise name and aliases, equipment, primary/secondary muscle metadata and appropriate exercise parameters.
- A clear accurate demonstration image of that actual exercise and equipment, ideally showing recognizable movement position(s). Consistent framing, readable at thumbnail size and larger in detail. Avoid stock images unrelated to the motion, inaccurate anatomy, unlicensed scraping, duplicate thumbnails falsely labeled as different lifts, or generic placeholder figures.
- Brief practical technique description, existing personal history if available, Add to Workout / Replace action as appropriate.
Use original or properly licensed imagery/catalog data. Document provenance and usage rights. No paid dependency without approval. Efficient local assets or properly cached lawful media; avoid huge app size or slow scrolling. Permit custom exercises and preserve existing records/IDs. Merge aliases and prevent duplicate seeded entries. Do not overwrite personal exercise definitions.
If accurate images for all exercises cannot be delivered using available tools/licensed data, explicitly report actual coverage, missing items and blocker; do not claim all exercises have images or substitute misleading assets. Prioritize accurate data and imagery over sheer count.

## H. Fix anatomical muscle highlighting

Reference: References/05_Current_Workout_Page.png. Chest and Shoulders is explicitly configured and has zero exercises, but both body figures are entirely grey. Fix the actual rendering/data binding bug, not just the styling.

- When explicit workout targets exist, use them immediately even if the plan has zero exercises. If explicit targets are absent, derive from reliable exercise muscle metadata. For ambiguity, allow manual configuration rather than guessing from title. Define explicit vs derived precedence consistently; allow user override.
- Render accurately aligned region masks on front and rear anatomical base models. Chest (pectorals) front; anterior/lateral deltoids front/side, posterior deltoids rear if targeted; lat/back posterior; biceps anterior; triceps posterior; quadriceps anterior; hamstrings and calves posterior as appropriate. Do not highlight unrelated regions.
- For broad target groups, use consistent documented mapping and accessible text labels. Give primary/secondary region distinctions only where metadata supports them.
- Verify highlights across workout detail, next workout widget, Training screen, selected next session, and active workout as applicable. Update immediately on changes, persist configuration, work across themes, scale and retain legibility.
- Test the six-day split and the exact Chest and Shoulders empty-plan case. Use sufficient contrast so highlights are clearly visible, not just a barely visible tint. Maintain approved realistic anatomical model; do not replace with generic person emoji or use inaccurate mockup anatomy.

## I. Application-wide interactive-control clarity

Audit all user-facing screens for controls that look like inert plain words and static information that looks like a clickable row. The workout screenshot is a direct example: "Chest · Shoulders" and "Configure targets" look identical but only the latter is interactive.

- Replace ambiguous action text with obvious buttons, icon-plus-label controls or clearly indicated navigation rows (chevron). Use consistent native touch-target sizing, accessibility labels, contrast and pressed/disabled states. Distinguish status chips from actions.
- Present targets as noninteractive labeled chips/summary and an obvious "Edit targets" action with edit icon. Keep target configuration discovery easy.
- Make Rename Workout clearly actionable, preferably in an appropriate editing context. Keep primary Start Workout action distinct; remove unnecessary double-container around a single button. Ensure unmatched view widths are intentionally aligned and no text clipping.
- Apply to similar links at Food, Sleep, Training, workout details, history, galleries and elsewhere; preserve existing routes, contextual actions and Settings functionality. Do not turn every static label into an inert fake button. Use appropriate accessible interactive controls rather than marketing cards.
- Avoid duplicating actions already available via plus/Edit. Prioritize one obvious primary action, secondary actions where useful, and niche configuration in Settings. Do not redesign upper screens wholesale.

## J. Theme cleanup and organization

Remove exactly these old selectable themes: Soft Pastel, Mountain Dawn, Coastal Minimal, Teal and Coral. Resolve actual existing theme IDs/names; do not delete unrelated themes with similar names. Migrate users currently selecting removed themes to Default only; preserve all other settings and dashboard layouts. No data reset.

Group themes in Settings, including onboarding theme selector where relevant, with consistent high-quality preview tiles and an easily visible selected state:
1. **Essentials** — default, modern clean, glass, other neutral/basic graphic themes.
2. **Scenic & Cinematic** — photo/image-based wallpapers and distinctive scenes (e.g. Sunset Vibes, Aurora, Apex, Event Horizon).
3. **Materials & Textures** — material-driven wallpapers (e.g. Imperial, Cybernetic, Obsidian Flame, Glacier, Holographic).
4. **Performance** — fitness-specific designs, including new Performance selection and Sculpted collection below. Optional subsections "Performance Originals" and "Sculpted" inside Performance are appropriate; avoid more navigation layers.
Classify every retained theme once based on its actual design. Keep existing IDs and selection. Do not remove previously approved cinematic themes. Ensure whole preview bounds are tappable and the correct theme persists. Use live or real simulator previews of actual wallpaper/material combinations rather than unrelated thumbnails. Use straightforward category sections; support scrolling and accessibility.

## K. Exactly 14 new approved themes and mandatory visual references

Read the reference sheets at original resolution before creating assets or editing theme code. Only the items listed here are approved. Other phones visible on reference sheets are NOT new implementation targets.

### Reference 01 — Performance Originals, 5 selected (numbers 1, 3, 7, 8, 9)
File: References/01_Performance_Original.png (2 rows of 5; read left to right).

| Name | Position | Visual target |
| --- | --- | --- |
| Ironworks | Top row, column 1 | Forged, worn dark steel and black powder-coated materials, fine red diagonal athletic accents; neutral graphite cards. |
| Blueprint | Top row, column 3 | Deep navy drafting grid, subtle technical anatomical line illustration, sky-blue instrumentation; clean translucent navy cards. |
| Olympian | Bottom row, column 2 | Pale white marble, fine champagne metallic detailing, light satin surfaces; premium athletic-club style. |
| Pulse | Bottom row, column 3 | Near-black graphite, restrained teal biometric pulse-line motif, neutral smoked surfaces (decorative waveform must not imply a real measured heart rate). |
| Titan | Bottom row, column 4 | Dark graphite/gunmetal concentric machined plates and steel-blue accents; sophisticated neutral metal/glass. |

Do not add Velocity, Studio Pro, Afterburn, Endurance or Varsity from this sheet.

### Reference 02 — Sandstorm
File: References/02_Studio_Sandstorm.png (2 rows of 3). **Bottom row, middle (column 2)** is the selected theme. Warm terracotta, layered sculpted cream and stone/clay curves, restrained embossed weight plate corner motif and neutral warm glass. Do not add the other five concepts on this sheet.

### Reference 03 — Sculpted Collection (all 8)
File: References/03_Sculpted_Collection.png (2 rows of 4).

| Name | Position | Visual target |
| --- | --- | --- |
| Dune | Top row, column 1 | Sand/caramel/cream sweeping layered contours, understated engraved dumbbell. |
| Ember Clay | Top row, column 2 | Burnt terracotta, angular clay layers, dusty peach and subtle plate relief. |
| Olive Stone | Top row, column 3 | Muted olive/sage intersecting limestone-cream curves, small etched kettlebell. |
| Cocoa | Top row, column 4 | Rich cocoa, mocha, oat-cream rounded panels and subtle barbell motif. |
| Glacial Drift | Bottom row, column 1 | Icy dusty blue, cream and slate flowing frosted contours with plate detail. |
| Indigo Veil | Bottom row, column 2 | Muted indigo/lavender/pale grey sculpted matte bands, understated dumbbell. |
| Copper Coast | Bottom row, column 3 | Tawny copper, sea-grey teal and chalk cream intersecting asymmetrical curves, kettlebell detail. |
| Basalt | Bottom row, column 4 | Charcoal, mist grey and taupe layered matte stone, debossed plate detail. |

Use these exact approved names unless a duplicate identifier already exists, in which case resolve conflict without renaming unrelated themes. The rejected photographic equipment collection and other exploratory concept sheets are not approved for implementation here.

### Production art and material quality (mandatory)
- The reference screenshots establish the actual desired composition, texture, colour, material, depth, corner artwork and overall feel, NOT a replacement dashboard. Use original Logbook components, exact existing data, current functional semantic colours and native controls. Do not adopt images' sample data, simplified workout anatomy, dummy labels, alternate layouts or flat monochrome progress.
- Create 14 separate original, high-quality full-bleed portrait wallpapers, no phone/UI/screen frames, text, mock numbers, watermarks or baked widget graphics. Source native-resolution artwork ideally 1440 x 3200 or larger; crisp at actual iPhone display scale. Avoid upscaling crops of the concept sheets, JPEG artifacts, fuzzy edges, or using reference phone screenshots as wallpaper. Use clean vector/procedural geometries plus high-quality fine texture where appropriate. Do not merely swap colours on a generic gradient.
- The Sandstorm/Sculpted aesthetic is intentional large layered sculptural shapes, tactile matte fine grain, natural shadows/depth, sophisticated strong composition and small original fitness artwork near a corner, not giant gym equipment photography, overdesigned glossy AI effects, or a flat boring solid colour. Match reference positions and atmosphere while protecting the date/title and readability. No required animation. Keep static, efficient artwork for this phase.
- Use art tools where available to create references-matching imagery, or an equivalent original asset workflow. Document provenance, file dimensions, optimization and source. If high-quality assets cannot be produced, report the blocker; no generic low-resolution substitutions and no false completion.
- Store local assets in the existing theme architecture, with stable IDs and appropriate tokens: wallpaper, widget material, opacity, border, highlights, typography, shadows, control/selection and semantic accents. Keep theme-specific surfaces consistent across dashboard, page selector, dock, in-app pages, sheets, gallery and previews. Avoid category-colored widget backgrounds. Adapt functional colours against actual composited surfaces: nutrition green, training blue, sleep purple, hydration cyan, weight teal, achievement gold, green completed states; retain distinct macro colors and accessible labels. Accent colours can harmonize with the theme but not erase data meaning.
- Ensure all visuals fit iPhones edge-to-edge without cropping focal artwork inappropriately, stretching or hard borders; preserve crisp texture and contrast, use artwork plus neutral cards with enough opacity for reading. Respect Dynamic Type, Reduce Motion and contrast.
- **Do not change the dashboard geometry or layout.** Preserve current widgets/positions, all content, widget customization, four default pages/custom pages, personalized title, current navigation architecture, both existing nutrition visualization styles, calendar styling, dynamic workout states and accurate muscle map. Keep all other app screens' approved hierarchy and data.

## L. Acceptance and delivery

1. Run targeted data regression tests for Food/meal deletion, orphan correction, units, archive behavior, workout versioning, muscle target mapping, exercise catalog search/filtering and history preservation.
2. Verify actual Food, Training and Sleep lower-region screens match theme and contain clear working controls; compare before/after with current screenshot references. Confirm upper layouts preserved. Demonstrate target editing and empty-plan add/delete exercise workflow. Audit graph changes and button clarity.
3. Verify all four removed themes are unavailable and migration is safe. Every retained and new theme is correctly grouped and selectable, previews accurately reflect actual UI, selection persists, gallery hit targets align.
4. Capture actual simulator screenshots of the Daily dashboard with representative test-fixture data for all 14 new themes, using a consistent iPhone size (iPhone 16 preferred). Compare each side-by-side with the exact approved reference position. Review artwork subject, composition, texture, material appearance, contrast, crispness, readability and subtle fitness motif. Iterate significant differences; passing build/tests does not satisfy visual QA. Test a second supported iPhone size and representative internal pages with light/dark themes. Verify no clipping or unwanted scrolling and no regression of widget behaviors.
5. Save a labelled post-implementation contact sheet of real simulator captures and a before/after QA report. Do not use generated mockup images as evidence of actual app implementation. List any unverified or mismatched themes, missing asset/image coverage, and physical-device limitations. Do not mark visual checks passed unless inspected.
6. Run practical targeted tests/build checks and preserve completed results; investigate stalled simulator processes rather than indefinitely waiting or constantly restarting full suites.
7. Commit in logical checkpoints, push to existing branch if available and authorized, no force push. Report changed files/components, exact exercise count and image coverage, chart audit decisions, bug root causes, tests, visual QA, any outstanding blockers and work needed.

The goal is a trustworthy logging experience, polished and unambiguous interface, a comprehensive usable exercise catalog, and visually faithful high-quality new themes without sacrificing the current app or user data.
