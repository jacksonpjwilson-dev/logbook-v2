import XCTest

final class DailyHomeUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
        addUIInterruptionMonitor(withDescription: "Dismiss a transient notification covering test controls") { interruption in
            guard interruption.identifier == "NotificationShortLookView" else { return false }
            interruption.swipeUp()
            return true
        }
    }

    func testDailyHomeLayoutAndCaptureAllHomePages() throws {
        let app = launchApp()
        let calories = app.buttons["home-widget-kcal"]
        let nextWorkout = app.descendants(matching: .any)["home-widget-next"]
        let habits = app.otherElements["home-widget-streak"]
        let checkIn = app.otherElements["home-widget-vitals"]

        XCTAssertTrue(calories.waitForExistence(timeout: 20), "Daily nutrition widget did not appear")
        XCTAssertTrue(nextWorkout.exists)
        XCTAssertTrue(habits.exists)
        XCTAssertTrue(checkIn.exists)
        XCTAssertTrue(calories.label.localizedCaseInsensitiveContains("Calories and macros remaining"))
        XCTAssertTrue(nextWorkout.label.contains("Upper Body"))
        XCTAssertTrue(nextWorkout.label.contains("4 exercises"))
        XCTAssertTrue(nextWorkout.label.contains("minutes"))
        XCTAssertTrue(app.buttons["start-next-workout"].exists)
        XCTAssertEqual(app.buttons["start-next-workout"].label, "Start workout")
        XCTAssertTrue(app.buttons["view-next-workout"].exists)
        let checkInTitle = app.staticTexts["Daily check-in"]
        XCTAssertTrue(checkInTitle.exists)
        XCTAssertLessThan(checkInTitle.frame.height, 13, "The check-in heading should stay on one line in its fixed grid cell")
        XCTAssertTrue(app.buttons["habit-sleep"].exists)
        XCTAssertTrue(app.buttons["habit-weight"].exists)
        XCTAssertTrue(app.buttons["habit-supplements"].exists)
        XCTAssertTrue(app.buttons["checkin-sleep"].exists)
        XCTAssertTrue(app.buttons["checkin-weight"].exists)
        XCTAssertTrue(app.buttons["checkin-supplements"].exists)

        let measuredMediumSize = (nextWorkout.value as? String ?? "").split(separator: "|").compactMap { Double($0) }
        XCTAssertEqual(measuredMediumSize.count, 2, "Next Workout should expose its measured outer widget dimensions")
        let mediumWidth = measuredMediumSize.count == 2 ? measuredMediumSize[0] : nextWorkout.frame.width
        let mediumHeight = measuredMediumSize.count == 2 ? measuredMediumSize[1] : nextWorkout.frame.height
        XCTAssertEqual(calories.frame.width, mediumWidth, accuracy: 2)
        XCTAssertGreaterThan(calories.frame.height, mediumHeight)
        XCTAssertEqual(habits.frame.width, checkIn.frame.width, accuracy: 2)
        XCTAssertEqual(calories.frame.minX, app.frame.minX + 14, accuracy: 2, "The approved rectangular grid fills the inset width")
        XCTAssertEqual(calories.frame.maxX, app.frame.maxX - 14, accuracy: 2)
        XCTAssertEqual(calories.frame.height, habits.frame.height * 2 + 9, accuracy: 3, "Large widgets span two rows and one gap")
        XCTAssertEqual(mediumHeight, habits.frame.height, accuracy: 2, "Medium widget must be two cells wide and one cell tall")
        XCTAssertEqual(mediumWidth, habits.frame.width * 2 + 9, accuracy: 3, "Medium width must span two cells and one grid gap")
        XCTAssertEqual(habits.frame.minY, checkIn.frame.minY, accuracy: 2)
        XCTAssertLessThanOrEqual(calories.frame.maxY, nextWorkout.frame.minY)
        XCTAssertLessThanOrEqual(nextWorkout.frame.minY + mediumHeight, habits.frame.minY)
        XCTAssertLessThan(habits.frame.maxY, app.buttons["Training tab"].frame.minY)
        XCTAssertTrue(app.buttons["Training tab"].exists)
        XCTAssertTrue(app.buttons["Food tab"].exists)
        XCTAssertTrue(app.buttons["History tab"].exists)
        XCTAssertTrue(app.buttons["Sleep tab"].exists)
        XCTAssertTrue(app.buttons["Settings tab"].exists)

        let pageNames = ["Daily page", "Training page", "Nutrition page", "Progress page"]
        XCTAssertEqual(app.buttons.matching(NSPredicate(format: "label IN %@", pageNames)).count, 4)

        let dockFrame = app.buttons["Training tab"].frame
        let measurement = "Default Daily widget frames (points): large=\(calories.frame), mediumElement=\(nextWorkout.frame), mediumMeasuredSize=\(measuredMediumSize), small-left=\(habits.frame), small-right=\(checkIn.frame), dock=\(dockFrame)"
        print("GRID_MEASUREMENT: \(measurement)")
        add(XCTAttachment(string: measurement))

        attachScreenshot(of: app, named: "Home-Daily-Default-Candidate")
        capturePage("Training", in: app)
        capturePage("Nutrition", in: app)
        capturePage("Progress", in: app)

        let dailyPage = app.buttons["Daily page"]
        XCTAssertTrue(dailyPage.waitForExistence(timeout: 5))
        dailyPage.tap()
        app.buttons["home-widget-kcal"].tap()
        XCTAssertTrue(app.navigationBars["Nutrition"].waitForExistence(timeout: 5), "Calories widget should open Food")
        tapBack(in: app)
        XCTAssertTrue(app.buttons["Nutrition page"].waitForExistence(timeout: 5))
        app.buttons["Nutrition page"].tap()
        let foodTrendWidget = app.descendants(matching: .any)["home-widget-food-kcal"]
        let foodMealsWidget = app.descendants(matching: .any)["home-widget-food-meals"]
        let foodStreakWidget = app.descendants(matching: .any)["home-widget-food-fibre"]
        let easyNextWidget = app.descendants(matching: .any)["home-widget-food-easynext"]
        XCTAssertTrue(foodTrendWidget.waitForExistence(timeout: 5))
        XCTAssertTrue(foodMealsWidget.exists)
        XCTAssertTrue(foodStreakWidget.exists)
        XCTAssertTrue(easyNextWidget.exists)
        // The grid container publishes the exact frame values it gave each
        // widget; child-content accessibility bounds can be smaller than the
        // rounded exterior surface.
        let trendFrame = foodTrendWidget
        let mealsFrame = foodMealsWidget
        let streakFrame = foodStreakWidget
        let easyNextFrame = easyNextWidget
        func measuredSize(_ element: XCUIElement) -> (width: Double, height: Double) {
            let values = (element.value as? String ?? "").split(separator: "|").compactMap { Double($0) }
            return (values.count == 2 ? values[0] : element.frame.width,
                    values.count == 2 ? values[1] : element.frame.height)
        }
        let trendSize = measuredSize(trendFrame)
        let mealsSize = measuredSize(mealsFrame)
        let streakSize = measuredSize(streakFrame)
        let easyNextSize = measuredSize(easyNextFrame)
        XCTAssertEqual(trendSize.height, mealsSize.height * 2 + 9, accuracy: 3)
        XCTAssertEqual(mealsSize.width, trendSize.width, accuracy: 2)
        XCTAssertGreaterThan(trendSize.height, mealsSize.height)
        XCTAssertEqual(streakSize.width, easyNextSize.width, accuracy: 2)
        XCTAssertEqual(trendSize.width, streakSize.width * 2 + 9, accuracy: 3)
        XCTAssertEqual(mealsSize.height, streakSize.height, accuracy: 2)
        XCTAssertLessThan(streakFrame.frame.maxY, app.buttons["Training tab"].frame.minY, "Food widgets stay above the fixed dock on supported simulators")
        XCTAssertTrue(app.segmentedControls["food-home-trend-picker"].exists)
        XCTAssertTrue(app.descendants(matching: .any)["food-home-seven-day-chart"].exists)
        attachScreenshot(of: app, named: "Home-Food-Widgets-Candidate")

        let trendPicker = app.segmentedControls["food-home-trend-picker"]
        for metric in ["Protein", "Carbs", "Fats", "Calories"] {
            trendPicker.buttons[metric].tap()
            XCTAssertTrue(app.descendants(matching: .any)["food-home-seven-day-chart"].exists)
        }

        app.buttons["food-home-water-250"].tap()
        app.buttons["food-home-water-log"].tap()
        XCTAssertTrue(app.navigationBars["Hydration"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.descendants(matching: .any)["hydration-progress-ring"].label, "Water, 250 milliliters, goal not set", "The untargeted fixture retains the exact logged intake without inventing a goal")
        tapBack(in: app, expectingTitle: "Nutrition")
        tapBack(in: app)
        app.buttons["Nutrition page"].tap()

        let homeMeal = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "food-home-meal-")).firstMatch
        XCTAssertTrue(homeMeal.waitForExistence(timeout: 5))
        let mealID = String(homeMeal.identifier.dropFirst("food-home-meal-".count))
        homeMeal.tap()
        XCTAssertTrue(app.navigationBars["Add Food"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["food-quick-meal-\(mealID)"].firstMatch.exists, "A Home meal row directly opens logging for that exact meal")
        XCTAssertTrue(app.searchFields.firstMatch.exists, "The shared sheet exposes food selection immediately")
        app.buttons["food-add-done"].tap()
        app.buttons["Nutrition page"].tap()
        app.buttons["food-home-all-meals"].tap()
        XCTAssertTrue(app.navigationBars["Nutrition"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["food-add-food"].waitForExistence(timeout: 5), "The All action opens the complete meal list in Food")
        tapBack(in: app)
        app.buttons["Nutrition page"].tap()

        app.buttons["food-home-nutrition-streak"].tap()
        XCTAssertTrue(app.navigationBars["Nutrition"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.segmentedControls["food-trend-metric"].waitForExistence(timeout: 5), "The streak opens the Food adherence history")
        tapBack(in: app)
        app.buttons["Nutrition page"].tap()

        app.buttons["food-home-easy-next-action"].tap()
        for option in ["food-option-search", "food-option-scan", "food-option-manual", "food-option-recent"] {
            XCTAssertTrue(app.buttons[option].waitForExistence(timeout: 3), "Easy Next opens one of the four approved Add Food options")
        }
    }

    func testDailySmallWidgetRegionsOpenTheirMatchingCheckInSections() throws {
        let app = launchApp()
        for id in ["habit-sleep", "habit-weight", "habit-supplements", "checkin-sleep", "checkin-weight", "checkin-supplements", "checkin-checklist"] {
            let shortcut = app.buttons[id]
            XCTAssertTrue(shortcut.waitForExistence(timeout: 10))
            XCTAssertGreaterThanOrEqual(shortcut.frame.height, 20)
            shortcut.tap()
            if id.contains("sleep") {
                XCTAssertTrue(app.buttons["sleep-journal-log"].waitForExistence(timeout: 5), "Sleep shortcut opens the real Log/Edit action")
                XCTAssertTrue(app.staticTexts["sleep-journal-date"].exists)
            } else if id.contains("weight") {
                XCTAssertTrue(app.buttons["journal-weight-save"].waitForExistence(timeout: 5))
                XCTAssertTrue(app.textFields["journal-weight-input"].exists)
            } else {
                XCTAssertTrue(app.buttons["Mark All Taken"].waitForExistence(timeout: 5))
                XCTAssertTrue(app.buttons["supplement-manage"].exists)
                XCTAssertGreaterThan(app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "routine-toggle-")).count, 0)
            }
            tapBack(in: app)
            XCTAssertTrue(shortcut.waitForExistence(timeout: 5), "One Back returns from the journal to Home")
        }
    }

    func testNextWorkoutStartActionCreatesAnActiveWorkout() throws {
        let app = launchApp()
        app.buttons["view-next-workout"].tap()
        XCTAssertTrue(app.buttons["training-start-next"].waitForExistence(timeout: 5), "View Workout opens the daily Training page with its primary action")
        tapBack(in: app)

        app.buttons["start-next-workout"].tap()
        XCTAssertTrue(app.navigationBars["Training"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Upper Body"].waitForExistence(timeout: 5), "Start Workout must create and open the scheduled program")
        XCTAssertTrue(app.descendants(matching: .any)["training-active-session"].waitForExistence(timeout: 5), "Start Workout must create an active session")
        let restTimer = app.descendants(matching: .any)["rest-timer-value"]
        XCTAssertTrue(restTimer.waitForExistence(timeout: 5), "Starting Workout opens the active session with its rest card")
        XCTAssertEqual(restTimer.label, "Ready", "A new workout starts in the Ready timer state")
        XCTAssertTrue(app.buttons["rest-duration-menu"].exists, "Default rest duration should be adjustable")
        // Leave enough time for the persistence/relaunch steps on the slower SE
        // simulator while still exercising the normal timer controls.
        app.buttons["rest-duration-menu"].tap()
        app.buttons["180 seconds"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["workout-set-table-header"].exists, "Active workout should show its five-column set table")
        let activeExerciseHeader = app.buttons.matching(
            NSPredicate(format: "identifier BEGINSWITH %@", "active-exercise-header-")
        ).firstMatch
        XCTAssertTrue(activeExerciseHeader.waitForExistence(timeout: 5), "The active workout should render its current exercise")
        XCTAssertEqual((activeExerciseHeader.value as? String)?.lowercased(), "expanded", "The current exercise must be expanded when a session starts")
        attachScreenshot(of: app, named: "Training-Active-Workout-Default-Candidate")

        let timerWeight = inputField(app, labelled: "Weight in kilograms")
        scrollToElement(timerWeight, in: app)
        XCTAssertTrue(restTimer.isHittable, "The blue rest timer stays pinned below the workout header while set rows scroll")
        XCTAssertLessThan(restTimer.frame.minY, timerWeight.frame.minY, "The timer remains above the active exercise list")
        replaceText(in: timerWeight, with: "40")
        dismissKeyboard(in: app)
        attachScreenshot(of: app, named: "Training-Active-Workout-Set-Entry-Candidate")
        let completeFirstSet = app.buttons.matching(identifier: "Mark set complete").firstMatch
        XCTAssertTrue(completeFirstSet.waitForExistence(timeout: 5), "A planned set should be available to start its configured rest timer")
        completeFirstSet.tap()
        let timerStarted = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "label != %@", "Ready"),
            object: restTimer
        )
        XCTAssertEqual(XCTWaiter.wait(for: [timerStarted], timeout: 5), .completed, "Completing a set should start its configured rest interval")
        let addTime = app.buttons["rest-add-15"]
        scrollToElement(addTime, in: app, towardTop: true)
        XCTAssertTrue(addTime.isHittable, "The timer extension control should be interactive")
        // The test fixture starts a 90-second exercise rest; extend it to 210 seconds
        // so simulator relaunch latency cannot turn this recovery test into a timer-expiry test.
        for _ in 0..<8 {
            addTime.tap()
        }
        XCTAssertNotEqual(restTimer.label, "Ready", "The timer should still be active before pausing")
        let timerToggle = app.buttons["rest-toggle"]
        XCTAssertTrue(timerToggle.waitForExistence(timeout: 5), "The rest timer needs one stable pause/resume control")
        XCTAssertTrue(timerToggle.isEnabled, "The extended rest interval should still be running before pausing")
        timerToggle.tap()
        let timerPaused = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "label == %@", "Resume rest timer"),
            object: timerToggle
        )
        XCTAssertEqual(XCTWaiter.wait(for: [timerPaused], timeout: 5), .completed, "Pausing should persist the timer state and expose Resume")
        XCTAssertEqual(timerToggle.label, "Resume rest timer")
        let pausedRemaining = restTimer.label
        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["home-widget-kcal"].waitForExistence(timeout: 10), "The app should reopen to Home after termination")
        app.buttons["Training tab"].tap()

        let resumeWorkout = app.buttons["training-active-session"]
        XCTAssertTrue(resumeWorkout.waitForExistence(timeout: 5), "A terminated app should retain a non-intrusive Resume Workout entry")
        resumeWorkout.tap()
        let recoveredTimer = app.descendants(matching: .any)["rest-timer-value"]
        XCTAssertTrue(recoveredTimer.waitForExistence(timeout: 5), "The saved in-progress session resumes from Training")
        XCTAssertEqual(recoveredTimer.label, pausedRemaining, "The paused remaining time must survive app termination")
        let resumeTimer = app.buttons["rest-toggle"]
        XCTAssertTrue(resumeTimer.waitForExistence(timeout: 5), "The recovered timer should preserve its paused state")
        XCTAssertEqual(resumeTimer.value as? String, "Paused")
        XCTAssertEqual(resumeTimer.label, "Resume rest timer")
        XCTAssertTrue(resumeTimer.isEnabled, "A paused rest interval can be resumed after relaunch")
        resumeTimer.tap()
        let timerRunning = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "label == %@", "Pause rest timer"),
            object: resumeTimer
        )
        XCTAssertEqual(XCTWaiter.wait(for: [timerRunning], timeout: 5), .completed, "The recovered timer should resume and expose Pause")
        XCTAssertEqual(resumeTimer.label, "Pause rest timer")
        XCTAssertNotEqual(recoveredTimer.label, "Ready", "The recovered timer should continue running after resume")
    }

    func testDefaultTrainingHomeShowsSplitTilesAndNavigableWorkoutCalendar() throws {
        // This isolated fixture contains eight real synthetic plan records so the
        // screenshot exercises every tile in the approved 2-column × 4-row grid.
        let app = launchApp(trainingSplitCount: 8)
        app.buttons["Training page"].tap()

        let allSplitTiles = (1...8).map { app.buttons["training-split-workout-\($0)"] }
        for tile in allSplitTiles {
            XCTAssertTrue(tile.waitForExistence(timeout: 5), "All eight synthetic workout tiles should render in the full split candidate")
        }
        let firstWorkout = app.buttons["training-split-workout-1"]
        XCTAssertTrue(firstWorkout.waitForExistence(timeout: 5), "The split widget must show a tappable numbered workout tile")
        XCTAssertGreaterThanOrEqual(firstWorkout.frame.height, 27, "Split rows should use the available four-row grid height")
        XCTAssertLessThanOrEqual(firstWorkout.frame.height, 100, "A split item must stay a compact tile instead of stretching into a nested card")
        XCTAssertTrue(firstWorkout.label.contains("Upper Body"))
        XCTAssertTrue(firstWorkout.label.localizedCaseInsensitiveContains("next scheduled"))
        XCTAssertTrue(firstWorkout.label.localizedCaseInsensitiveContains("last completed"))
        XCTAssertTrue(app.buttons["training-split-full"].exists, "The complete split remains available from the fixed-size widget")
        let monthLabel = app.staticTexts["training-calendar-month-label"]
        XCTAssertTrue(monthLabel.exists)
        let currentMonth = monthLabel.label
        app.buttons["training-calendar-next"].tap()
        XCTAssertNotEqual(monthLabel.label, currentMonth, "The in-widget calendar month control must change the displayed month")
        app.buttons["training-calendar-previous"].tap()
        XCTAssertEqual(monthLabel.label, currentMonth)

        attachScreenshot(of: app, named: "Home-Training-Default-Interactive-Candidate")
        let calendarDay = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "training-calendar-day-")).firstMatch
        XCTAssertTrue(calendarDay.waitForExistence(timeout: 5), "The compact calendar must expose tappable dates")
        calendarDay.tap()
        XCTAssertTrue(app.navigationBars["Workout Calendar"].waitForExistence(timeout: 5), "Selecting a date opens the full calendar and its session history")
        app.buttons["Done"].tap()
        firstWorkout.tap()
        app.buttons["View Workout"].tap()
        XCTAssertTrue(app.buttons["Start Upper Body"].waitForExistence(timeout: 5), "Tapping a split tile opens its workout details without changing the scheduled workout")
    }

    func testWorkoutSplitEditorSupportsReorderingExerciseSearchAndCustomExercises() throws {
        let app = launchApp()
        app.buttons["Training tab"].tap()

        openProgramManagement(in: app)
        let newWorkout = app.buttons["New workout"]
        XCTAssertTrue(newWorkout.waitForExistence(timeout: 5))
        newWorkout.tap()
        let name = app.textFields["Workout name"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        replaceText(in: name, with: "Lower Body")
        app.buttons["Create"].tap()

        let rows = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "training-template-"))
        let originalWorkout = rows.matching(NSPredicate(format: "label CONTAINS[cd] %@", "Upper Body")).firstMatch
        let createdWorkout = rows.matching(NSPredicate(format: "label CONTAINS[cd] %@", "Lower Body")).firstMatch
        scrollToElement(createdWorkout, in: app)
        XCTAssertTrue(createdWorkout.waitForExistence(timeout: 5), "The newly created workout should be saved into the active program")
        scrollToElement(originalWorkout, in: app, towardTop: true)
        XCTAssertTrue(originalWorkout.waitForExistence(timeout: 5), "Creating a workout must preserve the existing program workout")
        let firstID = originalWorkout.identifier
        let secondID = createdWorkout.identifier
        app.buttons["Edit"].tap()
        let reorderHandles = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS[cd] %@", "reorder"))
        XCTAssertGreaterThanOrEqual(reorderHandles.count, 2, "Edit mode should expose a drag handle for each workout row. UI: \(app.debugDescription)")
        attachScreenshot(of: app, named: "Training-Split-Editor-Reorder-Candidate")
        let sourceHandle = reorderHandles.element(boundBy: 0)
        let destinationRow = app.buttons[secondID]
        XCTAssertTrue(destinationRow.exists, "Both workout rows should remain in the list while editing")
        // Drop at the destination row center and hold briefly so SwiftUI's List
        // reorder interaction can settle consistently across compact and large
        // simulator screens.
        let dropPoint = destinationRow.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.85))
        sourceHandle.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
            .press(forDuration: 1.2, thenDragTo: dropPoint, withVelocity: .slow, thenHoldForDuration: 0.8)
        let reordered = XCTNSPredicateExpectation(
            predicate: NSPredicate { _, _ in rows.element(boundBy: 0).identifier == secondID },
            object: nil
        )
        XCTAssertEqual(
            XCTWaiter.wait(for: [reordered], timeout: 5),
            .completed,
            "Dragging a workout handle should update the saved split order"
        )
        XCTAssertNotEqual(rows.element(boundBy: 0).identifier, firstID)
        app.buttons["training-edit-mode"].tap()

        rows.firstMatch.tap()
        XCTAssertTrue(app.buttons["workout-template-add-exercise"].waitForExistence(timeout: 5))
        app.buttons["workout-template-add-exercise"].tap()
        XCTAssertTrue(app.navigationBars["Choose exercise"].waitForExistence(timeout: 5))
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        replaceText(in: search, with: "bench")
        let broadQueryDelivered = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@", "bench"), object: search)
        XCTAssertEqual(XCTWaiter.wait(for: [broadQueryDelivered], timeout: 10), .completed)
        XCTAssertTrue((search.value as? String)?.localizedCaseInsensitiveContains("bench") == true,
                      "The exercise search query should be accepted by the real picker")
        // Search includes descriptions: the first alphabetical bench match is
        // Band Skull Crusher (performed on a bench), not a row named Bench.
        // SE mounts only the first results while its keyboard is visible.
        let broadMatch = app.buttons["exercise-picker-result-catalog-v2-band-skull-crusher"]
        XCTAssertTrue(broadMatch.waitForExistence(timeout: 5), "Broad search must return the known description match before exact-name narrowing")
        // The expanded alphabetical catalogue virtualizes results below the fold.
        // Narrow the real query instead of assuming Flat appears in the first rows.
        search.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 5))
        let clearedSearch = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@ OR value == %@", "", search.placeholderValue ?? ""), object: search)
        XCTAssertEqual(XCTWaiter.wait(for: [clearedSearch], timeout: 5), .completed)
        search.tap()
        search.typeText("Flat barbell bench press")
        let deliveredSearch = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@", "Flat barbell bench press"), object: search)
        XCTAssertEqual(XCTWaiter.wait(for: [deliveredSearch], timeout: 10), .completed, "Every search character must be delivered before selecting a result")
        XCTAssertEqual(search.value as? String, "Flat barbell bench press")
        let result = app.descendants(matching: .any)["exercise-picker-result-builtin-2"]
        XCTAssertTrue(result.waitForExistence(timeout: 5),
                      "Search should expose the catalog's Flat barbell bench press exercise. UI: \(app.debugDescription)")
        result.tap()
        let pickerClosed = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: app.navigationBars["Choose exercise"])
        XCTAssertEqual(XCTWaiter.wait(for: [pickerClosed], timeout: 5), .completed)
        let addedExercise = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@ AND label CONTAINS[cd] %@", "planned-exercise-", "Flat barbell bench press")).firstMatch
        scrollToElement(addedExercise, in: app)
        XCTAssertTrue(addedExercise.waitForExistence(timeout: 5), "Selecting a search result must add its actual plan row, not merely leave matching text in the picker")

        app.buttons["workout-template-add-exercise"].tap()
        app.buttons["exercise-picker-create-custom"].tap()
        XCTAssertTrue(app.navigationBars["Custom exercise"].waitForExistence(timeout: 5))
        let customName = app.textFields["custom-exercise-name"]
        replaceText(in: customName, with: "QA Cable Fly")
        let customMuscle = app.textFields["custom-exercise-muscle"]
        replaceText(in: customMuscle, with: "Chest")
        let customEquipment = app.textFields["custom-exercise-equipment"]
        replaceText(in: customEquipment, with: "Cable")
        XCTAssertEqual(customName.value as? String, "QA Cable Fly", "Save the exact custom exercise name")
        XCTAssertEqual(customMuscle.value as? String, "Chest", "Save the selected muscle metadata")
        let equipmentDelivered = XCTNSPredicateExpectation(
            predicate: NSPredicate { _, _ in customEquipment.value as? String == "Cable" }, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [equipmentDelivered], timeout: 8), .completed)
        app.buttons["custom-exercise-save"].tap()
        // The native SE frame shows two saved exercises, with the second
        // below the expanded first exercise. Inspect it through real scrolling.
        scrollToElement(app.staticTexts["QA Cable Fly"], in: app)
        XCTAssertTrue(app.staticTexts["QA Cable Fly"].waitForExistence(timeout: 5), "A custom exercise should return to the persisted workout plan")

        // Open the selected catalog exercise through its stable disclosure row.
        let exerciseRow = app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier BEGINSWITH %@ AND label CONTAINS[cd] %@", "planned-exercise-", "Flat barbell bench press")
        ).firstMatch
        scrollToElement(exerciseRow, in: app, towardTop: true)
        XCTAssertTrue(exerciseRow.waitForExistence(timeout: 5), "The selected exercise has an identifiable disclosure row")
        if (exerciseRow.value as? String)?.lowercased() != "expanded" { exerciseRow.tap() }
        let sets = app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier BEGINSWITH %@", "planned-exercise-sets-")
        ).firstMatch
        scrollToElement(sets, in: app)
        XCTAssertTrue(sets.waitForExistence(timeout: 5), "The selected exercise exposes its planned set configuration")
        let increaseSets = sets.buttons["Increment"]
        if increaseSets.exists { increaseSets.tap() }
        else { sets.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap() }
        XCTAssertTrue(app.staticTexts["Sets · 4"].waitForExistence(timeout: 5), "Set-count customization should update the saved plan")

        let reps = app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier BEGINSWITH %@", "planned-exercise-reps-")
        ).firstMatch
        XCTAssertTrue(reps.waitForExistence(timeout: 5))
        let increaseReps = reps.buttons["Increment"]
        if increaseReps.exists { increaseReps.tap() }
        else { reps.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap() }
        XCTAssertTrue(app.staticTexts["Reps · 9"].waitForExistence(timeout: 5), "Rep-count customization should update the saved plan")

        let rest = app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier BEGINSWITH %@", "planned-exercise-rest-")
        ).firstMatch
        XCTAssertTrue(rest.waitForExistence(timeout: 5))
        let increaseRest = rest.buttons["Increment"]
        if increaseRest.exists { increaseRest.tap() }
        else { rest.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap() }
        XCTAssertTrue(app.staticTexts["Rest · 105s"].waitForExistence(timeout: 5), "Exercise-specific rest configuration should be retained")

        let trackingMode = app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier BEGINSWITH %@", "planned-exercise-tracking-")
        ).firstMatch
        XCTAssertTrue(trackingMode.waitForExistence(timeout: 5))
        trackingMode.tap()
        let repsOnly = app.buttons.matching(NSPredicate(format: "label == %@", "Reps only")).firstMatch
        XCTAssertTrue(repsOnly.waitForExistence(timeout: 5), "The exercise-specific tracking picker offers the configured reps-only mode")
        repsOnly.tap()

        let cableExercise = app.buttons.matching(
            NSPredicate(format: "identifier BEGINSWITH %@ AND label CONTAINS[cd] %@", "planned-exercise-", "QA Cable Fly")
        ).firstMatch
        XCTAssertTrue(cableExercise.waitForExistence(timeout: 5))
        cableExercise.press(forDuration: 1.1)
        let supersetAction = app.buttons["Superset with Flat barbell bench press"]
        XCTAssertTrue(supersetAction.waitForExistence(timeout: 5), "The adjacent exercise should offer the superset grouping action")
        supersetAction.tap()
        XCTAssertTrue((cableExercise.value as? String)?.contains("Superset") == true, "The saved workout plan should expose the grouped relationship")
        attachScreenshot(of: app, named: "Training-Superset-And-Tracking-Plan-Candidate")

        let startWorkout = app.buttons["workout-template-start"]
        scrollToElement(startWorkout, in: app, towardTop: true)
        startWorkout.tap()
        let timer = app.descendants(matching: .any)["rest-timer-value"]
        XCTAssertTrue(timer.waitForExistence(timeout: 5))
        XCTAssertEqual(timer.label, "Ready")
        let firstReps = inputField(app, labelled: "Repetitions")
        scrollToElement(firstReps, in: app)
        replaceText(in: firstReps, with: "8")
        dismissKeyboard(in: app)
        app.buttons.matching(identifier: "Mark set complete").firstMatch.tap()
        XCTAssertEqual(timer.label, "Ready", "Superset rest starts after all exercises complete the round")

        let cableHeader = app.buttons.matching(
            NSPredicate(format: "identifier BEGINSWITH %@ AND label CONTAINS[cd] %@", "active-exercise-header-", "QA Cable Fly")
        ).firstMatch
        XCTAssertTrue(cableHeader.waitForExistence(timeout: 5), "Completing the first superset member advances to its partner")
        let cableWeight = inputField(app, labelled: "Weight in kilograms")
        scrollToElement(cableWeight, in: app)
        replaceText(in: cableWeight, with: "40")
        dismissKeyboard(in: app)
        app.buttons.matching(identifier: "Mark set complete").firstMatch.tap()
        let restStarted = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label != %@", "Ready"), object: timer)
        XCTAssertEqual(XCTWaiter.wait(for: [restStarted], timeout: 5), .completed, "Finishing the round starts the configured superset rest interval")
        attachScreenshot(of: app, named: "Training-Superset-Active-Candidate")

        attachScreenshot(of: app, named: "Training-Split-Editor-Candidate")
    }

    func testProgressionSuggestionRequiresAndAppliesExplicitAcceptance() throws {
        let app = launchApp()
        app.buttons["Training tab"].tap()
        let template = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "training-cycle-card-")).firstMatch
        scrollToElement(template, in: app)
        XCTAssertTrue(template.waitForExistence(timeout: 5))
        template.tap()
        XCTAssertTrue(app.buttons["workout-template-start"].waitForExistence(timeout: 5))
        app.buttons["workout-template-start"].tap()

        // Create a real prior workout through the UI so the next session exercises the
        // same history lookup used in normal use, rather than depending on hidden seed data.
        let firstSetWeight = inputField(app, labelled: "Weight in kilograms")
        XCTAssertTrue(firstSetWeight.waitForExistence(timeout: 5))
        scrollToElement(firstSetWeight, in: app)
        replaceText(in: firstSetWeight, with: "60")
        dismissKeyboard(in: app)
        app.buttons.matching(identifier: "Mark set complete").firstMatch.tap()
        let finish = app.buttons["finish-workout"]
        XCTAssertTrue(finish.waitForExistence(timeout: 5))
        finish.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        let confirm = app.buttons.matching(identifier: "confirm-finish-workout").firstMatch
        XCTAssertTrue(confirm.waitForExistence(timeout: 5), "Saving a partially completed workout requires an explicit confirmation")
        confirm.tap()
        XCTAssertTrue(app.navigationBars["Workout saved"].waitForExistence(timeout: 5))
        app.buttons["workout-summary-done"].tap()
        tapBack(in: app)

        let nextTemplate = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "training-cycle-card-")).firstMatch
        XCTAssertTrue(nextTemplate.waitForExistence(timeout: 5))
        nextTemplate.tap()
        app.buttons["workout-template-start"].tap()

        let suggestion = app.buttons["accept-progression-suggestion"]
        scrollToElement(suggestion, in: app)
        XCTAssertTrue(suggestion.waitForExistence(timeout: 5), "The newly saved completed set should produce an optional next-session suggestion")
        let suggestedText = suggestion.label
        let suggestedLoad: Double? = {
            guard let raw = suggestedText.components(separatedBy: "·").last else { return nil }
            return Double(raw.replacingOccurrences(of: "kg", with: "").trimmingCharacters(in: .whitespaces))
        }()
        let expectedSuggestedLoad = try XCTUnwrap(suggestedLoad, "The suggestion should expose its proposed load: \(suggestedText)")
        let weight = inputField(app, labelled: "Weight in kilograms")
        scrollToElement(weight, in: app, towardTop: true)
        XCTAssertTrue(weight.exists)
        XCTAssertNotEqual(Double(String(describing: weight.value ?? "")), suggestedLoad, "Suggested load must not be applied before explicit acceptance")
        scrollToElement(suggestion, in: app)
        suggestion.tap()
        // The suggestion lives after the set rows, so bring the first set row
        // back above the pinned footer before verifying its accepted value.
        scrollToElement(weight, in: app, towardTop: true)
        XCTAssertTrue(weight.isHittable, "The current set field should scroll above the pinned workout controls")
        XCTAssertFalse(suggestion.exists, "Accepting the suggestion dismisses the optional prompt")
        let acceptedWeight = inputField(app, labelled: "Weight in kilograms")
        XCTAssertTrue(acceptedWeight.waitForExistence(timeout: 5))
        let displayedWeight = try XCTUnwrap(Double(String(describing: acceptedWeight.value ?? "").replacingOccurrences(of: ",", with: ".")))
        XCTAssertEqual(displayedWeight, expectedSuggestedLoad, accuracy: 0.01,
                       "Accepting \(suggestedText) should update the current set weight")
        attachScreenshot(of: app, named: "Training-Progression-Acceptance-Candidate")
    }

    func testWorkoutCompletionHistoryEditingAndRecentlyDeletedRecovery() throws {
        // A one-exercise fixture keeps the complete history edit/recovery flow
        // reachable on compact devices without changing the production layout.
        let app = launchApp(progressionHistory: true, singleExercise: true)
        let trainingTab = app.buttons["Training tab"]
        XCTAssertTrue(waitForHittability(of: trainingTab))
        trainingTab.tap()
        let template = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "training-cycle-card-")).firstMatch
        scrollToElement(template, in: app)
        XCTAssertTrue(template.waitForExistence(timeout: 5))
        template.tap()
        XCTAssertTrue(app.buttons["workout-template-start"].waitForExistence(timeout: 5))
        app.buttons["workout-template-start"].tap()

        let finish = app.buttons["finish-workout"]
        XCTAssertTrue(finish.waitForExistence(timeout: 5))
        let firstWeight = app.textFields["Weight in kilograms"].firstMatch
        scrollToElement(firstWeight, in: app)
        replaceText(in: firstWeight, with: "80")
        dismissKeyboard(in: app)
        app.buttons.matching(identifier: "Mark set complete").firstMatch.tap()
        XCTAssertTrue(finish.isHittable, "Finish & Save should remain reachable after set entry")
        finish.tap()
        let confirmSave = app.buttons.matching(identifier: "confirm-finish-workout").firstMatch
        XCTAssertTrue(confirmSave.waitForExistence(timeout: 5))
        confirmSave.tap()
        XCTAssertTrue(app.navigationBars["Workout saved"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Sets completed")).firstMatch.exists)
        let prSection = app.descendants(matching: .any)["workout-summary-pr-section"]
        XCTAssertTrue(prSection.waitForExistence(timeout: 5), "A completed set that beats the prior completed workout should be presented as a PR")
        attachScreenshot(of: app, named: "Training-Completion-Summary-Candidate")
        app.buttons["workout-summary-done"].tap()
        XCTAssertTrue(app.buttons["workout-template-start"].waitForExistence(timeout: 5))
        app.buttons["workout-template-start"].tap()
        let secondWeight = inputField(app, labelled: "Weight in kilograms")
        XCTAssertTrue(secondWeight.waitForExistence(timeout: 5))
        scrollToElement(secondWeight, in: app)
        replaceText(in: secondWeight, with: "85")
        dismissKeyboard(in: app)
        app.buttons.matching(identifier: "Mark set complete").firstMatch.tap()
        app.buttons["finish-workout"].tap()
        XCTAssertTrue(app.buttons.matching(identifier: "confirm-finish-workout").firstMatch.waitForExistence(timeout: 5))
        app.buttons.matching(identifier: "confirm-finish-workout").firstMatch.tap()
        XCTAssertTrue(app.navigationBars["Workout saved"].waitForExistence(timeout: 5))
        app.buttons["workout-summary-done"].tap()
        tapBack(in: app)
        XCTAssertTrue(app.navigationBars["Training"].waitForExistence(timeout: 5))
        tapBack(in: app)
        XCTAssertTrue(app.buttons["home-widget-kcal"].waitForExistence(timeout: 5))

        app.buttons["History tab"].tap()
        let reports = app.buttons["history-detailed-reports"]
        scrollToElement(reports, in: app); reports.tap()
        XCTAssertTrue(app.navigationBars["History"].waitForExistence(timeout: 5))
        let historyRows = app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH %@", "history-workout-"))
        let historyList = app.collectionViews.firstMatch
        for _ in 0..<12 where historyRows.count < 2 { historyList.swipeUp() }
        XCTAssertGreaterThanOrEqual(historyRows.count, 2, "Two workouts completed on one day must remain separate history sessions")
        let dateFormatter = DateFormatter()
        dateFormatter.calendar = Calendar.current
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.timeZone = .current
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let today = dateFormatter.string(from: .now)
        let previousDay = dateFormatter.string(from: Calendar.current.date(byAdding: .day, value: -1, to: .now)!)
        let calendarButton = app.buttons["workout-calendar-open"]
        scrollToElement(calendarButton, in: app)
        calendarButton.tap()
        XCTAssertTrue(app.staticTexts["training-calendar-month-label"].waitForExistence(timeout: 5), "Opening Workout Calendar shows its month selector")

        // Verify date grouping in the calendar itself. History rows are lazy and
        // their accessibility labels vary with the list's visible child content.
        let calendarPrevious = app.buttons["workout-calendar-\(previousDay)"]
        if !calendarPrevious.waitForExistence(timeout: 2) {
            app.buttons["Previous month"].tap()
        }
        XCTAssertTrue(calendarPrevious.waitForExistence(timeout: 5), "The prior-day calendar cell must be available")
        calendarPrevious.tap()
        let calendarSessionRows = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "calendar-workout-"))
        XCTAssertEqual(calendarSessionRows.count, 1, "The fixture has one distinct prior-day baseline workout")
        let baselineWorkoutID = String(calendarSessionRows.firstMatch.identifier.dropFirst("calendar-workout-".count))
        XCTAssertFalse(baselineWorkoutID.isEmpty)

        let calendarToday = app.buttons["workout-calendar-\(today)"]
        XCTAssertTrue(calendarToday.waitForExistence(timeout: 5))
        calendarToday.tap()
        XCTAssertEqual(calendarSessionRows.count, 2, "Calendar date drill-in shows both same-day sessions separately")
        let editedWorkoutID = String(calendarSessionRows.firstMatch.identifier.dropFirst("calendar-workout-".count))
        let retainedWorkoutID = String(calendarSessionRows.element(boundBy: 1).identifier.dropFirst("calendar-workout-".count))
        XCTAssertFalse(editedWorkoutID.isEmpty, "Capture the stable workout ID from the selected calendar session")
        XCTAssertNotEqual(editedWorkoutID, retainedWorkoutID)
        calendarSessionRows.firstMatch.tap()
        XCTAssertTrue(app.navigationBars["Upper Body"].waitForExistence(timeout: 5), "Each calendar session opens its individual editable history record")
        attachScreenshot(of: app, named: "Training-History-Detail-Candidate")

        let historyWeight = inputField(app, labelled: "history-set-weight")
        XCTAssertTrue(historyWeight.waitForExistence(timeout: 5))
        replaceText(in: historyWeight, with: "40")
        let historyReps = inputField(app, labelled: "history-set-reps")
        XCTAssertTrue(historyReps.waitForExistence(timeout: 5))
        replaceText(in: historyReps, with: "8")
        XCTAssertEqual(historyWeight.value as? String, "40", "Replacing a historical weight must not append to the old value")
        XCTAssertEqual(historyReps.value as? String, "8", "Replacing historical reps must not append to the old value")
        let completionToggles = app.buttons.matching(identifier: "history-set-complete")
        completionToggles.firstMatch.tap()
        let historicalCompletionUpdated = XCTNSPredicateExpectation(
            predicate: NSPredicate(format: "label == %@", "Mark set complete"),
            object: completionToggles.firstMatch
        )
        XCTAssertEqual(
            XCTWaiter.wait(for: [historicalCompletionUpdated], timeout: 5),
            .completed,
            "Historical set completion should update after the store publishes its edit"
        )
        dismissKeyboard(in: app)
        let notes = app.descendants(matching: .any)["history-workout-notes"]
        scrollToElement(notes, in: app)
        XCTAssertTrue(notes.waitForExistence(timeout: 5), "Workout notes remain editable in the multiline history field")
        notes.tap()
        notes.typeText("QA history edit")
        dismissKeyboard(in: app)

        // Keep the workflow on the selected calendar record. This avoids
        // depending on a lazy History row's accessibility frame after the
        // calendar sheet has dismissed while still exercising the real editor.
        let deleteWorkout = app.buttons["Delete workout"]
        scrollToElement(deleteWorkout, in: app)
        XCTAssertTrue(deleteWorkout.waitForExistence(timeout: 5), "The delete action is below the completed set and notes history")
        deleteWorkout.tap()
        app.buttons["Delete Workout"].tap()
        XCTAssertTrue(app.navigationBars["Workout Calendar"].waitForExistence(timeout: 5), "Deleting a calendar record returns to the selected date")

        let retainedCalendarSession = app.buttons["calendar-workout-\(retainedWorkoutID)"]
        XCTAssertTrue(retainedCalendarSession.waitForExistence(timeout: 5), "Deleting one same-day session keeps the other available in the calendar")
        XCTAssertEqual(
            app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "calendar-workout-")).count,
            1,
            "The selected calendar day contains only the retained completed session"
        )
        // Confirm the untouched prior-day record remains after deleting one
        // of today's sessions, then return to Today before closing the calendar.
        calendarPrevious.tap()
        XCTAssertTrue(app.buttons["calendar-workout-\(baselineWorkoutID)"].waitForExistence(timeout: 5),
                      "Deleting today's workout must preserve the prior-day record")
        calendarToday.tap()
        XCTAssertEqual(calendarSessionRows.count, 1, "Only the retained same-day session remains")
        app.navigationBars["Workout Calendar"].buttons["Done"].tap()
        XCTAssertTrue(app.navigationBars["History"].waitForExistence(timeout: 5))
        let visiblePRRows = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "history-pr-"))
        scrollToElement(visiblePRRows.firstMatch, in: app)
        XCTAssertTrue(visiblePRRows.firstMatch.waitForExistence(timeout: 5), "The retained PR must be discoverable in the lazy History list")
        XCTAssertEqual(visiblePRRows.count, 1, "The earlier retained session still appears as a PR after the newest record is edited or deleted")
        let restoreButtons = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "restore-deleted-workout-"))
        // Recently Deleted is below the charts and Training history sections.
        // Scroll the visible History list so its lazy row enters the accessibility tree.
        scrollToElement(restoreButtons.firstMatch, in: app)
        XCTAssertTrue(restoreButtons.firstMatch.waitForExistence(timeout: 5), "Deleting a workout should move it into Recently Deleted")
        XCTAssertTrue(restoreButtons.firstMatch.isHittable)
        let deletedWorkoutID = String(restoreButtons.firstMatch.identifier.dropFirst("restore-deleted-workout-".count))
        XCTAssertEqual(deletedWorkoutID, editedWorkoutID, "Recently Deleted preserves the selected record identity")
        restoreButtons.firstMatch.tap()
        XCTAssertTrue(app.navigationBars["History"].waitForExistence(timeout: 5), "Restoring a workout returns to History")
        let calendarAfterRestore = app.buttons["workout-calendar-open"]
        scrollToElement(calendarAfterRestore, in: app)
        calendarAfterRestore.tap()
        XCTAssertTrue(app.navigationBars["Workout Calendar"].waitForExistence(timeout: 5))
        calendarToday.tap()
        let restoredSameDayRows = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "calendar-workout-"))
        XCTAssertEqual(restoredSameDayRows.count, 2, "Restoring returns the deleted workout to its original calendar date")
        let restoredSessionIDs = Set((0..<restoredSameDayRows.count).map {
            String(restoredSameDayRows.element(boundBy: $0).identifier.dropFirst("calendar-workout-".count))
        })
        XCTAssertTrue(restoredSessionIDs.contains(deletedWorkoutID), "Recently Deleted restores the same workout identity")
        XCTAssertTrue(restoredSessionIDs.contains(retainedWorkoutID), "Restoration preserves the other same-day session")
        calendarPrevious.tap()
        XCTAssertTrue(app.buttons["calendar-workout-\(baselineWorkoutID)"].waitForExistence(timeout: 5),
                      "Workout restoration leaves the prior-day baseline intact")
        calendarToday.tap()
        app.navigationBars["Workout Calendar"].buttons["Done"].tap()
        XCTAssertTrue(app.navigationBars["History"].waitForExistence(timeout: 5))
        scrollToElement(visiblePRRows.firstMatch, in: app)
        XCTAssertTrue(visiblePRRows.firstMatch.waitForExistence(timeout: 5), "The retained PR row remains reachable after restoration")
        XCTAssertEqual(visiblePRRows.count, 1, "Restoration recalculates records without duplicating the retained PR")
    }

    func testProgramSwitchingPreservesIndependentRotationAndSkipAdvancesOnlyScheduledProgram() throws {
        let app = launchApp(trainingPrograms: true)
        app.buttons["Training tab"].tap()
        openProgramManagement(in: app)

        let programA = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@ AND label CONTAINS[cd] %@", "training-program-", "Program A")).firstMatch
        let programB = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@ AND label CONTAINS[cd] %@", "training-program-", "Program B")).firstMatch
        XCTAssertTrue(programA.waitForExistence(timeout: 5))
        XCTAssertTrue(programB.waitForExistence(timeout: 5))
        XCTAssertTrue(programA.label.contains("Upper Body"), "Program A begins with its first workout")
        XCTAssertTrue(programB.label.contains("Program B Workout 2"), "Program B begins at its independently stored second workout")
        attachScreenshot(of: app, named: "Training-Program-Rotations-Before-Skip-Candidate")

        app.buttons["skip-scheduled-workout"].tap()
        XCTAssertTrue(programA.label.contains("Program A Workout 2"), "Skipping advances the scheduled rotation")
        let emptyHistory = app.staticTexts["Completed workouts will appear here."]
        scrollToElement(emptyHistory, in: app)
        XCTAssertTrue(emptyHistory.exists, "Skipping must not create a completed workout")

        let firstWorkout = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@ AND label CONTAINS[cd] %@", "training-template-", "Upper Body")).firstMatch
        XCTAssertTrue(firstWorkout.waitForExistence(timeout: 5))
        scrollToElement(firstWorkout, in: app, towardTop: true)
        firstWorkout.tap()
        XCTAssertTrue(app.buttons["workout-template-start"].waitForExistence(timeout: 5))
        app.buttons["workout-template-start"].tap()
        let firstWeight = inputField(app, labelled: "Weight in kilograms")
        scrollToElement(firstWeight, in: app)
        replaceText(in: firstWeight, with: "55")
        dismissKeyboard(in: app)
        app.buttons.matching(identifier: "Mark set complete").firstMatch.tap()
        app.buttons["finish-workout"].tap()
        XCTAssertTrue(app.buttons.matching(identifier: "confirm-finish-workout").firstMatch.waitForExistence(timeout: 5))
        app.buttons.matching(identifier: "confirm-finish-workout").firstMatch.tap()
        XCTAssertTrue(app.navigationBars["Workout saved"].waitForExistence(timeout: 5))
        app.buttons["workout-summary-done"].tap()
        tapBack(in: app)
        if !app.navigationBars["Manage Program"].exists { openProgramManagement(in: app) }
        scrollToElement(programA, in: app, towardTop: true)
        XCTAssertTrue(programA.waitForExistence(timeout: 5))
        XCTAssertTrue(programA.label.contains("Program A Workout 2"), "Completing an out-of-order workout records history without advancing the scheduled workout")

        scrollToElement(programB, in: app, towardTop: true)
        programB.tap()
        XCTAssertTrue(programB.label.contains("Program B Workout 2"), "Switching programs preserves that program's rotation")
        programA.tap()
        XCTAssertTrue(programA.label.contains("Program A Workout 2"), "Returning to Program A preserves its advanced position")
        scrollToElement(programB, in: app, towardTop: true)
        programB.tap()
        XCTAssertTrue(programB.label.contains("Program B Workout 2"), "Switching away and back does not reset Program B")
        attachScreenshot(of: app, named: "Training-Program-Rotations-After-Skip-Candidate")
    }

    func testProgressionSuggestionCanBeDeclinedWithoutChangingPlannedLoad() throws {
        let app = launchApp(progressionHistory: true)
        app.buttons["Training tab"].tap()
        let template = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "training-cycle-card-")).firstMatch
        scrollToElement(template, in: app)
        XCTAssertTrue(template.waitForExistence(timeout: 5))
        template.tap()
        app.buttons["workout-template-start"].tap()

        let suggestion = app.buttons["decline-progression-suggestion"]
        scrollToElement(suggestion, in: app)
        XCTAssertTrue(suggestion.waitForExistence(timeout: 5), "A prior completed workout should create an optional suggestion")
        let weight = app.textFields.matching(NSPredicate(format: "identifier BEGINSWITH %@", "workout-set-weight-")).firstMatch
        scrollToElement(weight, in: app, towardTop: true)
        XCTAssertTrue(weight.waitForExistence(timeout: 5), "The same planned set must be observed before and after declining")
        let stableWeightID = weight.identifier
        let before = String(describing: weight.value ?? "")

        scrollToElement(suggestion, in: app)
        suggestion.tap()
        XCTAssertFalse(app.buttons["accept-progression-suggestion"].exists, "Declining removes the suggestion for this active workout")
        let sameWeightField = app.textFields[stableWeightID]
        scrollToElement(sameWeightField, in: app, towardTop: true)
        XCTAssertTrue(sameWeightField.exists, "Declining retains the same set control for further editing")
        XCTAssertEqual(String(describing: sameWeightField.value ?? ""), before, "Declining must not change the actual set load")
        XCTAssertFalse(before.isEmpty, "The test captures the set before declining; store-level tests assert that decline never writes the suggested load")
        attachScreenshot(of: app, named: "Training-Progression-Declined-Candidate")
    }

    func testFoodManualEntryOptionsHistoryCorrectionAndRecovery() throws {
        let app = launchApp()
        app.buttons["Food tab"].tap()
        XCTAssertTrue(app.navigationBars["Nutrition"].waitForExistence(timeout: 5))
        let dateKey = app.staticTexts["food-date-key"]
        XCTAssertTrue(dateKey.waitForExistence(timeout: 5))
        let originalDate = dateKey.label

        // Exercise the compact system date picker itself, not only swipe and arrow navigation.
        let foodDatePicker = app.descendants(matching: .any)["food-day-picker"].firstMatch
        XCTAssertTrue(foodDatePicker.waitForExistence(timeout: 5), "Food must expose its calendar date picker")
        let pickerTarget = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        let monthDay = pickerTarget.formatted(.dateTime.month(.wide).day())
        foodDatePicker.tap()
        let calendarDay = app.buttons.matching(NSPredicate(format: "label CONTAINS[cd] %@", monthDay)).firstMatch
        XCTAssertTrue(calendarDay.waitForExistence(timeout: 5), "The compact date picker should expose the selected month’s day buttons")
        calendarDay.tap()
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "en_CA_POSIX")
        dateFormatter.timeZone = .current
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let pickerSelectedKey = dateFormatter.string(from: pickerTarget)
        let pickerSelectedDate = app.staticTexts.matching(NSPredicate(
            format: "identifier == %@ AND label == %@", "food-date-key", pickerSelectedKey
        )).firstMatch
        XCTAssertTrue(pickerSelectedDate.waitForExistence(timeout: 5), "Selecting a date in the compact picker changes the food log date")
        app.buttons["food-day-next"].tap()
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(
            format: "identifier == %@ AND label == %@", "food-date-key", originalDate
        )).firstMatch.waitForExistence(timeout: 5), "The date picker’s selection remains navigable with the day arrows")

        let swipeArea = app.descendants(matching: .any)["food-macro-swipe-area"].firstMatch
        XCTAssertTrue(swipeArea.waitForExistence(timeout: 5))
        swipeArea.swipeLeft()
        let advancedDate = app.staticTexts.matching(NSPredicate(
            format: "identifier == %@ AND label != %@", "food-date-key", originalDate
        )).firstMatch
        XCTAssertTrue(advancedDate.waitForExistence(timeout: 5), "A right-to-left swipe should select the next food date")
        app.buttons["food-day-previous"].tap()
        let previousDateRestored = app.staticTexts.matching(NSPredicate(
            format: "identifier == %@ AND label == %@", "food-date-key", originalDate
        )).firstMatch
        XCTAssertTrue(previousDateRestored.waitForExistence(timeout: 5), "Previous-day action returns to the selected log date")

        let addFood = app.buttons["food-add-food"]
        scrollToElement(addFood, in: app)
        XCTAssertTrue(addFood.waitForExistence(timeout: 5))
        addFood.tap()
        for option in ["food-option-search", "food-option-scan", "food-option-manual", "food-option-recent"] {
            XCTAssertTrue(app.buttons[option].waitForExistence(timeout: 3), "Add Food must retain the four approved entry options")
        }
        app.buttons.matching(identifier: "food-option-search").firstMatch.tap()
        XCTAssertTrue(app.navigationBars["Search Foods"].waitForExistence(timeout: 5))
        let foodSearch = app.searchFields.firstMatch
        XCTAssertTrue(foodSearch.waitForExistence(timeout: 5))
        foodSearch.tap()
        foodSearch.typeText("QA breakfast")
        XCTAssertTrue(app.buttons["food-search-online"].waitForExistence(timeout: 3), "Remote search is explicit so typing does not exceed provider request limits")
        let searchResult = app.buttons["food-search-result-qa-breakfast"]
        XCTAssertTrue(searchResult.waitForExistence(timeout: 5), "Search should show a saved local food before remote results arrive")
        searchResult.tap()
        XCTAssertTrue(app.navigationBars["Choose quantity"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["food-confirm-log"].isEnabled, "The quantity step requires confirmation before adding a food")
        app.buttons["food-confirm-log"].tap()
        XCTAssertTrue(app.navigationBars["Search Foods"].waitForExistence(timeout: 5), "Search stays open so another item can be logged")
        dismissKeyboard(in: app)
        if app.buttons["Cancel"].exists { app.buttons["Cancel"].tap() }
        app.buttons["food-add-done"].tap()
        XCTAssertTrue(app.navigationBars["Nutrition"].waitForExistence(timeout: 5), "Done returns to the selected Food day")

        scrollToElement(addFood, in: app)
        addFood.tap()
        XCTAssertTrue(app.buttons.matching(identifier: "food-option-manual").firstMatch.waitForExistence(timeout: 3))
        app.buttons.matching(identifier: "food-option-manual").firstMatch.tap()
        XCTAssertTrue(app.navigationBars["Manual Entry"].waitForExistence(timeout: 5))
        replaceText(in: app.textFields["manual-food-name"], with: "QA Manual Oats")
        replaceText(in: app.textFields["manual-food-calories"], with: "380")
        replaceText(in: app.textFields["manual-food-protein"], with: "13")
        replaceText(in: app.textFields["manual-food-carbohydrates"], with: "68")
        replaceText(in: app.textFields["manual-food-fat"], with: "7")
        dismissKeyboard(in: app)
        app.buttons["manual-food-save"].tap()
        XCTAssertTrue(app.buttons["food-confirm-log"].waitForExistence(timeout: 5), "Creating a definition must still require consumed-quantity confirmation")
        let manualAmount = app.textFields["food-quantity"]
        replaceText(in: manualAmount, with: "50")
        XCTAssertEqual(manualAmount.value as? String, "50", "Consumed quantity is replaced in the shared sheet, preserving the 100 g nutrition definition")
        app.buttons["food-confirm-log"].tap()
        XCTAssertTrue(app.buttons["food-quick-undo"].waitForExistence(timeout: 5), "The confirmed manual quantity can be undone without leaving the shared sheet")
        app.buttons["food-add-done"].tap()
        XCTAssertTrue(app.navigationBars["Nutrition"].waitForExistence(timeout: 5), "Done returns to the selected Food day")

        let foodTotal = app.staticTexts["food-calories-total"]
        scrollToElement(foodTotal, in: app, towardTop: true)
        XCTAssertTrue(foodTotal.waitForExistence(timeout: 5))
        XCTAssertEqual(foodTotal.label.replacingOccurrences(of: ",", with: ""), "1090", "A confirmed 450 kcal search result plus 190 kcal from a 50 g manual entry should add to the 450 kcal fixture")
        attachScreenshot(of: app, named: "Food-Nutrition-Home-Candidate")
        let foodHistory = app.buttons["food-history-link"]
        scrollToElement(foodHistory, in: app)
        XCTAssertTrue(foodHistory.waitForExistence(timeout: 5))
        foodHistory.tap()
        XCTAssertTrue(app.descendants(matching: .any)["food-history-screen"].waitForExistence(timeout: 5), "Food History navigation opens the persistent record screen")
        XCTAssertTrue(app.navigationBars["Food History"].waitForExistence(timeout: 5), "Food History retains its visible title")
        let historyRow = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "food-history-")).firstMatch
        XCTAssertTrue(historyRow.waitForExistence(timeout: 5), "Food History exposes the saved record row")
        attachScreenshot(of: app, named: "Food-History-Candidate")
        historyRow.tap()
        XCTAssertTrue(app.navigationBars["Edit food entry"].waitForExistence(timeout: 5))
        attachScreenshot(of: app, named: "Food-History-Edit-Candidate")
        let calories = app.textFields["food-log-calories"]
        XCTAssertTrue(calories.waitForExistence(timeout: 5))
        replaceText(in: calories, with: "200")
        app.buttons["food-log-edit-save"].tap()
        XCTAssertTrue(app.navigationBars["Food History"].waitForExistence(timeout: 5))

        let editedRow = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "food-history-")).firstMatch
        XCTAssertTrue(editedRow.label.contains("200 kcal"), "The historical nutrition correction should be reflected in the saved row")
        let deletedFoodID = String(editedRow.identifier.dropFirst("food-history-".count))
        XCTAssertFalse(deletedFoodID.isEmpty, "Capture the stable food-entry identity before deletion")
        editedRow.swipeLeft()
        app.buttons["Delete"].tap()
        // Verify the delete through the durable soft-delete destination rather
        // than querying the same recycled List row immediately after mutation.
        tapBack(in: app)
        app.buttons["Nutrition options"].tap()
        let recentlyDeleted = app.buttons["food-recently-deleted-link"]
        scrollToElement(recentlyDeleted, in: app)
        recentlyDeleted.tap()
        XCTAssertTrue(app.navigationBars["Recently Deleted"].waitForExistence(timeout: 5), app.debugDescription)
        attachScreenshot(of: app, named: "Food-Recently-Deleted-Candidate")
        let restore = app.buttons["restore-food-\(deletedFoodID)"]
        XCTAssertTrue(restore.waitForExistence(timeout: 5), "Recently Deleted should retain the same food entry")
        restore.tap()
        XCTAssertFalse(restore.exists, "Restoring removes the food record from Recently Deleted")
        tapBack(in: app)
        let history = app.buttons["food-history-link"]
        scrollToElement(history, in: app)
        history.tap()
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label CONTAINS[cd] %@", "QA Manual Oats")).firstMatch.waitForExistence(timeout: 5), "Restored food entry returns to Food History")
        tapBack(in: app)
        let addAgain = app.buttons["food-add-food"]
        scrollToElement(addAgain, in: app, towardTop: true)
        addAgain.tap()
        app.buttons.matching(identifier: "food-option-scan").firstMatch.tap()
        XCTAssertTrue(app.navigationBars["Scan Barcode"].waitForExistence(timeout: 5))
        app.buttons["barcode-manual-fallback"].tap()
        XCTAssertTrue(app.navigationBars["Manual Entry"].waitForExistence(timeout: 5), "Barcode entry always offers a safe manual fallback")
        attachScreenshot(of: app, named: "Food-Barcode-Manual-Fallback-Candidate")
    }

    func testFoodTargetsHydrationFavoritesRecentsAndRecipeWorkflow() throws {
        let app = launchApp()
        app.buttons["Food tab"].tap()
        XCTAssertTrue(app.navigationBars["Nutrition"].waitForExistence(timeout: 5))

        let metricPicker = app.segmentedControls["food-trend-metric"]
        scrollToElement(metricPicker, in: app)
        XCTAssertTrue(metricPicker.waitForExistence(timeout: 5))
        for metric in ["Calories", "Protein", "Carbs", "Fats"] {
            metricPicker.buttons[metric].tap()
            let chart = app.descendants(matching: .any)["food-seven-day-chart"]
            XCTAssertTrue(chart.exists, "The seven-day chart remains available for the \(metric.lowercased()) view")
            XCTAssertTrue(chart.label.contains(metric), "The selected \(metric.lowercased()) metric is reflected in the chart")
        }

        app.buttons["Nutrition options"].tap()
        XCTAssertTrue(app.buttons["food-targets"].waitForExistence(timeout: 5))
        app.buttons["food-targets"].tap()
        XCTAssertTrue(app.navigationBars["Nutrition targets"].waitForExistence(timeout: 5))
        replaceText(in: app.textFields["nutrition-target-calories"], with: "2200")
        replaceText(in: app.textFields["nutrition-target-protein"], with: "160")
        dismissKeyboard(in: app)
        app.navigationBars["Nutrition targets"].buttons["Save"].tap()
        XCTAssertTrue(app.navigationBars["Nutrition"].waitForExistence(timeout: 5), "Saving targets returns to Food before hydration controls are used")

        let foodBack = app.navigationBars["Nutrition"].buttons.firstMatch
        XCTAssertTrue(foodBack.waitForExistence(timeout: 5))
        foodBack.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        XCTAssertTrue(app.buttons["Nutrition page"].waitForExistence(timeout: 5))
        app.buttons["Nutrition page"].tap()
        app.buttons["food-home-water-250"].tap()
        app.buttons["food-home-water-log"].tap()
        XCTAssertTrue(app.navigationBars["Hydration"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.descendants(matching: .any)["hydration-progress-ring"].label, "Water, 250 milliliters, goal not set", "Food Home quick logging preserves the exact intake and unset goal")
        tapBack(in: app, expectingTitle: "Nutrition")

        let waterQuickAdd = app.buttons["water-quick-500"]
        scrollToElement(waterQuickAdd, in: app)
        XCTAssertTrue(waterQuickAdd.waitForExistence(timeout: 5))
        waterQuickAdd.tap()
        scrollToElement(app.staticTexts["food-water-total"], in: app, towardTop: true)
        XCTAssertTrue(app.staticTexts["food-water-total"].label.contains("750 mL"))
        let customWater = app.buttons["water-custom-entry"]
        XCTAssertTrue(customWater.waitForExistence(timeout: 5))
        customWater.tap()
        XCTAssertTrue(app.navigationBars["Add water"].waitForExistence(timeout: 5))
        let customAmount = app.textFields["water-entry-amount"]
        replaceText(in: customAmount, with: "375")
        dismissKeyboard(in: app)
        app.navigationBars["Add water"].buttons["Save"].tap()
        scrollToElement(app.staticTexts["food-water-total"], in: app, towardTop: true)
        XCTAssertTrue(app.staticTexts["food-water-total"].label.contains("1125 mL"), "Custom hydration is added to the persisted daily total")
        let waterGoalEdit = app.buttons["water-goal-edit"]
        scrollToElement(waterGoalEdit, in: app)
        waterGoalEdit.tap()
        XCTAssertTrue(app.navigationBars["Water goal"].waitForExistence(timeout: 5))
        let waterGoalAmount = app.textFields["water-goal-amount"]
        replaceText(in: waterGoalAmount, with: "23000")
        XCTAssertFalse(app.navigationBars["Water goal"].buttons["Save"].isEnabled, "Invalid water goals cannot be saved silently")
        replaceText(in: waterGoalAmount, with: "2300")
        dismissKeyboard(in: app)
        app.navigationBars["Water goal"].buttons["Save"].tap()
        scrollToElement(app.staticTexts["food-water-total"], in: app, towardTop: true)
        XCTAssertTrue(app.staticTexts["food-water-total"].label.contains("of 2300 mL"))

        let createRecipe = app.buttons["food-create-recipe"]
        for _ in 0..<5 where !createRecipe.exists { app.swipeUp() }
        XCTAssertTrue(createRecipe.waitForExistence(timeout: 5))
        createRecipe.tap()
        XCTAssertTrue(app.navigationBars["Recipe Builder"].waitForExistence(timeout: 5))
        replaceText(in: app.textFields["recipe-name"], with: "QA breakfast bowl")
        dismissKeyboard(in: app)
        app.buttons["recipe-add-ingredient"].tap()
        let ingredientSearch = app.searchFields.firstMatch
        XCTAssertTrue(ingredientSearch.waitForExistence(timeout: 5))
        ingredientSearch.tap(); ingredientSearch.typeText("QA breakfast")
        let ingredient = app.buttons["recipe-food-qa-breakfast"]
        XCTAssertTrue(ingredient.waitForExistence(timeout: 5))
        ingredient.tap()
        XCTAssertTrue(app.navigationBars["Ingredient amount"].waitForExistence(timeout: 5))
        app.navigationBars["Ingredient amount"].buttons["Add"].tap()
        XCTAssertTrue(app.buttons["recipe-save"].isEnabled)
        app.buttons["recipe-save"].tap()

        let addFoodForRecipeSearch = app.buttons["food-add-food"]
        XCTAssertTrue(app.navigationBars["Nutrition"].waitForExistence(timeout: 5), "Saving a recipe returns to the Food log")
        scrollToElement(addFoodForRecipeSearch, in: app, towardTop: true)
        addFoodForRecipeSearch.tap()
        app.buttons.matching(identifier: "food-option-search").firstMatch.tap()
        XCTAssertTrue(app.navigationBars["Search Foods"].waitForExistence(timeout: 5))
        let recipeSearch = app.searchFields.firstMatch
        recipeSearch.tap()
        recipeSearch.typeText("QA breakfast bowl")
        let recipeSearchResult = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@ AND label CONTAINS[cd] %@", "food-search-result-recipe-", "QA breakfast bowl")).firstMatch
        XCTAssertTrue(recipeSearchResult.waitForExistence(timeout: 5), "Saved recipes are available from food search before they are logged")
        let recipeFavorite = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "food-favorite-recipe-")).firstMatch
        recipeFavorite.tap()
        dismissKeyboard(in: app)
        let recipeFavorites = app.switches["food-favorites-filter"]
        scrollToElement(recipeFavorites, in: app, towardTop: true)
        XCTAssertTrue(recipeFavorites.waitForExistence(timeout: 5))
        recipeFavorites.tap()
        XCTAssertTrue(recipeSearchResult.exists, "Saved recipes can be favorited independently of the Recent Foods list")
        dismissKeyboard(in: app)
        if app.buttons["Cancel"].exists { app.buttons["Cancel"].tap() }
        app.buttons["food-add-done"].tap()
        XCTAssertTrue(app.navigationBars["Nutrition"].waitForExistence(timeout: 5))

        let caloriesTotal = app.staticTexts["food-calories-total"]
        scrollToElement(caloriesTotal, in: app, towardTop: true)
        XCTAssertTrue(caloriesTotal.waitForExistence(timeout: 5))
        let caloriesBeforeRecipe = Int(caloriesTotal.label) ?? 0
        let logRecipe = app.buttons.matching(NSPredicate(format: "label CONTAINS[cd] %@", "Log QA breakfast bowl")).firstMatch
        scrollToElement(logRecipe, in: app)
        XCTAssertTrue(logRecipe.waitForExistence(timeout: 5))
        logRecipe.tap()
        XCTAssertTrue(app.buttons["food-confirm-log"].waitForExistence(timeout: 5), "Recipes use the same explicit portion confirmation")
        XCTAssertEqual(app.textFields["food-quantity"].value as? String, "1")
        app.buttons["food-confirm-log"].tap()
        scrollToElement(caloriesTotal, in: app, towardTop: true)
        XCTAssertTrue(caloriesTotal.waitForExistence(timeout: 5))
        let expectedRecipeTotal = String(caloriesBeforeRecipe + 450)
        let recipeAdded = app.staticTexts.matching(NSPredicate(
            format: "identifier == %@ AND label == %@", "food-calories-total", expectedRecipeTotal
        )).firstMatch
        XCTAssertTrue(recipeAdded.waitForExistence(timeout: 5), "Logging one recipe serving adds its calculated 450 kcal without rewriting the source food")

        let addFood = app.buttons["food-add-food"]
        scrollToElement(addFood, in: app)
        addFood.tap()
        app.buttons.matching(identifier: "food-option-search").firstMatch.tap()
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        search.tap()
        search.typeText("QA breakfast")
        let result = app.buttons["food-search-result-qa-breakfast"]
        XCTAssertTrue(result.waitForExistence(timeout: 5))
        app.buttons["food-favorite-qa-breakfast"].tap()
        dismissKeyboard(in: app)
        let savedFoodFavorites = app.switches["food-favorites-filter"]
        scrollToElement(savedFoodFavorites, in: app, towardTop: true)
        XCTAssertTrue(savedFoodFavorites.waitForExistence(timeout: 5))
        savedFoodFavorites.tap()
        XCTAssertTrue(result.exists, "Favorites are a search filter, not a fifth Add Food option")
        dismissKeyboard(in: app)
        if app.buttons["Cancel"].exists { app.buttons["Cancel"].tap() }
        app.buttons["food-add-done"].tap()

        scrollToElement(addFood, in: app)
        addFood.tap()
        app.buttons.matching(identifier: "food-option-recent").firstMatch.tap()
        XCTAssertTrue(app.navigationBars["Recent Foods"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["food-search-result-qa-breakfast"].waitForExistence(timeout: 5))
        let recentSearch = app.searchFields.firstMatch
        XCTAssertTrue(recentSearch.waitForExistence(timeout: 5))
        recentSearch.tap(); recentSearch.typeText("no-such-saved-food")
        XCTAssertFalse(app.buttons["food-search-result-qa-breakfast"].exists, "Recent Foods applies the local search query")
        recentSearch.tap()
        let clearRecentSearch = recentSearch.buttons["Clear text"]
        XCTAssertTrue(clearRecentSearch.waitForExistence(timeout: 3))
        clearRecentSearch.tap()
        recentSearch.typeText("QA breakfast")
        XCTAssertEqual(recentSearch.value as? String, "QA breakfast", "Replace the full query rather than inserting at a restored cursor position")
        dismissKeyboard(in: app)
        XCTAssertTrue(app.buttons["food-search-result-qa-breakfast"].waitForExistence(timeout: 5), "Matching logged foods return when the query changes")
        attachScreenshot(of: app, named: "Food-Recipe-Hydration-Targets-Candidate")
        app.navigationBars["Recent Foods"].buttons["Done"].tap()
        XCTAssertTrue(app.navigationBars["Nutrition"].waitForExistence(timeout: 5))
        let recipeRow = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "log-recipe-")).firstMatch
        scrollToElement(recipeRow, in: app)
        XCTAssertTrue(recipeRow.waitForExistence(timeout: 5))
        recipeRow.press(forDuration: 1.2)
        let deleteRecipe = app.buttons["Delete recipe"]
        XCTAssertTrue(deleteRecipe.waitForExistence(timeout: 5))
        deleteRecipe.tap()
        app.buttons["Nutrition options"].tap()
        let recentlyDeleted = app.buttons["food-recently-deleted-link"]
        scrollToElement(recentlyDeleted, in: app)
        recentlyDeleted.tap()
        XCTAssertTrue(app.navigationBars["Recently Deleted"].waitForExistence(timeout: 5), app.debugDescription)
        let restoreRecipe = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "restore-recipe-")).firstMatch
        XCTAssertTrue(restoreRecipe.waitForExistence(timeout: 5), "Saved recipes remain recoverable after deletion")
        restoreRecipe.tap()
        XCTAssertFalse(restoreRecipe.exists)
    }

    func testFoodCopyAddAndReplaceUsesSelectedDateAndMatchingMeal() throws {
        let app = launchApp()
        app.buttons["Food tab"].tap()
        XCTAssertTrue(app.navigationBars["Nutrition"].waitForExistence(timeout: 5))
        let foodDate = app.staticTexts["food-date-key"]
        XCTAssertTrue(foodDate.waitForExistence(timeout: 5))
        let today = foodDate.label
        app.buttons["food-day-previous"].tap()
        let updatedFoodDate = app.staticTexts.matching(NSPredicate(
            format: "identifier == %@ AND label != %@", "food-date-key", today
        )).firstMatch
        XCTAssertTrue(updatedFoodDate.waitForExistence(timeout: 5), "Previous-day control selects the prior date before logging")
        XCTAssertTrue(app.staticTexts["No calorie target"].waitForExistence(timeout: 5), "The historical day has no recorded calorie target")

        app.buttons["Nutrition options"].tap()
        app.buttons["Manage meals"].tap()
        let addMeal = app.buttons["manage-add-meal"]
        scrollToElement(addMeal, in: app)
        addMeal.tap()
        app.navigationBars["Manage meals"].buttons["Done"].tap()
        let copyMeal = app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH %@", "Meal 4")).firstMatch
        scrollToElement(copyMeal, in: app)
        copyMeal.tap()
        let addToMeal = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@ AND label == %@", "add-to-meal-", "Add food to Meal 4")).firstMatch
        scrollToElement(addToMeal, in: app)
        XCTAssertTrue(addToMeal.waitForExistence(timeout: 5))
        let mealAddIdentifier = addToMeal.identifier
        addToMeal.tap()

        func logFixtureFoodIntoOpenMeal() {
            XCTAssertTrue(app.navigationBars["Search Foods"].waitForExistence(timeout: 5))
            let search = app.searchFields.firstMatch
            XCTAssertTrue(search.waitForExistence(timeout: 5))
            search.tap()
            search.typeText("QA breakfast")
            let result = app.buttons["food-search-result-qa-breakfast"]
            XCTAssertTrue(result.waitForExistence(timeout: 5))
            result.tap()
            XCTAssertTrue(app.buttons["food-confirm-log"].waitForExistence(timeout: 5))
            app.buttons["food-confirm-log"].tap()
            XCTAssertTrue(app.navigationBars["Search Foods"].waitForExistence(timeout: 5), "Confirmed items leave the picker available for additional entries")
            dismissKeyboard(in: app)
            if app.buttons["Cancel"].exists { app.buttons["Cancel"].tap() }
            app.buttons["food-add-done"].tap()
            XCTAssertTrue(app.navigationBars["Nutrition"].waitForExistence(timeout: 5), "Done closes Food search and returns to the selected log date")
        }
        logFixtureFoodIntoOpenMeal()
        scrollToElement(foodDate, in: app, towardTop: true)
        XCTAssertNotEqual(foodDate.label, today, "Food added to the prior selected day must remain attached to that date")

        let nextFoodDay = app.buttons["food-day-next"]
        scrollToElement(nextFoodDay, in: app, towardTop: true)
        nextFoodDay.tap()
        let returnedToToday = app.staticTexts.matching(NSPredicate(
            format: "identifier == %@ AND label == %@", "food-date-key", today
        )).firstMatch
        XCTAssertTrue(returnedToToday.waitForExistence(timeout: 5), "The date controls remain usable after returning from the food-entry sheet")
        XCTAssertEqual(app.staticTexts["food-calories-total"].label, "450", "The source day's entry is saved separately from today's food log")
        let addToDestinationMeal = app.buttons[mealAddIdentifier]
        scrollToElement(addToDestinationMeal, in: app)
        XCTAssertTrue(addToDestinationMeal.waitForExistence(timeout: 5), "The same expanded meal remains available after changing the log date")
        addToDestinationMeal.tap()
        logFixtureFoodIntoOpenMeal()
        scrollToElement(app.staticTexts["food-calories-total"], in: app, towardTop: true)
        XCTAssertEqual(app.staticTexts["food-calories-total"].label, "900", "The destination has an unrelated Meal 1 entry and a matching Meal 4 entry")
        app.buttons["Nutrition options"].tap()
        let copy = app.buttons["food-copy-meals"]
        scrollToElement(copy, in: app)
        copy.tap()
        XCTAssertTrue(app.navigationBars["Copy meals"].waitForExistence(timeout: 5))
        scrollToElement(app.buttons["copy-food-add"], in: app)
        app.buttons["copy-food-add"].tap()
        app.swipeUp()
        let copyStatus = app.staticTexts["copy-food-status"]
        XCTAssertTrue(copyStatus.waitForExistence(timeout: 5))
        XCTAssertTrue(copyStatus.label.contains("Copied 1 food entries"))
        XCTAssertEqual(copyStatus.label, "Copied 1 food entries to \(today).")
        scrollToElement(app.buttons["copy-food-replace"], in: app)
        app.buttons["copy-food-replace"].tap()
        XCTAssertEqual(app.staticTexts["copy-food-status"].label, "Copied 1 food entries to \(today).")
        attachScreenshot(of: app, named: "Food-Copy-Add-Replace-Candidate")
        app.navigationBars["Copy meals"].buttons["Done"].tap()
        let destinationCalories = app.staticTexts["food-calories-total"]
        scrollToElement(destinationCalories, in: app, towardTop: true)
        XCTAssertEqual(destinationCalories.label, "900", "Replace swaps matching Meal 4 entries while preserving the unrelated Meal 1 log")
    }

    func testWaterHistoryCanBeDeletedAndRestoredThroughRecentlyDeleted() throws {
        let app = launchApp()
        app.buttons["Food tab"].tap()
        XCTAssertTrue(app.navigationBars["Nutrition"].waitForExistence(timeout: 5))
        let customEntry = app.buttons["water-custom-entry"]
        scrollToElement(customEntry, in: app)
        customEntry.tap()
        XCTAssertTrue(app.navigationBars["Add water"].waitForExistence(timeout: 5))
        replaceText(in: app.textFields["water-entry-amount"], with: "375")
        dismissKeyboard(in: app)
        app.navigationBars["Add water"].buttons["Save"].tap()
        XCTAssertTrue(app.navigationBars["Nutrition"].waitForExistence(timeout: 5))
        scrollToElement(app.staticTexts["food-water-total"], in: app, towardTop: true)
        XCTAssertTrue(app.staticTexts["food-water-total"].label.contains("375 mL"), "Custom hydration amount is persisted to the selected log date")
        let quickAdd = app.buttons["water-quick-500"]
        scrollToElement(quickAdd, in: app)
        quickAdd.tap()
        scrollToElement(app.staticTexts["food-water-total"], in: app, towardTop: true)
        XCTAssertTrue(app.staticTexts["food-water-total"].label.contains("875 mL"))
        let history = app.buttons["food-hydration-history"]
        scrollToElement(history, in: app); XCTAssertTrue(history.isHittable); history.tap()
        XCTAssertTrue(app.navigationBars["Hydration"].waitForExistence(timeout: 5))
        let waterEntry = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@ AND label CONTAINS %@", "water-history-", "500 mL")).firstMatch
        scrollToElement(waterEntry, in: app)
        XCTAssertTrue(waterEntry.waitForExistence(timeout: 5))
        waterEntry.tap()
        XCTAssertTrue(app.navigationBars["Edit water"].waitForExistence(timeout: 5))
        app.buttons["Delete water entry"].tap()
        XCTAssertTrue(app.navigationBars["Hydration"].waitForExistence(timeout: 5))
        tapBack(in: app, expectingTitle: "Nutrition")
        XCTAssertTrue(app.navigationBars["Nutrition"].waitForExistence(timeout: 5))
        scrollToElement(app.staticTexts["food-water-total"], in: app, towardTop: true)
        XCTAssertTrue(app.staticTexts["food-water-total"].label.contains("375 mL"), "Deleting a history entry removes only the selected amount")

        app.buttons["Nutrition options"].tap()
        let recentlyDeleted = app.buttons["food-recently-deleted-link"]
        scrollToElement(recentlyDeleted, in: app)
        recentlyDeleted.tap()
        XCTAssertTrue(app.navigationBars["Recently Deleted"].waitForExistence(timeout: 5), app.debugDescription)
        let restore = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "restore-water-")).firstMatch
        XCTAssertTrue(restore.waitForExistence(timeout: 5), "Deleted water entries remain recoverable for 30 days")
        restore.tap()
        XCTAssertFalse(restore.exists, "Restored water entry leaves Recently Deleted")
        tapBack(in: app, expectingTitle: "Nutrition")
        let total = app.staticTexts["food-water-total"]
        scrollToElement(total, in: app, towardTop: true)
        XCTAssertTrue(total.label.contains("875 mL"), "Restoration recomputes the original total without duplicating either record")
        app.terminate(); app.launch()
        XCTAssertTrue(app.buttons["Food tab"].waitForExistence(timeout: 15)); app.buttons["Food tab"].tap()
        scrollToElement(total, in: app)
        XCTAssertTrue(total.label.contains("875 mL"), "Restored hydration persists across relaunch")
    }

    private func inputField(_ app: XCUIApplication, labelled label: String) -> XCUIElement {
        let stablePrefix: String
        switch label {
        case "Weight in kilograms": stablePrefix = "workout-set-weight-"
        case "Repetitions": stablePrefix = "workout-set-reps-"
        case "history-set-weight": stablePrefix = "history-set-weight"
        case "history-set-reps": stablePrefix = "history-set-reps"
        default: stablePrefix = label
        }
        let matching = app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier == %@ OR identifier BEGINSWITH %@ OR label CONTAINS[cd] %@", label, stablePrefix, label)
        )
        return matching.firstMatch
    }

    private func tapBack(in app: XCUIApplication, expectingTitle: String? = nil) {
        var foregroundBar: XCUIElement?
        var foregroundButton: XCUIElement?
        let ready = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
            // iOS keeps underlying bars with infinite/zero button frames while
            // sheets and workout summaries transition. Query hittability only
            // after a usable frame exists, and reacquire the foreground bar.
            for bar in app.navigationBars.allElementsBoundByIndex.reversed() {
                guard bar.exists, bar.frame.minY.isFinite, bar.frame.width > 0, bar.isHittable else { continue }
                for button in bar.buttons.allElementsBoundByIndex {
                    guard button.exists, button.frame.minY.isFinite, button.frame.width > 0,
                          button.isEnabled, button.isHittable else { continue }
                    foregroundBar = bar; foregroundButton = button
                    return true
                }
            }
            return false
        }, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [ready], timeout: 10), .completed, "The foreground Back control finishes layout")
        guard let currentBar = foregroundBar, let backButton = foregroundButton else { return }
        let currentTitle = currentBar.identifier
        backButton.tap()

        // Underlying Home controls can exist before the pop transition ends.
        // Confirm departure even when the caller does not supply a title.
        let departed = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
            !app.navigationBars[currentTitle].exists
        }, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [departed], timeout: 10), .completed, "Back leaves \(currentTitle) before the next interaction")
        if currentTitle == "Sleep & Check-ins", expectingTitle == nil, app.navigationBars["Sleep"].exists {
            app.navigationBars["Sleep"].buttons.firstMatch.tap()
            XCTAssertTrue(app.buttons["Food tab"].waitForExistence(timeout: 5))
        }
        if let expectingTitle {
            XCTAssertTrue(app.navigationBars[expectingTitle].waitForExistence(timeout: 5), "Back navigation returns to \(expectingTitle)")
        }
    }

    private func openProgramManagement(in app: XCUIApplication) {
        let manage = app.buttons["training-manage-program"]
        scrollToElement(manage, in: app)
        XCTAssertTrue(manage.isHittable)
        manage.tap()
        XCTAssertTrue(app.navigationBars["Manage Program"].waitForExistence(timeout: 5))
    }

    private func scrollToElement(_ element: XCUIElement, in app: XCUIApplication, towardTop: Bool = false, maxSwipes: Int = 20) {
        // A missing query has no accessibility snapshot: reading its identifier
        // raises before scrolling can reveal an advanced tool.
        if !element.exists {
            let tools = app.buttons["food-tools-disclosure"]
            if tools.exists && tools.value as? String == "Collapsed" {
                scrollToElement(tools, in: app)
                if tools.isHittable { tools.tap() }
            }
        }
        // Reacquire the visible list on each pass: navigation, sheets, and
        // List virtualization can replace its accessibility element while a
        // workflow is running.
        let pinnedFooter = app.buttons["finish-workout"]
        let undoFooter = app.buttons["Undo"].firstMatch
        for attempt in 0..<maxSwipes {
            let undoFrame = undoFooter.exists ? undoFooter.frame : .null
            let visibleUndo = !undoFrame.isNull && !undoFrame.isEmpty && app.frame.intersects(undoFrame)
            let keyboard = app.keyboards.firstMatch
            let keyboardTop = keyboard.exists ? keyboard.frame.minY : app.frame.maxY
            // Active workouts pin the timer above the List. Dragging across
            // that panel cannot scroll a field, especially with the SE keyboard.
            let restControl = app.buttons["rest-skip"]
            let navigationBottom = app.navigationBars.firstMatch.exists ? app.navigationBars.firstMatch.frame.maxY : app.frame.minY
            let visibleTop = pinnedFooter.exists && restControl.exists ? max(navigationBottom, restControl.frame.maxY + 12) : navigationBottom
            if element.exists {
                let aboveFooter = (!pinnedFooter.exists || element.frame.maxY < pinnedFooter.frame.minY - 8)
                    && (!visibleUndo || element.frame == undoFrame || element.frame.maxY < undoFrame.minY - 12)
                let insideViewport = !element.frame.isEmpty && element.frame.minY >= visibleTop && element.frame.maxY <= min(app.frame.maxY, keyboardTop) - 12
                if aboveFooter && insideViewport && element.isHittable { return }
            }
            // Coordinates on the current app avoid stale indexed collection
            // references during navigation, and support ScrollView journals.
            let top = visibleTop + 12
            let workoutBottom = pinnedFooter.exists ? min(app.frame.maxY - 70, pinnedFooter.frame.minY - 12) : app.frame.maxY - 90
            let bottom = min(keyboardTop - 12, visibleUndo ? min(workoutBottom, undoFrame.minY - 12) : workoutBottom)
            let height = max(80, bottom - top)
            let searchingEarlier = attempt < maxSwipes / 2 ? towardTop : !towardTop
            let scrollDown = element.exists ? element.frame.midY < top : searchingEarlier
            let origin = app.coordinate(withNormalizedOffset: .zero)
            let start = origin.withOffset(CGVector(dx: app.frame.midX, dy: top + height * (scrollDown ? 0.3 : 0.75)))
            let end = origin.withOffset(CGVector(dx: app.frame.midX, dy: top + height * (scrollDown ? 0.75 : 0.3)))
            start.press(forDuration: 0.05, thenDragTo: end)
        }
    }

    private func waitForHittability(of element: XCUIElement) -> Bool {
        let expectation = XCTNSPredicateExpectation(predicate: NSPredicate(format: "hittable == true"), object: element)
        return XCTWaiter.wait(for: [expectation], timeout: 5) == .completed
    }

    private func dismissKeyboard(in app: XCUIApplication) {
        let done = app.buttons["keyboard-done"]
        var dismissed = false
        if done.waitForExistence(timeout: 1) && done.isHittable { done.tap(); dismissed = true }
        else if app.keyboards.buttons["Done"].exists { app.keyboards.buttons["Done"].tap(); dismissed = true }
        if dismissed {
            let hidden = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: app.keyboards.firstMatch)
            XCTAssertEqual(XCTWaiter.wait(for: [hidden], timeout: 5), .completed, "Keyboard dismissal must finish before focusing the next field")
        }
    }

    private func replaceText(in field: XCUIElement, with value: String) {
        let app = XCUIApplication()
        if app.alerts.count == 0 {
            dismissKeyboard(in: app)
            scrollToElement(field, in: app)
        }
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        if app.alerts.count == 0 {
            // Keyboard presentation can move a compact Form's rows. Refocus
            // the actual field after that reflow, rather than sending keys to
            // the pre-keyboard accessibility snapshot.
            scrollToElement(field, in: app)
            field.tap()
        }
        let raw = field.value as? String ?? ""
        let current = raw == field.placeholderValue ? "" : raw
        if !current.isEmpty {
            field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: current.count))
            field.tap()
        }
        field.typeText(value)
        if field.identifier.hasPrefix("manual-food-") {
            XCTAssertEqual(field.value as? String, value, "The intended food field must receive every character before saving")
        }
    }

    func testCheckInSleepNapWeightAndSupplementWorkflow() throws {
        let app = launchApp()
        app.buttons["Sleep tab"].tap()
        XCTAssertTrue(app.buttons["sleep-journal-nap"].waitForExistence(timeout: 5))
        app.buttons["sleep-journal-nap"].tap()

        let sessionType = app.segmentedControls["sleep-session-type"]
        XCTAssertTrue(sessionType.waitForExistence(timeout: 5))
        sessionType.buttons["Nap"].tap()
        let saveSleep = app.buttons["sleep-save"]
        scrollToElement(saveSleep, in: app)
        XCTAssertTrue(saveSleep.waitForExistence(timeout: 5))
        saveSleep.tap()
        let sleepRow = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@ AND label BEGINSWITH %@", "sleep-edit-", "Nap")).firstMatch
        scrollToElement(sleepRow, in: app)
        XCTAssertTrue(sleepRow.waitForExistence(timeout: 5), "A nap is saved as a separate check-in record")
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@ AND label BEGINSWITH %@", "sleep-edit-", "Overnight sleep")).firstMatch.exists, "Logging a nap preserves the overnight record")
        let sleepID = String(sleepRow.identifier.dropFirst("sleep-edit-".count))
        app.buttons["sleep-delete-\(sleepID)"].tap()
        let restoreSleep = app.buttons["restore-sleep-\(sleepID)"]
        for _ in 0..<8 {
            if restoreSleep.isHittable { break }
            app.swipeUp()
        }
        XCTAssertTrue(restoreSleep.waitForExistence(timeout: 5), "A deleted sleep record is listed for recovery")
        XCTAssertTrue(restoreSleep.isHittable, "The restore action should be reachable in the Recently Deleted section")
        restoreSleep.tap()
        let restoredSleep = app.buttons["sleep-edit-\(sleepID)"]
        XCTAssertTrue(restoredSleep.waitForExistence(timeout: 5), "Restoring returns the sleep record to the active list")
        let deleteRestoredSleep = app.buttons["sleep-delete-\(sleepID)"]
        XCTAssertTrue(deleteRestoredSleep.waitForExistence(timeout: 5), "The restored sleep record exposes a Delete action")
        XCTAssertTrue(waitForHittability(of: deleteRestoredSleep), "The restored sleep Delete action is reachable")
        deleteRestoredSleep.tap()
        let permanentlyDeleteSleep = app.buttons["permanently-delete-sleep-\(sleepID)"]
        scrollToElement(permanentlyDeleteSleep, in: app)
        XCTAssertTrue(permanentlyDeleteSleep.waitForExistence(timeout: 5), "Recently Deleted offers explicit permanent removal")
        XCTAssertTrue(permanentlyDeleteSleep.isHittable, "Permanent removal must be reachable from the active Recently Deleted list")
        permanentlyDeleteSleep.tap()
        let confirmations = app.alerts["Permanently delete this check-in?"].buttons.matching(identifier: "confirm-permanent-checkin-deletion")
        XCTAssertTrue(confirmations.firstMatch.waitForExistence(timeout: 5), "Permanent removal requires explicit confirmation")
        let confirmDelete = confirmations.element(boundBy: confirmations.count - 1)
        confirmDelete.tap()
        XCTAssertFalse(app.buttons["restore-sleep-\(sleepID)"].exists, "Permanent deletion removes the record from recovery")
        scrollToElement(restoredSleep, in: app, towardTop: true)
        XCTAssertFalse(restoredSleep.exists, "Permanent deletion removes the record from active history too")

        let weightField = app.textFields["checkin-weight-value"]
        scrollToElement(weightField, in: app)
        XCTAssertTrue(weightField.waitForExistence(timeout: 5))
        replaceText(in: weightField, with: "79.5")
        XCTAssertTrue((weightField.value as? String)?.contains("79.5") == true, "The historical weight field must receive the intended measurement")
        dismissKeyboard(in: app)
        let saveWeight = app.buttons["weight-save"]
        scrollToElement(saveWeight, in: app)
        saveWeight.tap()
        let replaceWeight = app.buttons["Replace weight"]
        if replaceWeight.waitForExistence(timeout: 2) { replaceWeight.tap() }
        let currentWeight = app.descendants(matching: .any)["weight-current-value"]
        XCTAssertTrue(currentWeight.waitForExistence(timeout: 5), "The selected weight is saved and displayed")
        XCTAssertTrue(currentWeight.label.contains("79.5"), "Historical weight editing stores the entered measurement")

        let weightSaved = app.alerts["Weight saved"]
        if weightSaved.waitForExistence(timeout: 2) {
            weightSaved.buttons["OK"].firstMatch.tap()
        }
        let addSupplement = app.buttons["supplement-add"]
        scrollToElement(addSupplement, in: app)
        XCTAssertTrue(addSupplement.isHittable, "Add supplement should be reachable after saving weight")
        addSupplement.tap()
        let supplementName = app.textFields["supplement-name"]
        XCTAssertTrue(supplementName.waitForExistence(timeout: 5))
        supplementName.tap()
        supplementName.typeText("QA Vitamin D")
        app.buttons["supplement-editor-save"].tap()
        XCTAssertTrue(app.staticTexts["QA Vitamin D"].waitForExistence(timeout: 5))

        let dueVitaminD = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "Mark QA Vitamin D taken")).firstMatch
        XCTAssertTrue(dueVitaminD.waitForExistence(timeout: 5), "A newly added daily supplement has a direct Taken action")
        dueVitaminD.tap()
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "Undo QA Vitamin D")).firstMatch.waitForExistence(timeout: 5))
        attachScreenshot(of: app, named: "Sleep-Weight-Supplements-Candidate")
    }

    func testCategoryHistoryNavigationAndEditableCheckInRecords() throws {
        let app = launchApp()
        app.buttons["Sleep tab"].tap()
        XCTAssertTrue(app.buttons["sleep-journal-nap"].waitForExistence(timeout: 5))
        app.buttons["sleep-journal-nap"].tap()

        let sessionType = app.segmentedControls["sleep-session-type"]
        XCTAssertTrue(sessionType.waitForExistence(timeout: 5))
        sessionType.buttons["Nap"].tap()
        let saveNap = app.buttons["sleep-save"]
        scrollToElement(saveNap, in: app)
        saveNap.tap()
        let sleepRow = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "sleep-edit-")).firstMatch
        scrollToElement(sleepRow, in: app)
        XCTAssertTrue(sleepRow.waitForExistence(timeout: 5))
        let sleepID = String(sleepRow.identifier.dropFirst("sleep-edit-".count))

        let weightField = app.textFields["checkin-weight-value"]
        scrollToElement(weightField, in: app)
        XCTAssertTrue(weightField.waitForExistence(timeout: 5))
        replaceText(in: weightField, with: "78")
        dismissKeyboard(in: app)
        app.buttons["weight-save"].tap()
        let replaceWeight = app.buttons["Replace weight"]
        if replaceWeight.waitForExistence(timeout: 2) { replaceWeight.tap() }
        let savedWeight = app.descendants(matching: .any)["weight-current-value"]
        XCTAssertTrue(savedWeight.waitForExistence(timeout: 5))
        XCTAssertTrue(savedWeight.label.contains("78"), "The daily check-in fixture weight is corrected before history inspection")
        let weightSaved = app.alerts["Weight saved"]
        if weightSaved.waitForExistence(timeout: 2) { weightSaved.buttons["OK"].tap() }

        let addSupplement = app.buttons["supplement-add"]
        scrollToElement(addSupplement, in: app)
        addSupplement.tap()
        let name = app.textFields["supplement-name"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        name.tap()
        name.typeText("QA History Supplement")
        app.buttons["supplement-editor-save"].tap()
        let takeSupplement = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "Mark QA History Supplement taken")).firstMatch
        XCTAssertTrue(takeSupplement.waitForExistence(timeout: 5))
        takeSupplement.tap()

        // Check-ins is a pushed screen; return to Home before using the fixed dock.
        tapBack(in: app)
        XCTAssertTrue(app.buttons["home-widget-kcal"].waitForExistence(timeout: 5))
        app.buttons["History tab"].tap()
        XCTAssertTrue(app.navigationBars["Progress & History"].waitForExistence(timeout: 5))
        let categoryIDs = [
            "history-category-training", "history-category-nutrition", "history-category-weight",
            "history-category-sleep", "history-category-supplements", "history-category-habits"
        ]
        for identifier in categoryIDs {
            scrollToElement(app.buttons[identifier], in: app)
            XCTAssertTrue(app.buttons[identifier].waitForExistence(timeout: 5), "Missing History category \(identifier)")
        }
        attachScreenshot(of: app, named: "History-Categories-Candidate")

        let sleepCategory = app.buttons["history-category-sleep"]
        scrollToElement(sleepCategory, in: app, towardTop: true)
        sleepCategory.tap()
        XCTAssertTrue(app.navigationBars["Sleep History"].waitForExistence(timeout: 5))
        let sleepHistoryRow = app.buttons["history-sleep-\(sleepID)"]
        XCTAssertTrue(sleepHistoryRow.waitForExistence(timeout: 5), "Sleep History keeps individual nap records")
        attachScreenshot(of: app, named: "Sleep-History-Candidate")
        sleepHistoryRow.tap()
        XCTAssertTrue(app.buttons["sleep-edit-\(sleepID)"].waitForExistence(timeout: 5), "A history row opens its exact editable check-in record")
        tapBack(in: app)
        tapBack(in: app)

        let weightCategory = app.buttons["history-category-weight"]
        scrollToElement(weightCategory, in: app, towardTop: true)
        weightCategory.tap()
        XCTAssertTrue(app.navigationBars["Weight History"].waitForExistence(timeout: 5))
        let weightHistoryRow = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "history-weight-")).firstMatch
        XCTAssertTrue(weightHistoryRow.waitForExistence(timeout: 5), "Weight History lists the saved daily measurement")
        attachScreenshot(of: app, named: "Weight-History-Candidate")
        weightHistoryRow.tap()
        let currentWeight = app.descendants(matching: .any)["weight-current-value"]
        XCTAssertTrue(currentWeight.waitForExistence(timeout: 5))
        XCTAssertTrue(currentWeight.label.contains("78"), "Weight history navigates to the selected date's editable value")
        tapBack(in: app)
        tapBack(in: app)

        let supplementCategory = app.buttons["history-category-supplements"]
        scrollToElement(supplementCategory, in: app, towardTop: true)
        supplementCategory.tap()
        XCTAssertTrue(app.navigationBars["Supplements History"].waitForExistence(timeout: 5))
        let supplementHistoryRow = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "history-supplement-")).firstMatch
        XCTAssertTrue(supplementHistoryRow.waitForExistence(timeout: 5), "Supplement History lists dated dose records")
        attachScreenshot(of: app, named: "Supplement-History-Candidate")
        let doseID = String(supplementHistoryRow.identifier.dropFirst("history-supplement-".count))
        // A fast synthesized swipe can activate this compact NavigationLink
        // instead of beginning the row's swipe action (SE recording #215).
        // Drag only far enough to reveal Delete, without a full-swipe commit.
        XCTAssertTrue(supplementHistoryRow.isHittable)
        supplementHistoryRow.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5))
            .press(forDuration: 0.1,
                   thenDragTo: supplementHistoryRow.coordinate(withNormalizedOffset: CGVector(dx: 0.45, dy: 0.5)),
                   withVelocity: .slow, thenHoldForDuration: 0)
        let deleteDose = app.buttons["Delete"]
        XCTAssertTrue(deleteDose.waitForExistence(timeout: 5), "A partial row swipe must expose the dose deletion action")
        XCTAssertTrue(app.navigationBars["Supplements History"].exists, "Revealing Delete must not navigate into the record")
        deleteDose.tap()
        let restoreDose = app.buttons["restore-history-supplement-dose-\(doseID)"]
        scrollToElement(restoreDose, in: app)
        XCTAssertTrue(restoreDose.waitForExistence(timeout: 5), "Deleted supplement doses are retained for recovery")
        restoreDose.tap()
        XCTAssertTrue(app.buttons["history-supplement-\(doseID)"].waitForExistence(timeout: 5), "Restoring a dose returns it to dated supplement history")
        XCTAssertFalse(app.buttons["Delete Permanently"].exists,
                       "Restore must not activate the neighbouring permanent-delete action")
        tapBack(in: app, expectingTitle: "Progress & History")

        let habitsCategory = app.buttons["history-category-habits"]
        scrollToElement(habitsCategory, in: app, towardTop: true)
        habitsCategory.tap()
        XCTAssertTrue(app.navigationBars["Habits History"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "history-habit-day-")).firstMatch.waitForExistence(timeout: 5), "Habits History derives dated completion records")
        attachScreenshot(of: app, named: "Habits-History-Candidate")
    }

    func testProgressHomeMetricsAndNumberedActivityDayNavigation() throws {
        let app = launchApp(strengthHistory: true)
        app.buttons["Progress page"].tap()

        let metricPicker = app.segmentedControls["progress-metric-picker"]
        XCTAssertTrue(metricPicker.waitForExistence(timeout: 5), "Progress Home exposes its five approved metrics: \(app.debugDescription)")
        for metric in ["Weight", "Strength", "Sleep", "Calories", "Protein"] {
            let button = metricPicker.buttons[metric]
            XCTAssertTrue(button.exists, "Missing \(metric) metric")
            button.tap()
            XCTAssertTrue(button.isSelected, "Selecting \(metric) updates the chart tab")
            if metric == "Strength" {
                let exercisePicker = app.descendants(matching: .any)["progress-strength-exercise"].firstMatch
                XCTAssertTrue(exercisePicker.waitForExistence(timeout: 5), "Multiple completed exercises expose a selection control")
                exercisePicker.tap()
                let rowOption = app.buttons["Seated Row"]
                XCTAssertTrue(rowOption.waitForExistence(timeout: 5), "The exercise menu includes each completed exercise")
                rowOption.tap()
                XCTAssertTrue(exercisePicker.label.contains("Seated Row") || (exercisePicker.value as? String ?? "").contains("Seated Row"), "The selected exercise controls the strength series")
            }
        }

        XCTAssertFalse(app.staticTexts["activity-month-label"].exists, "The redundant Monthly Activity heatmap is retired")
        app.buttons["Training page"].tap()
        let month = app.staticTexts["training-calendar-month-label"]
        XCTAssertTrue(month.waitForExistence(timeout: 5))
        let startingMonth = month.label
        app.buttons["training-calendar-previous"].tap()
        XCTAssertNotEqual(month.label, startingMonth)
        app.buttons["training-calendar-next"].tap()
        XCTAssertEqual(month.label, startingMonth)
        let days = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "training-calendar-day-"))
        XCTAssertEqual(days.count, Calendar.current.range(of: .day, in: .month, for: .now)?.count ?? 0)
        let day = days.firstMatch
        let dateKey = String(day.identifier.dropFirst("training-calendar-day-".count))
        day.tap()
        XCTAssertTrue(app.navigationBars["Workout Calendar"].waitForExistence(timeout: 5))
        let selected = app.staticTexts["workout-calendar-selected-date"]
        XCTAssertTrue(selected.waitForExistence(timeout: 5))
        XCTAssertEqual(selected.value as? String, dateKey, "Primary calendar preserves exact-date history routing")
        attachScreenshot(of: app, named: "Progress-Home-Candidate")
    }

    private func launchApp(themeID: String? = nil, progressionHistory: Bool = false, trainingSplitCount: Int? = nil, trainingPrograms: Bool = false, singleExercise: Bool = false, strengthHistory: Bool = false) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing"]
        if progressionHistory { app.launchArguments.append("--qa-progression-history") }
        if trainingSplitCount == 8 { app.launchArguments.append("--qa-training-split-eight") }
        if trainingPrograms { app.launchArguments.append("--qa-training-programs") }
        if singleExercise { app.launchArguments.append("--qa-single-exercise") }
        if strengthHistory { app.launchArguments.append("--qa-strength-history") }
        app.launchArguments.append("--qa-storage-id=\(UUID().uuidString)")
        app.launchArguments.append("--qa-theme=\(themeID ?? "default")")
        if app.state != .notRunning { app.terminate() }
        app.launch()
        let qaDate = app.staticTexts["WEDNESDAY, NOVEMBER 4"]
        // A simulator can retain the unit-injected host at the UI-suite
        // boundary. Restart only before the scenario if launch arguments were
        // not applied; never retry an assertion or an in-progress workflow.
        if !qaDate.waitForExistence(timeout: 10) {
            app.terminate()
            app.launch()
        }
        XCTAssertTrue(qaDate.waitForExistence(timeout: 10), "The UI host must use its isolated QA launch arguments")
        XCTAssertTrue(app.buttons["home-widget-kcal"].waitForExistence(timeout: 20))
        let ready = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
            guard app.buttons["home-widget-kcal"].exists else { return false }
            let frame = app.buttons["home-widget-kcal"].frame
            return frame.width > 0 && frame.height > 0 && frame.midX.isFinite && frame.midY.isFinite
                && app.frame.contains(CGPoint(x: frame.midX, y: frame.midY))
                && !app.navigationBars["Welcome"].exists
        }, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [ready], timeout: 10), .completed,
                       "An isolated QA launch must finish dashboard layout without a setup sheet")
        return app
    }

    private func capturePage(_ pageName: String, in app: XCUIApplication) {
        let pageButton = app.buttons["\(pageName) page"]
        XCTAssertTrue(pageButton.waitForExistence(timeout: 5), "Missing Home page \(pageName)")
        pageButton.tap()
        let selected = XCTNSPredicateExpectation(predicate: NSPredicate(format: "selected == true"), object: pageButton)
        XCTAssertEqual(XCTWaiter.wait(for: [selected], timeout: 5), .completed, "Page \(pageName) did not become selected")
        let id = pageName == "Training" ? "home-widget-workout-split" : pageName == "Nutrition" ? "home-widget-food-kcal" : pageName == "Progress" ? "progress-metric-picker" : "home-widget-kcal"
        XCTAssertTrue(app.descendants(matching: .any).matching(identifier: id).firstMatch.waitForExistence(timeout: 5), "Selected page must display its actual content")
        attachScreenshot(of: app, named: "Home-\(pageName.replacingOccurrences(of: " ", with: "-"))")
    }

    private func attachScreenshot(of app: XCUIApplication, named name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
