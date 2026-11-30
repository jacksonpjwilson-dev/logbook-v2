# Logbook — Phase 2: Visual Refinement, Personalization and Usability

Continue development of the existing Logbook application. The previous update significantly improved dashboard sizing and screen utilization. This phase should refine the internal widget layouts, improve onboarding, simplify customization and extend Logbook's visual identity throughout the application.

Use the six attached screenshots as references for the current implementation and its shortcomings.

Preserve all existing functionality, user data, integrations, themes, authentication, synchronization and approved application architecture.

## 1. Comprehensive widget content redesign

The widget containers now occupy the correct amount of screen space. However, their internal content remains undersized and leaves excessive unused space.

Do not resolve this by shrinking the widget containers.

Instead, redesign the internal content of every widget across all four dashboard pages and the widget library.

### General requirements

- Increase typography sizes where appropriate.
- Increase the size of graphs, charts, icons and meaningful statistics.
- Reorient content where necessary to better utilize the available dimensions.
- Reduce excessive internal Spacer-driven gaps.
- Maintain consistent internal padding and visual hierarchy.
- Preserve normal breathing room and avoid overcrowding.
- Avoid repeating information merely to fill space.
- Make every widget appear intentionally designed for its supported size.
- Create meaningful layouts for both populated and empty states.
- Ensure interactive elements have accessible tap targets.

Maintain the existing 2-column, 4-row widget grid, supported widget sizes, four horizontally swipeable pages and fixed navigation dock. The dashboard must remain free of vertical scrolling.

### Daily page

**Calories & Macros Remaining**

Redesign the large widget with a vertical information hierarchy:

- Widget heading at the top.
- Large circular calorie progress indicator centered horizontally.
- Remaining calories displayed prominently inside the circle.
- Consumed calories and daily target beneath the circle.
- Three full-width horizontal progress bars underneath for protein, carbohydrates and fat.
- Distinct semantic colours for the three macronutrients.
- Clear consumed, target and remaining values without unnecessary repetition.
- View Food action at the bottom.

**Next Workout**

Increase title prominence, improve training information hierarchy and utilize the available space with meaningful content such as exercise previews, muscle group graphics, planned sets, estimated duration and previous completion information when available.

Preserve Start Workout and View Workout actions.

**Habits Streak**

Increase the streak counter size and distribute habit checklist rows evenly through the widget.

**Daily Check-in**

Use larger health metrics and clearly distinguish sleep, weight and supplement completion.

### Training page

**Workout Split**

Expand the workout tiles to better utilize the widget height. Improve typography, selected workout highlighting and visual hierarchy.

Support different workout split lengths without compromising the layout.

**Workout Calendar**

Increase calendar row heights, date typography and activity indicators. The calendar should occupy most of the available widget content area instead of being concentrated in a small central region.

Preserve month navigation and date interactions.

### Food page

**Nutrition Trends**

Increase the chart area substantially. Include readable axes, date labels, daily targets and selected metric information.

Ensure switching between Calories, Protein, Carbs and Fats updates the chart, units, averages and labels correctly.

Provide a meaningful empty state when insufficient data is available. Do not fabricate chart data.

Improve the hydration section with larger progress information and clear quick-add controls.

**Today's Meals**

Increase meal row sizes, improve spacing and add meaningful calorie and protein summaries.

**Nutrition Streak**

Use a larger streak counter and expand the weekly progress indicators across the available width.

**Easy Next**

Improve the contextual recommendation layout, typography and action button prominence.

### Progress & History page

**30-Day Progress**

Use the available chart area effectively. Improve metric controls, chart presentation and empty states.

Empty-state messaging must relate to the currently selected metric.

**Monthly Activity**

Substantially enlarge the calendar heatmap, which currently occupies a small portion of the medium widget.

Increase cell sizes, date readability and activity indicators while preserving calendar navigation and history interactions.

**PRs This Month**

Increase the primary count and provide meaningful recent personal records when available.

**Nutrition Adherence**

Increase the progress ring size and improve the arrangement of adherence statistics and supporting text.

### Shared widget architecture

All themes must continue to use the same underlying widget layouts, functionality and data sources.

Adapt layouts to small, medium and large widget sizes where supported. Do not reintroduce legacy theme-specific widget implementations.

## 2. High-resolution theme wallpapers

Existing wallpapers, particularly abstract designs with curved lines, appear fuzzy and low-resolution.

Inspect the original image assets and the rendering pipeline to identify the cause.

- Replace low-resolution assets with high-resolution equivalents that preserve the approved visual designs.
- Target approximately 1440 × 3200 pixels or higher for portrait raster wallpapers where practical.
- Prefer vector or procedural rendering for suitable abstract designs.
- Avoid enlarging thumbnails as full-screen backgrounds.
- Preserve sharp edges, smooth gradients and fine details.
- Avoid unnecessary image compression and repeated rasterization.
- Ensure wallpapers fill the display without stretching or visible boundaries.
- Keep background wallpapers sharp while allowing widget materials to apply their own glass effects.

Do not replace the approved themes with unrelated wallpaper designs.

## 3. Redesign onboarding

The current onboarding process is too form-heavy, visually uninteresting and difficult to navigate.

Create a premium, engaging onboarding experience that feels like a personalized fitness application.

### Visual direction

- Introduce relevant illustrations, charts, fitness graphics and subtle animations.
- Use large, readable headings.
- Keep each stage focused on a single subject or closely related group of inputs.
- Use visual selection cards rather than excessive ordinary buttons.
- Provide live previews of calorie targets, macronutrients and other settings where appropriate.
- Respect the selected or default Logbook theme.

### Navigation

- Include a consistent progress indicator.
- Provide clear backward navigation.
- Position the primary Continue button consistently at the bottom.
- Make Continue a prominent, solid, contrasting button that cannot be confused with selection controls.
- Keep secondary actions, such as Skip, visually subordinate.
- Reduce redundant taps and confirmation screens.
- Automatically enable progression when required information is valid.
- Preserve onboarding progress if interrupted.

Collect the user's first name during account or profile setup.

Preserve genuine authentication and existing data persistence. Do not force users who have completed onboarding to repeat the process.

Provide access to onboarding or profile setup through Settings.

## 4. Manually select the next workout

Implement the ability to select any workout in the current training split as the next workout without starting a session.

This is particularly important when a user joins Logbook midway through an existing training cycle.

### Workout Split widget interaction

Tapping an individual workout should provide appropriate actions:

- View Workout
- Set as Next Workout
- Start Workout

The currently selected next workout must have a clear visual indicator.

Allow the next workout to be selected during onboarding or later from the Training section.

### Cycle logic

Setting a workout as next must:

- Update the current training-cycle pointer.
- Immediately update the Next Workout dashboard widget.
- Update the Workout Split widget's highlighting.
- Persist across application restarts.
- Preserve the original program order.
- Allow subsequent completed workouts to advance the cycle normally.

Setting a workout as next must not:

- Start an active workout session.
- Record a completed workout.
- Generate false historical records.
- Affect personal records or training volume.
- Mark skipped workouts as completed.
- Rearrange the actual training split.

Handle program edits, deleted workouts and program changes safely.

## 5. Simplify home-screen editing and widget gallery

Replace the current Add Widget management experience with a native-feeling, Apple-inspired widget gallery.

### Home editing mode

Preserve:

- Red minus controls for removing widgets.
- Drag-and-drop rearrangement.
- Widget resizing.
- Horizontal dashboard pages.
- Done button for exiting editing mode.

Provide a clear plus button for adding widgets.

### Widget gallery

Tapping the plus button should open a dedicated, visually polished gallery containing available widgets.

Include:

- A searchable widget collection.
- Widget names and short descriptions.
- Large live or representative visual previews.
- Horizontally swipeable previews for supported widget sizes.
- Clear size indicators.
- A prominent Add Widget button.
- Placement validation for the currently selected dashboard page.

The gallery must use the actual shared widget components or faithful previews rather than outdated mock widget layouts.

Handle insufficient space gracefully without overwriting or silently removing existing widgets.

Remove redundant management screens whose primary purpose is deleting widgets that can already be removed directly in home editing mode.

## 6. Personalized dashboard title

Change the dashboard title from Logbook to the user's first name followed by Logbook.

Example: Jackson's Logbook.

Requirements:

- Use the first name stored in the user's profile.
- Update automatically when the profile name changes.
- Fall back to Logbook if no valid first name exists.
- Handle longer names gracefully.
- Apply the personalized title consistently across all four dashboard pages.
- Preserve the date, current page designation and Edit button.
- Reposition the current page designation if necessary to accommodate the longer title.
- Do not introduce clipping, excessive font shrinking or unnecessary header height.

## 7. Extend visual identity to internal application pages

The current dashboard has an established visual identity, but many internal pages resemble generic iOS Settings screens.

Redesign the visual presentation of user-facing pages throughout the application, including pages opened through widgets.

The Settings section is the exception and may retain the conventional iOS grouped-list appearance.

### Training

- Introduce designed workout cards instead of generic grouped lists.
- Use tasteful muscle group illustrations or graphics.
- Improve workout titles, exercise summaries and planned set information.
- Make active training sessions visually engaging while retaining efficient logging.
- Preserve previous performance values, rest timers, supersets and all workout controls.

### Food

- Introduce visually distinct meal sections.
- Display calorie and macronutrient summaries prominently.
- Improve the presentation of food search, recent foods, meal logging and nutritional information.
- Retain efficient manual entry, barcode scanning and editing workflows.

### Progress & History

- Use designed chart cards and activity summaries.
- Improve personal record and achievement presentation.
- Maintain clear historical navigation and filtering.

### Sleep and Health

- Introduce appropriate sleep graphics, timelines, check-in cards and health summaries.
- Maintain efficient entry of sleep, weight and supplement data.

### Design system

Extend the existing theme architecture throughout these pages.

Use consistent:

- Typography
- Glass materials
- Backgrounds
- Corner radii
- Spacing
- Navigation treatments
- Iconography
- Semantic accent colours

Suggested semantic accents:

- Training: blue
- Nutrition: green or mint
- Achievements: restrained gold
- Sleep: lavender
- Hydration: cyan

Adapt these colours to each theme and maintain accessibility and readability.

Avoid excessive neon effects, unnecessary decorations, overly complex layouts and generic placeholder graphics.

Do not compromise logging speed or practical functionality for aesthetic purposes.

## 8. Verification and completion

Before considering this phase complete:

- Review every dashboard widget at its supported sizes.
- Test populated and empty states.
- Verify every dashboard page fits on an iPhone 16 without vertical scrolling.
- Verify all existing themes use the updated components.
- Inspect wallpaper sharpness on physical-device-equivalent display configurations.
- Test onboarding from a fresh installation.
- Verify existing users retain their data and completed onboarding status.
- Test manual workout-cycle selection and subsequent workout completion.
- Verify the widget gallery, placement, removal and customization workflows.
- Test personalized titles with short, long and missing first names.
- Review all redesigned internal pages for theme consistency and readability.
- Run relevant automated tests and Apple build checks.

Preserve all existing data and functionality. Do not reset user preferences, remove approved features or replace the application architecture to accomplish these changes.

Commit and push the completed changes to GitHub.

Provide a completion report describing the implementation, test results, screenshots or previews of the redesigned screens where available, any remaining blockers and any functionality requiring physical-device verification.