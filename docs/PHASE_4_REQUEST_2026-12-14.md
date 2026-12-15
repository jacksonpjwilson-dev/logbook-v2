# Logbook — Phase 4: Functionality, Accessibility and Usability

Finish the existing Logbook development task before beginning this phase. Preserve all completed work, create a Git checkpoint, and automatically proceed with the following changes.

Do not remove existing functionality or overwrite user data.

## 1. Remove redundant activity heatmap widget

Remove the Monthly Activity heatmap widget that uses different shades to represent daily activity levels.

This widget is redundant because the existing calendar already displays daily tracking and workout history.

- Remove it from the dashboard and available widget gallery.
- Safely migrate existing dashboard configurations containing this widget.
- Leave the resulting dashboard space available for another widget.
- Preserve all underlying historical activity data.
- Do not remove the existing primary calendar widget.

## 2. Redesign the calendar widget

Retain the existing calendar layout, month navigation, date selection and historical functionality, but redesign how daily activity is represented.

### Training

When a workout has been completed on a particular date, fill the entire calendar date cell with a distinct blue background.

- Blue indicates a completed workout.
- Normal theme background indicates no completed workout.
- Scheduled but incomplete workouts must not activate the blue background.
- Maintain strong contrast between the date number, daily indicators and background.
- Remove the separate training icon from each date.

### Daily tracking indicators

Display four small indicators inside every calendar date cell, always in the following order:

1. Food
2. Supplements
3. Weight
4. Sleep

Each indicator must occupy a fixed position regardless of whether the corresponding activity has been recorded.

- Green filled indicator: activity recorded or completed.
- Grey or hollow indicator: activity not recorded or completed.
- Never hide incomplete indicators.
- Never shift indicators around based on completion status.
- Use compact, consistent squares that are easy to distinguish at a glance.
- Future dates should appear neutral rather than indicating missed activities.

Food should indicate whether food has been logged, not whether calorie targets were achieved.

Supplement completion should reflect the user's configured supplement routine.

Weight and sleep completion should reflect valid records for the corresponding date.

Include a compact legend explaining the four indicators and the blue training-day background.

The purpose of this redesign is to make it easy to identify patterns in training frequency and daily tracking consistency across an entire month.

Apply this design consistently across all themes and calendar views using the same shared calendar component.

## 3. Native iPhone Lock Screen widget

Implement a native WidgetKit extension for Logbook.

This is an actual iOS Lock Screen widget, not an additional widget inside the Logbook dashboard.

### Widget name

Daily Check-In

### Widget format

Prioritize the wide rectangular Lock Screen widget format.

The widget should combine three daily health indicators with the upcoming workout.

### Top row

**Sleep**

- Display a small moon icon.
- Display the recorded sleep duration, such as 8h 15m.
- Indicate completion when sleep has been recorded for the current day.
- Display a neutral placeholder when no sleep has been recorded.

**Weight**

- Display a small scale icon.
- Display the recorded body weight, such as 183.2 lb.
- Respect the user's selected measurement units.
- Indicate completion when today's weight has been recorded.
- Do not display yesterday's weight as today's completed check-in.

**Supplements**

- Display a small supplement icon.
- Show a completion checkmark when the configured daily supplements have been taken.
- Show an incomplete indicator otherwise.
- Correctly handle partially completed supplement routines.

### Bottom row

Display the user's next workout based on their current training cycle.

Example:

Next: Back & Biceps

- Use the actual next workout from the training-cycle state.
- Update when the user manually selects a different next workout.
- Update following workout completion.
- Gracefully accommodate longer workout names.
- Display an appropriate placeholder if no training program exists.

### Visual requirements

The intended design uses green completion indicators and neutral grey incomplete indicators.

However, iOS Lock Screen widget rendering can restrict custom colours depending on system appearance and tint settings. Respect Apple's rendering requirements and ensure completed and incomplete states remain distinguishable through filled icons, outlines, checkmarks and typography even when custom colours are unavailable.

Keep the widget compact, professional and readable. Do not attempt to squeeze the entire Logbook dashboard into the Lock Screen widget.

### Technical requirements

- Use WidgetKit and the appropriate accessory rectangular widget family.
- Configure the necessary widget extension target, signing capabilities and provisioning.
- Use an App Group or another appropriate shared-data architecture.
- Share only the minimum necessary data with the widget extension.
- Use the existing Logbook data sources rather than creating separate tracking records.
- Request widget timeline refreshes when relevant records change.
- Respect iOS-controlled widget refresh scheduling.
- Handle daily rollover correctly.
- Respect the user's time zone.
- Support appropriate privacy behaviour for health information displayed on a locked device.
- Handle missing information gracefully.

Tapping the widget should deep-link into Logbook's Daily Check-In page.

Ensure the widget appears in the native iPhone Lock Screen widget gallery.

## 4. Fix launch animation interrupting audio

The current Logbook launch animation interrupts music or other audio already playing on the iPhone.

The launch animation is visual only and should never interrupt Spotify, Apple Music, podcasts, audiobooks or other background audio.

Inspect the existing video playback implementation and audio-session configuration.

### Requirements

- Preserve the current approved launch animation and its visual appearance.
- Remove any unnecessary audio track from the video asset if present.
- Ensure video playback is silent.
- Prevent the launch animation from unnecessarily activating or taking exclusive control of the device's audio session.
- Inspect AVPlayer, AVAudioSession and any associated playback configuration.
- If an audio session is necessary, configure it appropriately to coexist with existing background audio.
- Avoid disrupting Bluetooth headphones or external audio playback.
- Ensure both cold launches and subsequent application openings behave correctly.

Simply muting the video is not sufficient if the underlying audio session still interrupts other applications.

### Acceptance test

1. Start playing music or a podcast on the iPhone.
2. Open Logbook from a fully closed state.
3. Allow the entire launch animation to play.
4. Confirm that the external audio continues uninterrupted.
5. Repeat when reopening Logbook from the background.

## 5. Upcoming internal-page redesign — preserve for next development phase

The Food, Training and other internal pages will undergo a separate usability and visual redesign.

Do not perform another speculative visual overhaul of these pages during this phase. Additional approved reference mockups and detailed layout instructions will be supplied separately.

The established direction for that future phase is:

- Reduce the number of taps required for common actions.
- Prioritize frequently used features.
- Eliminate unnecessary navigation layers.
- Replace generic iPhone Settings-style lists with purpose-built interfaces.
- Make internal pages feel like expanded versions of the dashboard widgets.
- Use realistic photography, anatomical illustrations, meaningful charts and appropriate visual graphics.
- Introduce stronger but restrained semantic colours.
- Maintain a professional appearance without cartoonish graphics.
- Preserve compatibility with every existing Logbook theme.

For Food, prioritize quickly adding previously logged foods while retaining convenient access to creating new foods.

For Training, prioritize viewing and starting the next workout without navigating through unnecessary menus.

Do not remove advanced features simply because they will eventually be repositioned within the interface.

## 6. Verification and completion

Verify the following before completing this phase:

- Redundant heatmap widget is removed without losing historical data.
- Existing dashboard configurations migrate correctly.
- Calendar displays four fixed-position indicators for every applicable date.
- Completed workout dates have a full blue background.
- Calendar accurately reflects historical tracking data.
- Calendar remains readable across all existing themes.
- Lock Screen widget builds successfully and is available for selection.
- Sleep, weight and supplement indicators reflect actual daily records.
- Next workout updates correctly when training-cycle state changes.
- Widget handles daily rollover, missing data and privacy appropriately.
- Launch animation no longer interrupts external audio.
- Existing user data and application functionality remain intact.

Run relevant targeted tests and build verification.

Do not indefinitely block development on stalled simulator processes. Investigate stalled tests, preserve completed results and document any outstanding verification.

Commit and push the completed changes to GitHub.

Provide a concise completion report identifying implemented changes, test results, any required signing or provisioning changes, and any remaining physical-device verification.

## December 14 follow-up — latest approved calendar indicator treatment

Make the four indicator boxes slightly larger and put food/fork, supplements/pills, weight/scale and sleep/moon symbols inside them. Remove the bottom legend. Fixed ordering and completion/future semantics remain. This supersedes the earlier legend requirement and plain-square treatment above.

## Reconciliation with earlier approved requirements

The Phase 4 request supersedes the older Monthly Activity heatmap requirement and the December 12 five-symbol calendar treatment. Shared calendar changes across every existing theme are expressly authorized for this phase; other page/theme redesign and the separately described internal-page usability overhaul remain deferred. Preserve the primary calendar, historical records, fixed outer grid, empty retired-widget space, other widgets and integrations.
