import XCTest

final class DailyJournalUITests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }
    private func app(_ extra: [String], id: String = UUID().uuidString) -> XCUIApplication {
        let app = XCUIApplication(); app.launchArguments = ["--ui-testing", "--qa-storage-id=\(id)"] + extra; app.launch(); return app
    }
    func testWeightChartSelectionShowsActualMeasurementAndRemembersRange() throws {
        let id = UUID().uuidString
        let app = app(["--qa-phase5-page=weight"], id: id)
        XCTAssertTrue(app.navigationBars["Weight"].waitForExistence(timeout: 12))
        let surface = app.descendants(matching: .any)["chart-selection-surface-weight"].firstMatch
        for _ in 0..<4 { if surface.isHittable { break }; app.swipeUp() }
        XCTAssertTrue(surface.isHittable)
        surface.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
        let selected = app.staticTexts["chart-selected-value"]
        XCTAssertTrue(selected.waitForExistence(timeout: 5)); XCTAssertTrue(selected.label.contains("kg"))
        let range = app.descendants(matching: .any)["chart-range-weight"].firstMatch
        XCTAssertTrue(range.exists); range.tap(); app.buttons["All time"].tap()
        capture(app, "Shared-weight-chart-all-time-and-selection")
        app.terminate(); app.launch()
        XCTAssertTrue(app.navigationBars["Weight"].waitForExistence(timeout: 12))
        for _ in 0..<4 { if app.descendants(matching: .any)["chart-range-weight"].firstMatch.isHittable { break }; app.swipeUp() }
        XCTAssertEqual(app.descendants(matching: .any)["chart-range-weight"].firstMatch.value as? String, "All time")
    }

    func testDockHighlightsDestinationAndActiveTabReturnsHome() throws {
        let app = app([])
        for label in ["Food tab", "History tab", "Sleep tab", "Settings tab", "Training tab"] {
            let tab = app.buttons[label]
            XCTAssertTrue(tab.waitForExistence(timeout: 10)); XCTAssertFalse(tab.isSelected)
            tab.tap()
            let selected = XCTNSPredicateExpectation(predicate: NSPredicate(format: "selected == true"), object: tab)
            XCTAssertEqual(XCTWaiter.wait(for: [selected], timeout: 8), .completed)
            tab.tap()
            XCTAssertTrue(app.buttons["Daily page"].waitForExistence(timeout: 8))
            XCTAssertFalse(tab.isSelected)
        }
    }

    func testNutritionRangeExplorerSelectsActualCaloriesAndAllMacros() throws {
        let app = app(["--qa-phase5-page=food"])
        XCTAssertTrue(app.navigationBars["Nutrition"].waitForExistence(timeout: 12))
        app.buttons["Nutrition options"].tap()
        let explore = app.buttons["nutrition-explore-trends"]
        for _ in 0..<8 { if explore.isHittable { break }; app.swipeUp() }
        XCTAssertTrue(explore.isHittable); explore.tap()
        XCTAssertTrue(app.navigationBars["Nutrition trends"].waitForExistence(timeout: 5))
        let picker = app.segmentedControls["nutrition-explore-metric"]
        for (title, key, value) in [("Protein", "protein", "35 g"), ("Carbs", "carbohydrates", "50 g"), ("Fats", "fat", "12 g"), ("Calories", "calories", "450 kcal")] {
            picker.buttons[title].tap()
            let surface = app.descendants(matching: .any)["chart-selection-surface-nutrition-\(key)"].firstMatch
            XCTAssertTrue(surface.isHittable)
            surface.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: 0.5)).tap()
            XCTAssertTrue(app.staticTexts["chart-selected-value"].waitForExistence(timeout: 5))
            XCTAssertTrue(app.staticTexts["chart-selected-value"].label.contains(value), "The chart must expose actual logged values and correct units")
        }
        capture(app, "Nutrition-range-explorer-actual-macros")
    }

    func testDailySequenceDismissalPersistsWithoutFalseWorkoutOrRepeatedPrompt() throws {
        let id = UUID().uuidString
        let app = app(["--qa-empty-home", "--qa-daily-first-open"], id: id)
        XCTAssertTrue(app.buttons["daily-save-continue"].waitForExistence(timeout: 15))
        capture(app, "Daily-first-open-sleep")
        app.buttons["daily-skip-stage"].tap()
        XCTAssertTrue(app.textFields["daily-weight-input"].waitForExistence(timeout: 5))
        app.textFields["daily-weight-input"].tap(); app.textFields["daily-weight-input"].typeText("81.5")
        app.buttons["daily-save-continue"].tap()
        XCTAssertTrue(app.buttons["daily-plan-rest"].waitForExistence(timeout: 5))
        capture(app, "Daily-first-open-training-intention")
        app.buttons["daily-plan-rest"].tap()
        XCTAssertTrue(app.buttons["Food tab"].waitForExistence(timeout: 5))
        app.terminate(); app.launch()
        XCTAssertTrue(app.buttons["Food tab"].waitForExistence(timeout: 10))
        XCTAssertFalse(app.buttons["daily-save-continue"].exists)
    }
    func testRecentPlusRequiresQuantityConfirmationAndUndo() throws {
        let app = app(["--qa-phase5-page=food"])
        let plus = app.buttons["food-quick-quantity-qa-breakfast"]
        for _ in 0..<8 { if plus.exists && plus.isHittable { break }; app.swipeUp() }
        XCTAssertTrue(plus.isHittable)
        plus.tap()
        let field = app.textFields["food-quantity"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        capture(app, "Food-shared-quantity-sheet")
        app.buttons["Cancel"].tap()
        XCTAssertFalse(field.exists, "Dismissing the draft does not log food")
        XCTAssertFalse(app.buttons["Undo"].exists)
        XCTAssertEqual(app.staticTexts["food-calories-total"].label, "450", "Cancel must preserve the existing total")
        let nextDay = app.buttons["food-day-next"]
        for _ in 0..<8 { if nextDay.isHittable { break }; app.swipeDown() }
        nextDay.tap(); app.buttons["food-day-previous"].tap()
        XCTAssertFalse(app.buttons["Undo"].exists, "Browsing dates must not manufacture an undoable food addition")
        for _ in 0..<8 { if plus.isHittable { break }; app.swipeUp() }
        plus.tap(); XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap(); field.press(forDuration: 1.1)
        if app.menuItems["Select All"].waitForExistence(timeout: 2) { app.menuItems["Select All"].tap() }
        let existing = field.value as? String ?? ""; field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: existing.count) + "1.5")
        XCTAssertTrue(app.staticTexts["675 kcal"].waitForExistence(timeout: 5), "Nutrition preview updates to the arbitrary portion before saving")
        XCTAssertTrue(app.staticTexts["675 kcal"].isHittable, "Live nutrition stays visible above the keyboard")
        XCTAssertTrue(app.buttons["food-confirm-log"].isEnabled)
        app.buttons["food-confirm-log"].tap()
        XCTAssertTrue(app.buttons["Undo"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["food-calories-total"].label.replacingOccurrences(of: ",", with: ""), "1125")
        capture(app, "Nutrition-after-confirmed-quantity")
        app.buttons["Undo"].tap()
        XCTAssertFalse(app.buttons["Undo"].exists)
        XCTAssertEqual(app.staticTexts["food-calories-total"].label, "450", "Undo restores the previous total")
    }
    func testMajorJournalPagesHavePurposeBuiltContentInDefaultTheme() throws { try verifyJournalPages(theme: "default") }
    func testMajorJournalPagesHavePurposeBuiltContentInDarkTheme() throws { try verifyJournalPages(theme: "midnight-glass") }
    private func verifyJournalPages(theme: String) throws {
            for (page, title) in [("food", "Nutrition"), ("training", "Training"), ("sleep", "Sleep"), ("weight", "Weight"), ("supplements", "Supplements"), ("hydration", "Hydration"), ("history", "Progress & History"), ("checkins", "Daily Check-In")] {
                let app = app(["--qa-phase5-page=\(page)", "--qa-theme=\(theme)"])
                XCTAssertTrue(app.navigationBars[title].waitForExistence(timeout: 12), "\(page) opens without crashing")
                capture(app, "Phase5-\(theme)-\(page)")
                app.terminate()
            }
    }
    func testDockJournalsReturnHomeWithoutExtraNavigationAndRoutinePersists() throws {
        let app = app([])
        for (shortcut, title) in [("Sleep tab", "Sleep"), ("habit-weight", "Weight"), ("checkin-supplements", "Supplements")] {
            XCTAssertTrue(app.buttons[shortcut].waitForExistence(timeout: 10)); app.buttons[shortcut].tap()
            let bar = app.navigationBars[title]
            XCTAssertTrue(bar.waitForExistence(timeout: 5))
            if title == "Supplements" {
                app.buttons["Undo Creatine"].tap()
                XCTAssertTrue(app.buttons["Mark Creatine taken"].waitForExistence(timeout: 5))
                app.buttons["Mark Creatine taken"].tap()
            }
            bar.buttons.firstMatch.tap()
            let left = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: bar)
            XCTAssertEqual(XCTWaiter.wait(for: [left], timeout: 5), .completed)
            XCTAssertTrue(app.buttons["Food tab"].exists)
        }
        XCTAssertTrue(app.buttons["checkin-supplements"].label.contains("1 of 1 taken"))
    }
    func testLowerJournalCardsOpenFoodSleepAndTrainingHistories() throws {
        let target = app([])
        XCTAssertTrue(target.buttons["Food tab"].waitForExistence(timeout: 12)); target.buttons["Food tab"].tap()
        XCTAssertTrue(target.navigationBars["Nutrition"].waitForExistence(timeout: 12))
        func reveal(_ element: XCUIElement) {
            for _ in 0..<10 {
                let dockTop = target.buttons["Food tab"].frame.minY
                if element.exists && element.isHittable && element.frame.maxY < dockTop - 8 { return }
                target.swipeUp()
            }
        }
        let foodHistory = target.buttons["food-history-link"]
        reveal(foodHistory)
        XCTAssertTrue(foodHistory.isHittable)
        capture(target, "Compact-Food-trends-readable-date-axis")
        foodHistory.tap()
        XCTAssertTrue(target.navigationBars["Food History"].waitForExistence(timeout: 5))
        target.navigationBars["Food History"].buttons.firstMatch.tap()
        target.buttons["Sleep tab"].tap()
        XCTAssertTrue(target.buttons["sleep-journal-log"].waitForExistence(timeout: 5))
        let sleepHistory = target.buttons["sleep-history-link"]
        reveal(sleepHistory)
        XCTAssertTrue(sleepHistory.isHittable)
        capture(target, "Sleep-lower-history-card")
        sleepHistory.tap()
        XCTAssertTrue(target.navigationBars["Sleep History"].waitForExistence(timeout: 5))
        target.navigationBars["Sleep History"].buttons.firstMatch.tap()
        target.buttons["Training tab"].tap()
        let trainingHistory = target.buttons["training-history"]
        reveal(trainingHistory)
        XCTAssertTrue(trainingHistory.isHittable)
        capture(target, "Training-lower-tools-and-recorded-volume")
        trainingHistory.tap()
        XCTAssertTrue(target.navigationBars["Workout Calendar"].waitForExistence(timeout: 5))
    }

    private func capture(_ app: XCUIApplication, _ name: String) { let file = XCTAttachment(screenshot: app.screenshot()); file.name = name; file.lifetime = .keepAlways; add(file) }
}
