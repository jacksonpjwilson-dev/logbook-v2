# Logbook — Dashboard Polish and Dynamic Widgets

Complete all current and previously queued development tasks before beginning this phase. Reconcile overlapping requirements and avoid duplicating completed work.

Preserve all existing user data, dashboard customization, integrations, themes and functionality.

## 1. Standardize widget headers

Introduce a consistent, modern widget header design across all dashboard pages and widget sizes.

- Replace excessive uppercase headings with readable sentence-case titles.
- Use consistent typography, margins and vertical alignment.
- Position a compact category icon in the upper-right corner where practical.
- Use subtle semantic accent colours for category icons.
- Distinguish widget headings from primary statistics.
- Avoid redundant headings or icons.
- Adapt the header arrangement to smaller widgets without sacrificing valuable content space.

All themes must use the same shared header components.

## 2. Improve dashboard page navigation

Replace the existing page indicator dots with a compact, interactive page selector.

The four default pages are:

- Daily
- Training
- Nutrition
- Progress

Position the selector underneath the personalized dashboard header.

Requirements:

- Clearly highlight the selected page.
- Allow users to tap a page name to navigate directly to it.
- Preserve horizontal swipe navigation.
- Synchronize the selector with swipe gestures.
- Remove the redundant current-page label from beside the Edit button.
- Support renamed, reordered or additional custom dashboard pages.
- Adapt to additional pages using horizontal scrolling where necessary.

Keep the selector compact. Recalculate the available widget grid space so the dashboard remains fully visible without vertical scrolling under normal supported text sizes.

Preserve the five-item bottom navigation dock.

## 3. Concentric nutrition progress rings

Introduce an alternative nutrition widget visualization using three concentric progress rings for protein, carbohydrates and fat.

- Display remaining calories prominently in the centre.
- Use distinct semantic colours for each macronutrient.
- Display consumed and target quantities underneath each ring visualization.
- Preserve calorie consumption and target information.
- Preserve remaining macro quantities and access to food logging.
- Use subtle tracks for empty progress.
- Represent progress accurately, including exceeded targets.
- Maintain accessible labels so colour is not the only way to distinguish metrics.

Preserve the existing calorie ring and horizontal macro bars as an alternative visualization.

Allow the user to choose between both styles through widget customization. Do not create an entirely separate nutrition data source.

## 4. Improve anatomical muscle illustrations

Replace the current mechanical-looking anatomical figures with premium, realistically proportioned matte 3D anatomical illustrations.

Visual requirements:

- Neutral grayscale or slate anatomical models.
- Transparent backgrounds.
- Accurate and clearly distinguishable muscle regions.
- Restrained semantic muscle highlighting.
- No cartoon effects, excessive glow or unnecessarily detailed facial features.
- Front and rear views where necessary.
- Appropriate scale within dashboard widgets and larger workout detail screens.

Use reusable anatomical assets with independently controllable muscle-region overlays.

Derive highlighted muscles from reliable workout and exercise metadata.

For custom workouts with insufficient muscle metadata, use configured targets or a neutral illustration rather than guessing.

Validate all muscle groups and the user's existing six-day training split.

Preserve existing workout information, actions and training-cycle logic.

## 5. Dynamic workout widget

Make the Next Workout widget adapt to the user's current daily training status.

### Training intention undecided

Display the next workout, with compact options to designate today as a training day or rest day.

### Training planned

Display:

- Today's scheduled workout
- Relevant anatomical illustration
- Training-cycle position
- Exercise and set information
- Start Workout
- View Workout

### Rest day

Display:

- Rest Day
- Subtle recovery-oriented graphic
- Next upcoming workout
- Change Plan action

Rest days must never advance the workout cycle.

### Workout in progress

Display:

- Current workout name
- Elapsed workout time
- Completed exercises or sets
- Resume Workout action
- Remaining workout progress

Use actual session data.

### Workout completed

Display:

- Workout completion confirmation
- Completed workout name
- Exercises and sets completed
- Total workout duration
- Personal records achieved, if applicable
- View Session action
- Next upcoming workout, where space permits

Use actual completed-session information.

The widget must update automatically as the user's training status changes and remain synchronized with the morning check-in, Training page, calendar and Lock Screen widget.

Scheduling a workout must not mark it completed.

Preserve supported widget dimensions in every state.

## 6. Theme-specific widget materials

Improve widget surface materials while maintaining the established visual identity of every theme.

Support appropriate surface treatments such as:

- Frosted glass
- Satin metallic glass
- Solid minimalist surfaces

Let each theme define its own appropriate:

- Transparency
- Blur intensity
- Edge highlights
- Border treatment
- Shadows
- Surface depth

Maintain crisp wallpapers.

Do not force the same glass material onto every theme.

Preserve the previously approved removal of category-coloured widget backgrounds. Category colours should remain limited to meaningful icons, charts, progress indicators, anatomical highlights and actions.

## 7. Verification

Review all dashboard pages, widget sizes and existing themes.

Verify:

- Consistent widget headers.
- Working page selection and swipe synchronization.
- Custom dashboard page compatibility.
- Both nutrition visualization styles.
- Accurate progress calculations.
- Accurate anatomical highlights.
- Every dynamic workout state.
- Daily scheduling and training-cycle persistence.
- Appropriate theme-specific materials.
- No clipping, excessive crowding or dashboard scrolling under normal supported text sizes.
- No regression of existing functionality.

Run targeted build checks and practical user-flow tests.

Commit the changes as a separate Git checkpoint and provide a concise completion report.
