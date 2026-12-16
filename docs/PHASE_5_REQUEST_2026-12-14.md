# Logbook — Phase 5: Internal Page Redesign and Daily Usability

## Development instructions

Complete the current Logbook development task and any previously queued phases before beginning this implementation.

Create a Git checkpoint before starting Phase 5. Reconcile overlapping requirements with existing work rather than duplicating implementations.

Preserve all existing user data, functionality, integrations, authentication, synchronization, approved themes, dashboard widgets and navigation architecture.

## 1. Fundamental design direction

The Logbook home dashboard is visually appealing and provides useful information through purpose-built widgets. However, the internal application pages remain too similar to generic iPhone Settings screens.

There are too many buttons, redundant navigation options, configuration controls and unnecessary steps required to perform common daily actions.

This phase must address the actual usability and information architecture of the application, not merely restyle existing lists.

### Core design principles

- Design pages around what the user needs to accomplish each day.
- Present useful information before configuration options.
- Give each page a clear primary action.
- Reduce the number of taps required for common tasks.
- Move infrequently used settings into Settings, contextual menus or expandable sections.
- Remove redundant navigation pathways and duplicate controls.
- Use purpose-built cards, graphs, illustrations and visual summaries.
- Make internal pages feel like expanded versions of the dashboard widgets.
- Maintain a professional, premium visual appearance.
- Avoid cartoonish illustrations, excessive neon effects and unnecessary decorative elements.
- Preserve adequate spacing between elements.

Settings should be the only major section that resembles a conventional iPhone Settings page.

Do not simply place existing list rows inside rounded rectangles and consider the redesign complete.

## 2. Daily first-open check-in

Implement a short, engaging daily check-in sequence that appears when the user opens Logbook for the first time on a new day.

The sequence should consist of three focused screens: sleep, weight and training intention.

### Shared presentation

- Personalized greeting using the user's first name.
- Large, readable headings.
- Relevant illustrations or graphics.
- Three-stage progress indicator.
- Consistent primary navigation button at the bottom.
- Clearly distinguish primary actions from secondary actions.
- Provide a Skip for Now option at every stage.
- Allow the entire sequence to be dismissed.
- Save each confirmed entry immediately.
- Do not repeatedly interrupt the user throughout the day.

### Stage 1 — Sleep

Display a personalized greeting and ask:

"How much did you sleep last night?"

Include:

- Tasteful moon or sleep-related graphic.
- Large, intuitive hours and minutes input.
- Save & Continue button.
- Skip for Now button.

If valid sleep data is already available through Apple Health or manual logging, skip the question or allow the user to confirm the existing value without entering it again.

Do not create duplicate sleep records.

### Stage 2 — Weight

Ask:

"What's your weight today?"

Include:

- Scale or weight-related graphic.
- Large numeric input.
- User's preferred measurement units.
- Previous weigh-in displayed as a reference.
- Save & Continue button.
- Skip for Now button.

The previous weight may be suggested but must not be recorded automatically without confirmation.

### Stage 3 — Training intention

Ask:

"Are you planning on training today?"

Present two large, visually distinct selection cards.

**Training Day**

- Display the next workout in the current training cycle.
- Show the workout name and relevant muscle groups.
- Schedule that workout for today.

**Rest Day**

- Schedule today as a rest day.
- Preserve the current training-cycle position.
- Do not skip or advance the upcoming workout.

Include a Skip for Now option for users who have not yet decided.

### Training scheduling logic

Selecting Training Day must schedule the upcoming workout without starting a session or creating a completed workout record.

Selecting Rest Day must not advance the training cycle.

The user must be able to change their training intention later in the day from the dashboard or Training page.

Distinguish between:

- Training planned
- Workout completed
- Rest day
- Training intention undecided

A planned workout must not be represented as a completed workout.

If a scheduled workout is not completed, preserve the training-cycle position for the next session.

### Daily check-in integration

Update all relevant application components after confirmed entries:

- Daily Check-In widget
- Sleep widget and history
- Weight widget and history
- Calendar tracking indicators
- Next Workout widget
- Training page
- Native Lock Screen widget

Use the user's local calendar date and time zone to determine daily rollover.

Provide a preference in Settings to enable or disable the automatic daily check-in.

Skipped entries must remain available through normal logging workflows without repeatedly triggering the full-screen sequence.

## 3. Food and Nutrition page redesign

The Food page should feel like a premium nutrition journal, not a food database or settings menu.

### Approved layout hierarchy

From top to bottom:

1. Nutrition title and compact contextual menu.
2. Tasteful, realistic food photography.
3. Daily calorie and macronutrient summary.
4. Prominent Add Food button.
5. Food search and barcode scanning.
6. Recently used and frequently logged foods.
7. Today's meals and individual food entries.
8. Food library and nutrition history access.

### Visual direction

- Use restrained, realistic food photography to establish the identity of the section.
- Use green and mint accent colours for nutrition-related elements.
- Preserve the existing calorie progress ring.
- Display protein, carbohydrate and fat progress bars using distinct, consistent colours.
- Use meaningful charts and visual summaries instead of generic settings rows.
- Ensure decorative imagery does not occupy excessive space or interfere with logging.

### Nutrition summary

Prominently display:

- Calories remaining
- Calories consumed and daily target
- Protein consumed and target
- Carbohydrates consumed and target
- Fat consumed and target

Preserve accurate calculations and existing nutrition-goal functionality.

### Quick Add foods

Frequently used foods should be immediately accessible without opening another menu.

Each food row should display:

- Food name
- Relevant serving information
- Calories for the displayed serving
- Optional thumbnail or appropriate food icon
- Prominent plus button

Prioritize recently logged and frequently used foods.

Do not automatically add a food when the plus button is pressed.

## 4. Custom food quantity entry

This is a critical usability requirement.

Pressing the plus button beside any existing food must open a compact bottom sheet allowing the user to enter the actual quantity consumed.

### Quantity sheet design

Include:

- Food name
- Relevant food details
- Optional compact food photograph
- Large numeric quantity input
- Appropriate measurement unit
- Optional plus and minus quantity controls
- Convenient preset quantities
- Live nutritional preview
- Prominent confirmation button

For example, when adding chicken breast, the user should be able to enter 173 grams directly instead of being restricted to 100-gram increments.

### Quantity behaviour

- Remember the last quantity logged for that particular food as a suggested starting value.
- Automatically focus the numeric input when practical.
- Allow arbitrary valid quantities, including decimals where appropriate.
- Support grams, milliliters, servings and individual units according to the food's available nutritional definitions.
- Provide relevant quantity presets without restricting manual input.
- Recalculate calories, protein, carbohydrates and fat immediately as the quantity changes.
- Correctly convert quantities based on the food's nutritional reference serving.
- Preserve the original nutritional definition of the food.

The confirmation button should clearly communicate what will be logged.

Example: "Add 173g to Today's Log."

### Saving behaviour

- Do not create a food entry until the user confirms.
- Dismissing the sheet must not create an entry.
- Prevent invalid or negative quantities.
- Allow the user to edit logged quantities afterward.
- Provide a quick Undo action after successful logging.
- Update daily totals, widgets and tracking indicators immediately.

The intended workflow is:

Tap + → Enter quantity → Confirm.

Do not require navigating through multiple full-screen pages.

Use this same quantity-entry component throughout the application, including recent foods, food search results, saved foods and meal logging.

### Creating new foods

Creating a new food must remain easy and accessible.

Preserve:

- Manual food creation
- Barcode scanning
- Existing food search integrations
- Custom nutritional values
- Serving-size configuration
- Saved food management

If the user creates a new food while logging, allow them to save it to their library and immediately enter the consumed quantity without restarting the logging process.

## 5. Meal logging improvements

Organize today's food entries into visually distinct meal sections where appropriate.

Each meal should provide:

- Meal name
- Calorie total
- Relevant macronutrient summary
- Individual logged foods
- Quick add and edit controls

Implement or preserve convenient workflows for:

- Repeating a previous meal
- Copying food entries from a previous day
- Editing logged quantities
- Removing incorrect entries

Avoid creating additional navigation layers for these actions.

Advanced nutrition settings, goal configuration, serving preferences, data management and other infrequently used options should be located in Settings or contextual menus.

## 6. Training page redesign

The Training page should feel like a dedicated training journal and workout control centre.

### Approved layout hierarchy

1. Training title and compact contextual menu.
2. Today's workout or rest-day card.
3. Primary workout action.
4. Visual training-cycle overview.
5. Weekly training activity.
6. Recent training statistics.
7. Access to detailed training history.

### Today's workout card

When a training day is planned, prominently display:

- Workout name
- Current position in the training cycle
- Relevant anatomical muscle illustrations
- Number of exercises
- Planned sets
- Estimated duration, when supported
- Large Start Workout button
- Secondary Preview Workout action

The anatomical graphic must accurately highlight the muscles targeted by the workout. Use appropriate front and rear body views where necessary.

Avoid cartoonish anatomy and inaccurate muscle highlighting.

### Rest-day presentation

If today has been designated as a rest day:

- Clearly display Rest Day.
- Use a visually distinct recovery-oriented card.
- Display the next upcoming workout underneath.
- Allow the user to change today into a training day.

Do not hide the upcoming workout entirely.

### Undecided training intention

If the user skipped the morning training question, display the next workout and provide a compact option to designate today as a training day or rest day.

### Training-cycle overview

Display the current workout split as visual cards rather than a long generic list.

- Clearly highlight the next workout.
- Support programs of different lengths.
- Preserve the ability to manually select the next workout.
- Allow workouts to be previewed.
- Keep program editing secondary to daily training.

### Weekly activity

Include a compact visual representation of completed workouts during the current week.

Use blue to indicate completed training days, consistent with the redesigned calendar.

Distinguish planned training from completed training.

### Training management

Move infrequently used controls into an appropriate Manage Program screen or Settings.

Examples include:

- Exercise library management
- Program creation and editing
- Equipment preferences
- Default rest timers
- Advanced training configuration
- Other occasional administrative controls

Preserve all existing capabilities without allowing them to dominate the main Training page.

## 7. Active workout logging

Review the active workout interface with the same usability principles.

Prioritize:

- Current exercise
- Set number
- Previous performance
- Weight and repetition inputs
- Set completion
- Rest timer
- Next exercise
- Finish Workout

Use purpose-built exercise cards and clear visual distinctions between completed, current and upcoming sets.

Remember previous exercise values as suggestions without automatically recording completed sets.

Reduce unnecessary confirmation dialogs and navigation between exercises.

Keep advanced actions such as exercise replacement, supersets and workout modifications accessible without displaying every possible option simultaneously.

Preserve all existing training calculations, history and personal-record functionality.

## 8. Sleep page redesign

The Sleep page currently contains too many configuration options and redundant controls.

Rebuild its primary interface around daily sleep logging and recent trends.

### Approved layout hierarchy

1. Sleep title and compact contextual menu.
2. Last night's sleep summary.
3. Primary Log or Edit Sleep button.
4. Seven-night sleep trend chart.
5. Average sleep and goal comparison.
6. Access to detailed sleep history.
7. Subtle access to sleep preferences.

### Sleep summary card

Display:

- Total sleep duration
- Sleep goal
- Progress towards the goal
- Bedtime and wake time when available
- Tasteful moon or nighttime graphic

Use stronger, restrained purple and lavender accents.

### Sleep trend chart

Display a readable seven-night chart showing:

- Recorded sleep duration
- Daily sleep goal reference line
- Weekly average
- Clear date labels

Use only actual recorded information.

Do not display fabricated sleep-stage information or imply unsupported measurements.

### Relocate configuration options

Move occasional sleep-related settings into the Sleep preferences section within Settings.

Examples include:

- Sleep goal configuration
- Tracking preferences
- Apple Health integration
- Automatic sleep import configuration
- Other advanced sleep options

Inspect the existing implementation to identify additional redundant controls.

Preserve their functionality, but remove them from the main daily logging interface.

## 9. Weight page redesign

Prioritize:

- Latest recorded weight
- Change since previous weigh-in
- Prominent Log Weight button
- Weight trend graph
- Goal progress, when configured
- Access to historical weigh-ins

Use teal or turquoise accents and clear, meaningful visualizations.

Move measurement-unit preferences, weight goals and advanced configuration into Settings or a secondary menu.

Do not require users to navigate through a list of options simply to record their current weight.

## 10. Supplements page redesign

The primary Supplements page should focus on today's supplement routine.

Display:

- Daily completion progress
- Today's supplement checklist
- Supplement names and relevant dosage information
- Clear completion states
- Mark All Taken action

Allow individual supplements to be marked complete efficiently.

Distinguish between partially completed and fully completed routines.

Move supplement creation, dosage editing, scheduling and routine management into a secondary management screen.

Preserve all historical supplement records and calendar tracking functionality.

Use restrained gold or amber accents, with green completion indicators.

## 11. Hydration page redesign

Prioritize:

- Water consumed today
- Daily hydration goal
- Large visual progress indicator
- Quick-add quantities
- Custom quantity entry
- Today's hydration entries

Remember frequently used water quantities.

Move goal configuration, measurement units and advanced preferences into Settings.

Use meaningful blue or cyan accents.

## 12. Daily Check-In page redesign

Create a cohesive daily overview rather than a generic list of links to other tracking pages.

Include four distinct visual cards:

**Sleep**

- Recorded duration
- Completion state
- Log or Edit action

**Weight**

- Today's recorded weight
- Completion state
- Log or Edit action

**Supplements**

- Completed supplements versus total
- Completion state
- Quick access to checklist

**Training**

- Today's training intention
- Next workout or rest-day state
- Ability to change today's plan

Allow common actions to be completed directly from this page wherever practical.

Keep the Daily Check-In page synchronized with the daily first-open sequence, dashboard widgets and native Lock Screen widget.

## 13. Progress and History redesign

Replace generic lists with a visual progress dashboard.

Prioritize:

- Weight trends
- Nutrition adherence
- Training frequency
- Personal records
- Relevant exercise progress
- Historical tracking consistency

Use larger charts, useful comparisons and clear time-range controls.

Move advanced report configuration and specialized filters into contextual menus.

Do not reintroduce the redundant Monthly Activity heatmap widget removed in Phase 4.

Preserve the redesigned calendar with blue completed-workout cells and four fixed-position daily tracking indicators.

## 14. Application-wide navigation and redundancy audit

Conduct a systematic review of every internal page and its available controls.

Classify existing functionality as:

- Primary daily action
- Frequently used supporting action
- Occasional management action
- Advanced preference or configuration
- Redundant navigation or duplicate control

Reorganize each screen accordingly.

### Requirements

- Primary actions must be immediately visible.
- Frequently used supporting actions should remain easily accessible.
- Occasional management actions should appear lower on the page or in contextual menus.
- Advanced preferences should reside in Settings.
- Redundant controls should be consolidated.
- Multiple entry points to the same feature should use the same underlying screen and component.
- Preserve necessary discoverability and accessibility.

Do not remove valuable features solely to reduce visual clutter.

In particular, verify that widget customization accessed through Settings uses the same modern widget gallery and editing components as the home-screen entry point.

## 15. Shared visual design system

Maintain the existing Logbook themes and dashboard design.

Extend their visual identity into all redesigned internal pages.

Use consistent:

- Typography
- Corner radii
- Glass materials
- Card backgrounds
- Navigation controls
- Section spacing
- Chart styling
- Primary action buttons

### Semantic colours

Use stronger and more distinguishable accent colours than the current implementation.

Suggested section identities:

- Training: rich blue
- Nutrition: mint and green
- Sleep: purple and lavender
- Weight: teal
- Supplements: amber and gold
- Hydration: cyan
- Achievements: restrained gold

Adapt semantic colours to every existing theme while maintaining contrast and readability.

Do not make every internal page the same colour.

Use realistic photography, appropriate anatomical illustrations, meaningful charts and tasteful graphics where they serve a purpose.

Avoid excessive decorative imagery, cartoonish graphics, heavy gradients and unnecessary visual clutter.

Settings may retain a conventional grouped-list appearance.

## 16. Reduce friction across daily workflows

Where appropriate, implement or preserve:

- Last-used quantity suggestions
- Previous exercise-value suggestions
- Repeat meals
- Quick logging actions
- Undo for recent entries
- Contextual shortcuts
- Inline editing
- Compact bottom sheets
- Expandable advanced sections

Ensure suggested values are never recorded without confirmation when confirmation is required.

Do not introduce unnecessary confirmation steps for ordinary reversible actions.

The goal is to make the application faster and easier to use than the previous Logbook web application, while preserving the advantages of the native application.

## 17. Preserve Phase 4 functionality

Do not regress any previously implemented functionality, including:

- Native iPhone Lock Screen Daily Check-In widget
- Four fixed calendar tracking indicators
- Blue backgrounds for completed training dates
- Removal of the redundant activity heatmap
- Silent launch animation that does not interrupt external audio
- Existing training-cycle controls
- Personalized dashboard title
- Dashboard widget customization
- Existing themes and high-resolution wallpapers

If any previous implementation is incomplete, document it and reconcile it with the new architecture.

## 18. Acceptance criteria and testing

Verify the following:

### Daily check-in

- Appears appropriately on the first app opening of a new day.
- Does not repeatedly interrupt the user.
- Correctly skips already recorded information.
- Saves confirmed values accurately.
- Allows individual stages and the full sequence to be skipped.
- Correctly schedules training or rest days.
- Does not advance the training cycle on rest days.
- Does not generate false completed-workout records.

### Food

- Previously logged foods are immediately accessible.
- Pressing plus opens the custom quantity sheet.
- No food is automatically logged using a fixed quantity.
- Quantity changes update nutritional values accurately.
- Different measurement units and serving definitions work correctly.
- Creating new foods remains efficient.
- Logged entries can be edited or undone.

### Training

- Today's training plan is clearly visible.
- Workout sessions can be started without unnecessary navigation.
- Rest-day and undecided states display correctly.
- Workout completion advances the training cycle correctly.
- Anatomical muscle graphics are accurate.

### Internal pages

- Every major logging page has a distinct, purpose-built visual identity.
- Settings-style lists no longer dominate daily-use pages.
- Niche settings are relocated appropriately.
- Existing functionality remains accessible.
- Semantic colours remain readable across every theme.
- Layouts contain sufficient spacing without excessive empty areas.

### Regression verification

- Existing user data remains intact.
- Historical records and calculations remain accurate.
- Dashboard widgets continue to function.
- Native Lock Screen widget receives relevant updates.
- Calendar accurately reflects logged activities.
- Launch animation does not interrupt music or other external audio.

Run relevant targeted tests, build checks and visual verification.

Prioritize practical verification of the redesigned user workflows. Do not repeatedly rerun large test suites unnecessarily or allow stalled simulator processes to indefinitely block development.

Commit and push the completed changes to GitHub.

Provide a completion report containing:

- Implemented changes
- Before-and-after screenshots of redesigned pages
- Navigation and usability improvements
- Settings relocated or consolidated
- Test results
- Remaining blockers
- Any physical-device verification still required
