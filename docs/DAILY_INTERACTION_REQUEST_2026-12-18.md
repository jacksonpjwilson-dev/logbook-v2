# Logbook — Daily Interaction and Logging Experience

## Development instructions

Complete all current and previously queued development tasks before beginning this phase.

Review the existing implementation and reconcile overlapping requirements. Improve existing components rather than creating redundant screens, data sources or navigation pathways.

Preserve all existing user data, authentication, synchronization, integrations, workout programs, food libraries, historical records, themes and dashboard customization.

The primary objective of this phase is to make Logbook faster and more convenient to use than the previous web application while maintaining its premium native appearance.

## 1. Direct food-logging bottom sheet

Implement a reusable food-logging bottom sheet that can be opened directly from the dashboard and throughout the application.

Users should not need to navigate through the entire Nutrition section simply to log a frequently consumed food.

### Entry points

Provide access from:

- Calories and Macros dashboard widget.
- Today's Meals widget.
- Food and Nutrition page.
- Individual meal sections.
- Other appropriate existing food-logging shortcuts.

Add a compact Add Food action to existing relevant widgets without overcrowding them.

### Food selection sheet

Include:

- Prominent search field.
- Recent foods.
- Frequently logged foods.
- Favourite foods, if supported.
- Barcode scanning.
- Create New Food action.
- Access to the complete saved food library.

Prioritize previously logged foods because these will make up the majority of everyday food entries.

Display each food with:

- Food name.
- Previous serving quantity.
- Calories for the displayed quantity.
- Optional appropriate food photograph or neutral category icon.
- Compact plus button.

Do not require photographs for every food. Never display misleading images for custom foods.

### Quantity entry

Pressing the plus button must open or expand into the approved quantity-entry interface.

Include:

- Editable numeric quantity.
- Appropriate units.
- Relevant quantity presets.
- Last-used quantity as a suggestion.
- Live calorie and macronutrient calculations.
- Meal selection, when applicable.
- Clear confirmation button.

Users must be able to enter arbitrary valid quantities, including quantities such as 173 grams.

Never automatically log 100 grams or any other predetermined serving when pressing plus.

Do not create a record until the user confirms.

After confirmation:

- Update all relevant widgets and totals immediately.
- Offer a brief Undo action.
- Allow the user to continue adding foods without reopening the sheet.
- Provide an obvious Done action.

The desired workflow is:

Open Add Food → Select food → Enter quantity → Confirm.

Avoid nested full-screen navigation and unnecessary dismissal animations between steps.

When creating a new food, allow the user to save its nutritional definition and immediately log a custom quantity.

Preserve all existing food search integrations, barcode capabilities, serving conversions and custom food creation.

## 2. Active navigation dock highlights

Refine the existing five-item bottom navigation dock.

Preserve:

- Training
- Food
- History
- Sleep
- Settings

Keep the existing dock architecture, destinations and theme-specific glass material.

### Active section styling

When a section is active:

- Apply a subtle category-coloured highlight behind the active icon and label.
- Use the appropriate semantic accent colour.
- Optionally include a small active-state indicator.
- Maintain a clear visual distinction between active and inactive destinations.

Suggested accents:

- Training: blue
- Food: green
- History: slate
- Sleep: purple
- Settings: neutral

Inactive destinations should remain neutral and consistent with the selected theme.

Avoid brightly coloured navigation backgrounds, oversized selection pills or excessive animations.

Ensure users can clearly return to the dashboard using the existing navigation architecture. Do not inadvertently remove or obscure home navigation.

The active navigation state must accurately reflect the current destination, including screens opened through dashboard widgets and deep links.

Respect safe areas, accessibility text sizes and touch-target requirements.

## 3. Standardized interactive charts

Create a centralized, reusable chart design system throughout Logbook.

Apply it to:

- Body weight.
- Calories and nutrition.
- Macronutrient trends.
- Sleep duration.
- Training frequency.
- Exercise performance.
- Training volume.
- Nutrition adherence.
- Hydration.
- Other existing historical metrics.

### Shared visual treatment

Use consistent:

- Chart typography.
- Axis labels.
- Gridlines.
- Line and bar thickness.
- Semantic accent colours.
- Chart padding.
- Selected-value indicators.
- Empty states.
- Goal and average reference lines.

Use the existing theme architecture to determine chart backgrounds and contrast.

### Time-range controls

Where appropriate, provide compact selectors for:

- 7 days.
- 30 days.
- 90 days.
- 1 year.
- All time.

Only display time ranges that make sense for the metric and available records.

Remember the last selected time range where appropriate.

### Chart interaction

Support tapping or dragging across charts to inspect individual historical values.

When a data point is selected, display:

- Relevant date.
- Recorded value.
- Measurement unit.
- Relevant goal or comparison, when available.

Use subtle selection indicators and avoid obstructing surrounding chart data.

### Data accuracy

- Use actual stored records.
- Distinguish missing records from genuine zero values.
- Do not fabricate historical trends.
- Display units consistently.
- Correctly handle user-selected dates and local time zones.
- Do not connect missing data points in a misleading manner.
- Support multiple entries within a day using appropriate aggregation rules.

Preserve existing calculations and metric definitions unless a verified calculation issue requires correction.

Use reusable native chart components rather than implementing a separate chart system on every page.

## 4. Actionable empty widget states

Review every dashboard widget and major internal-page summary for poor empty-state presentation.

Replace generic blanks, repeated zeros and unnecessary placeholder text with useful, contextual states.

Examples:

### Weight

If today's weight is not recorded:

- Display Not recorded today.
- Show a compact Log Weight action.
- Optionally display the previous weigh-in, clearly labelled as historical.

### Sleep

If last night's sleep is missing:

- Display Sleep not recorded.
- Provide a Log Sleep action.
- Offer Apple Health import or confirmation only where relevant.

### Training

If no workout program exists:

- Explain that no program has been configured.
- Provide a direct setup action.

If today's training intention is undecided:

- Show the next workout.
- Provide compact training-day and rest-day choices.

### Nutrition

If no food has been logged:

- Display accurate remaining calorie and macro targets.
- Provide a direct Add Food action.
- Keep progress indicators visually empty.

### Historical charts

If insufficient records exist:

- Explain what data is missing.
- Provide the relevant logging action when helpful.
- Do not display fabricated sample charts as actual user history.

### Supplements

If no supplement routine exists:

- Provide direct access to routine setup.

If a routine exists but nothing has been taken:

- Clearly distinguish incomplete status from missing configuration.

### General requirements

Keep empty states visually attractive and useful without adding excessive explanatory text.

Maintain the approved widget dimensions and shared component architecture.

Distinguish:

- A recorded zero.
- Missing data.
- A feature that has not been configured.
- Data that is loading.
- A genuine synchronization or retrieval error.

Do not treat all these states as interchangeable.

## 5. Subtle animations and haptic feedback

Introduce consistent, restrained motion throughout Logbook.

Animations should make changes easier to understand without increasing the time required for frequent logging actions.

### Nutrition

When food is added, edited or removed:

- Animate calorie and macronutrient progress changes.
- Animate updated numerical totals where appropriate.
- Keep the interface immediately responsive.

### Daily tracking

When sleep, weight or supplements are recorded:

- Smoothly update the relevant widget.
- Animate completion indicators.
- Provide light haptic confirmation.

### Training

When completing a set:

- Update its completion state immediately.
- Provide brief haptic feedback.
- Transition naturally into the rest timer.

When completing an entire workout:

- Transition the dynamic workout widget into its completed state.
- Display a restrained completion animation.
- Avoid long celebratory sequences.

### Calendar

Animate month navigation horizontally in the appropriate direction.

Keep date selection and tracking-indicator updates responsive.

### Dashboard customization

Smoothly animate:

- Widget movement.
- Drag-and-drop placement.
- Resizing.
- Addition and removal.
- Page changes.

### Personal records

Use subtle gold highlights and brief achievement animations.

Avoid confetti, cartoon effects and intrusive full-screen interruptions.

### Motion guidelines

- Typical transition duration: approximately 150–350 milliseconds.
- Prefer native, interruptible animations.
- Do not delay saving data or accepting the next interaction.
- Respect iOS Reduce Motion settings.
- Avoid excessive haptics for ordinary navigation.
- Use a consistent haptic vocabulary for successful actions, selection changes and meaningful completion.

Preserve the existing requirement that the Logbook launch animation must not interrupt external music or audio.

## 6. Interactive supplements dashboard widget

Add or improve a dedicated, interactive Supplements widget within the dashboard widget gallery.

The widget should allow users to complete their supplement routine without opening a separate full-screen page.

### Widget information

Display:

- Number of supplements completed.
- Total supplements scheduled for today.
- Completion progress indicator.
- Today's supplement names.
- Appropriate dosage information where space permits.
- Individual completion controls.

### Interactions

- Tap a supplement to mark it taken.
- Tap again to undo an incorrect completion.
- Provide a Mark All Taken action.
- Update completion progress immediately.

Ensure the interactive controls do not interfere with dashboard drag-and-drop or editing mode.

If Mark All Taken includes multiple scheduled doses, clearly communicate what is being marked complete.

Never mark supplements as completed simply because the user opened the widget.

### Supported sizes

Small:

- Completed versus total.
- Progress indicator.
- Access to today's checklist.

Medium:

- Completion summary.
- Compact interactive checklist where space permits.
- Expand or open the full routine when necessary.

Large:

- More complete interactive checklist.
- Relevant dosage or scheduling information.
- Mark All Taken action.

Adapt to supplement routines of different lengths without introducing dashboard overflow.

### Data integration

Use the existing supplement records and scheduling logic.

Synchronize completion state with:

- Daily Check-In widget.
- Habits Streak widget.
- Calendar indicators.
- Supplements page.
- Historical daily journal.
- Native Lock Screen widget.

Preserve historical records and correct daily rollover.

Use green for confirmed completion and restrained neutral styling for incomplete items.

## 7. Personal record achievement cards

Redesign personal record presentation around meaningful, professional achievement cards.

When a genuine personal record is achieved, display:

- Exercise name.
- Type of personal record.
- Previous best.
- New best.
- Improvement amount.
- Relevant repetitions, weight or other measurement.
- Date achieved.

Use restrained gold accents, a small trophy or achievement symbol and clear typography.

Do not introduce cartoon badges, artificial levels, unrelated points or gamification.

### Integration

Display relevant achievement cards in:

- Completed workout summaries.
- Personal Records widget.
- Progress and History section.
- Exercise history.
- Historical daily journal.

### Accuracy

Use verified workout records and the application's existing personal record definitions.

Clearly distinguish records such as:

- Maximum recorded weight.
- Highest weight at a particular repetition count.
- Estimated one-repetition maximum, if supported.
- Highest training volume.
- Other genuinely tracked performance records.

Do not compare unlike repetition counts as identical performance records.

Clearly label estimated metrics.

Avoid repeatedly announcing the same achievement.

If historical workouts are imported, calculate records according to their original chronological order rather than treating imported records as newly achieved today.

Preserve all existing personal record history.

## 8. Active workout and rest timer redesign

Redesign the active workout interface around efficient exercise and set logging.

The active session should feel like a dedicated workout control centre rather than a list of editable fields.

### Main screen hierarchy

Display:

1. Current workout name.
2. Overall workout progress.
3. Current exercise name.
4. Previous performance.
5. Current and upcoming sets.
6. Weight and repetition entry controls.
7. Primary Complete Set action.
8. Rest timer when active.
9. Next exercise information.
10. Finish Workout action.

### Set logging

Use a compact, readable set table or exercise card.

Clearly distinguish:

- Completed sets.
- Current set.
- Upcoming sets.

Include appropriate weight and repetition inputs.

Suggest values from the most relevant previous performance, but never mark a set completed automatically.

Allow rapid editing of suggested values.

Ensure numerical entry is convenient and does not require navigating through another full-screen form.

### Exercise navigation

Provide clear access to:

- Previous exercise.
- Next exercise.
- Exercise overview.
- Reordering or replacement where supported.
- Adding or removing exercises during an active session.

Keep occasional workout-management options in contextual menus.

### Rest timer

After the user completes a set, display a prominent rest timer.

Support:

- Automatic start using the user's configured rest preference.
- Large countdown display.
- Pause and resume.
- Add 15 seconds.
- Subtract 15 seconds.
- Skip rest.
- Notification or haptic completion, where configured.

The rest timer must remain accurate when:

- The app is backgrounded.
- The device is locked.
- The user navigates elsewhere.
- The application is relaunched during an active session.

Calculate remaining time from an appropriate persistent end timestamp rather than relying exclusively on a foreground countdown.

Do not obscure the user's ability to review or log the next set.

### Native Live Activity

Implement or improve an existing ActivityKit Live Activity where supported.

Display useful active workout information such as:

- Current exercise.
- Workout progress.
- Rest countdown when active.

Keep the Lock Screen and Dynamic Island presentation compact, relevant and privacy-aware.

Preserve existing Apple Watch workout integrations and avoid introducing duplicate timers or competing workout state.

Do not require a Live Activity to use the application normally.

### Workout completion

Provide a clear completed-session summary with:

- Workout duration.
- Exercises completed.
- Sets completed.
- Relevant training volume.
- Personal records achieved.
- Optional notes.
- Next upcoming workout.

Update the dynamic workout widget, training cycle and calendar only after the workout is genuinely completed according to existing session rules.

Do not advance the cycle multiple times or create duplicate sessions.

### Existing functionality

Preserve all supported training features, including supersets, exercise replacement, previous performance, exercise history and active-session recovery.

## 9. Historical daily journal

Redesign the screen opened when selecting a date from the existing workout calendar.

Create a visual daily journal that consolidates everything recorded on the selected date.

### Header

Display:

- Selected date.
- Day of the week.
- Previous and next date controls.
- Return to Today action where appropriate.

### Training summary

If a workout was completed, display:

- Workout name.
- Anatomical muscle illustration where applicable.
- Exercises and sets completed.
- Workout duration.
- Personal records.
- View Session action.

Support multiple workouts on the same date.

If the day was a rest day, show Rest Day when explicitly recorded.

If no workout was completed, distinguish this from a recorded rest day.

### Nutrition summary

Display:

- Calories consumed and target.
- Protein, carbohydrate and fat totals.
- Compact progress indicators.
- Recorded meals.
- View Food Diary action.

Allow historical food entries to be edited using the existing logging system.

### Sleep summary

Display:

- Recorded sleep duration.
- Bedtime and wake time when available.
- Goal comparison.
- Nap information when applicable.
- Appropriate edit access.

### Weight summary

Display:

- Recorded body weight.
- Relevant measurement unit.
- Previous weigh-in comparison where supported.

### Supplement summary

Display:

- Completed supplements versus scheduled supplements.
- Checklist or summarized completion information.
- Historical dosage records where available.

### Hydration and other tracked metrics

Include hydration and additional existing daily records where appropriate.

Avoid overcrowding the journal with information the user has not configured or recorded.

### Visual design

Use purpose-built summary cards rather than a generic list of links.

Use consistent neutral theme materials with restrained semantic accents.

Apply the approved shared visual language for charts, icons, statistics and achievement cards.

Allow the journal to scroll naturally.

### Historical accuracy

Always load records belonging to the selected date.

Do not accidentally show current-day values on historical pages.

Respect local calendar dates, time zones and overnight sleep-attribution rules.

For historical goals, display the goal that applied on the selected date when historical goal information exists. Otherwise, clearly identify comparisons using current goals.

Synchronize historical edits with dashboard widgets, charts, streak calculations and calendar indicators.

Preserve original historical records unless the user explicitly edits or deletes them.

## 10. Shared design and architectural requirements

Continue using the approved theme-first styling.

- Neutral widget backgrounds determined by the selected theme.
- Category colours limited to meaningful icons, controls, charts and progress.
- Theme-aware contrast.
- Consistent widget headers.
- Purpose-built internal pages.
- Accurate anatomical illustrations.
- High-resolution wallpapers.
- Restrained, professional appearance.

Do not reintroduce category-coloured widget backgrounds or generic Settings-style layouts throughout the application.

Settings may retain its conventional grouped-list presentation.

Reuse shared components for quantity entry, chart interaction, completion indicators, exercise logging and historical summaries.

Avoid creating competing implementations for the same feature.

## 11. Acceptance testing

Verify the following practical workflows:

### Food

- Open Add Food directly from the dashboard.
- Find an existing food.
- Enter a custom quantity.
- Confirm and verify nutritional totals.
- Add another food without reopening the entire interface.
- Create and immediately log a new food.
- Cancel without creating a record.
- Undo or edit an existing entry.

### Supplements

- Complete a supplement directly from its widget.
- Undo completion.
- Mark all scheduled supplements taken.
- Verify all related indicators update accurately.
- Verify different routine lengths and daily rollover.

### Charts

- Switch time ranges.
- Inspect individual data points.
- Verify measurement units.
- Verify missing-data handling.
- Confirm historical accuracy.

### Training

- Start a workout.
- Edit suggested set quantities.
- Complete a set.
- Verify rest timer behavior.
- Lock the device and resume the session.
- Verify Live Activity and Apple Watch synchronization where applicable.
- Complete the workout.
- Verify training-cycle advancement and genuine personal records.

### Historical journal

- Select a past calendar date.
- Verify all displayed information belongs to that date.
- Verify completed workouts and rest days are distinguished.
- Edit a historical record.
- Confirm relevant charts and calendar indicators update.

### Appearance and regression

- Verify all existing themes.
- Verify all supported widget sizes.
- Verify dashboard navigation and customization.
- Verify empty, loading and populated states.
- Verify Reduce Motion support.
- Verify existing records remain intact.
- Verify launch animation audio coexistence remains functional.

Run targeted tests and build verification. Preserve previous successful test results and avoid unnecessary repeated full-suite runs.

Investigate genuine test failures or stalled infrastructure. Document anything that requires physical-device verification.

Commit the completed changes as a separate checkpoint and push to the existing GitHub branch if available and authorized.

Provide a completion report including implemented workflows, screenshots, test results, outstanding issues and any required device or provisioning configuration.
