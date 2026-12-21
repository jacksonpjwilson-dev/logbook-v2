# Logbook — Workout Interface and Training Usability Refinements

Complete any current and previously queued development tasks before beginning these changes. Preserve existing user data, workout programs, exercise history, themes, integrations and previously approved improvements.

## 1. Redesign collapsed exercise cards

The current exercise cards are unnecessarily large and display too much secondary information before being expanded.

Redesign the collapsed cards with the following hierarchy:

- Exercise name as the primary text.
- Clearly visible set count in a compact badge on the right.
- Expand/collapse chevron.
- Contextual editing controls where appropriate.

Remove the following information from collapsed cards:

- Tracking mode, such as Weight + Reps.
- Equipment type.
- Repetition targets.
- Rest duration.
- Redundant muscle-group descriptions.

This information should remain available when the exercise is expanded.

Make collapsed cards compact, consistently aligned and easy to scan. Longer exercise names must wrap naturally without disrupting control alignment.

Users should be able to view substantially more exercises on screen without unnecessary scrolling.

Preserve exercise removal, replacement and reordering functionality.

## 2. Redesign expanded exercise cards

The current white pill-shaped adjustment controls are clustered together, difficult to read and visually inconsistent with the selected theme.

Replace them with three clearly separated configuration controls:

- Sets
- Repetitions
- Rest time

Each control should include:

- Clear label.
- Prominent current value.
- Readable increment and decrement controls.
- Direct numerical entry where appropriate.
- Adequate spacing.

Use a compact three-column arrangement where screen width permits. Adapt gracefully for smaller screens and accessibility text sizes.

Keep tracking mode, equipment information and other exercise-specific options below these primary controls or within an appropriate secondary editing area.

Remove overlapping controls, excessive nesting and unnecessary visual containers.

All controls must respect the selected theme and maintain sufficient foreground/background contrast. Investigate the current white-on-white control appearance across all existing themes, particularly Glacier.

## 3. Individually configurable exercise rest times

Every exercise must have an easily accessible individual rest-time setting.

Requirements:

- Display the current rest duration clearly when an exercise is expanded.
- Allow users to enter a custom duration using minutes and seconds.
- Provide convenient adjustments in 15-second increments.
- Offer common presets such as 30, 60, 90, 120 and 180 seconds.
- Allow users to select Use Default Rest Time.
- Clearly distinguish a custom rest time from an inherited default.
- Persist rest-time preferences separately for each exercise in the workout plan.

For example, the user should be able to configure:

- Flat dumbbell press: 120 seconds.
- Dumbbell lateral raise: 60 seconds.
- Smith machine shoulder press: 150 seconds.
- Cable fly: 75 seconds.

During an active workout, the rest timer must use the configured duration for the exercise just completed.

Preserve existing timer controls, session recovery, Apple Watch integration and Live Activities where supported.

Changes to future workout plans must not alter historical completed sessions.

## 4. Redesign the Start Workout button

The existing Start Workout button is an oversized white pill surrounded by another large rounded container. This looks amateur and consumes unnecessary space.

Replace it with one professional, clearly identifiable primary action button.

Requirements:

- Use the selected theme's appropriate training accent.
- Maintain strong text and icon contrast.
- Use a restrained corner radius.
- Remove the redundant outer container.
- Include a small play icon where appropriate.
- Use the concise label Start Workout rather than repeating the full workout name already visible in the page header.
- Maintain adequate tap-target size without excessive height.
- Keep the action prominently positioned above the exercise plan.

If the workout is already active, display Resume Workout instead.

If there are no exercises configured, make the unavailable state clear and provide an appropriate Add Exercise action.

## 5. Move infrequently used workout settings

The Edit Targets button currently occupies too much space relative to how frequently it is used.

Move workout management actions to a compact section at the bottom of the workout detail page.

Include appropriate actions for:

- Edit target muscles.
- Rename workout.
- Other existing workout-specific configuration options.

Use clear icons and recognizable navigation indicators.

Keep the currently targeted muscle groups and anatomical illustrations visible in the workout overview, but do not allocate a large separate button or card to configuration.

Do not hide frequently used workout actions within this secondary settings area.

## 6. Fix critical pounds/kilograms inconsistency

The user has confirmed that the application's Settings display pounds (lbs), but the exercise logging interface still asks for weight in kilograms (kg).

This is a functional bug, not simply a visual preference.

### Investigate the root cause

Inspect:

- Saved measurement preferences.
- Onboarding unit selection and persistence.
- Training-specific unit preferences, if present.
- Exercise configuration and active workout input components.
- Hardcoded kilogram labels.
- Unit conversion utilities.
- Database storage format.
- Historical workout records.
- Apple Watch and HealthKit integration where relevant.

Determine whether the current problem is an incorrect displayed label, an incorrect input interpretation, a conversion error, or a combination of these.

### Required behaviour

When pounds are selected:

- All exercise weight inputs must display lbs.
- Entered values must be interpreted as pounds.
- Previous exercise performance must display pounds.
- Workout history must display pounds.
- Personal records must display pounds.
- Training volume and performance graphs must use the appropriate pound-based units.
- Suggested weights must use the correct units.

When kilograms are selected, the same requirements apply using kg.

Use a centralized measurement-unit system rather than separate hardcoded conversion logic on individual screens.

Body weight and training weight should respect clearly defined user preferences. If separate preferences are supported, make this distinction obvious in Settings and ensure the user's intended selection is applied.

### Data integrity

Preserve historical weights accurately.

Do not simply change unit labels without converting values where conversion is necessary.

For example:

- 100 lb corresponds to approximately 45.36 kg.
- Switching the display preference must not turn a recorded 100 lb lift into a 100 kg lift.

Prevent double conversions and cumulative rounding errors.

Inspect whether previously logged weights may have been misinterpreted due to this bug. Do not automatically modify historical records without reliable evidence of their intended units. If potentially incorrect records are discovered, report the issue and provide a safe way for the user to correct affected entries.

Verify that unit preferences persist across app restarts and synchronize correctly between supported devices.

## 7. Overall workout page design

Use the following information hierarchy:

1. Workout title and navigation controls.
2. Workout overview and anatomical muscle illustration.
3. Compact summary of exercise count, planned sets and estimated duration when available.
4. Prominent Start Workout button.
5. Compact expandable exercise cards.
6. Add Exercise action.
7. Secondary workout settings.

Maintain the existing approved theme system, wallpaper, neutral widget materials and restrained functional colour accents.

Avoid:

- Buttons inside oversized button containers.
- Excessive repeated information.
- Unnecessary full-width controls.
- White-on-white symbols.
- Crowded cards.
- Generic Settings-style forms.
- Large management controls that overshadow daily workout actions.

This should be a focused refinement of the existing workout interface rather than another full application redesign.

## 8. Verification and acceptance criteria

Before completing this task, verify:

- Every collapsed exercise displays its name and set count clearly.
- Secondary exercise information is hidden until expanded.
- Expanded exercise controls are readable and properly spaced.
- Sets, repetitions and custom rest durations can be modified efficiently.
- Exercise-specific rest durations persist and are applied during active workouts.
- Start Workout has a clean, standalone button design.
- Edit Targets and other infrequently used settings appear at the bottom.
- Exercise removal, replacement and reordering remain functional.
- Both lbs and kg preferences work correctly when entering, storing, converting and displaying workout weights.
- Historical workout data remains accurate.
- Personal records and training volume calculations remain accurate following unit changes.
- Controls are visually correct across all existing themes.
- No regression of previously approved functionality.

Capture actual before-and-after simulator screenshots of collapsed and expanded workout cards using the Glacier theme and representative light and dark themes.

Run targeted tests and build verification. Avoid unnecessarily repeating large test suites or allowing stalled simulator processes to indefinitely block progress.

Commit the completed changes as a separate Git checkpoint and push to the existing branch if available and authorized.

Provide a completion report identifying the root cause of the unit issue, implemented improvements, test results, screenshots and any historical records that may require user review.
