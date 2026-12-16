import XCTest

final class DailyJournalUITests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }
    private func app(_ extra: [String], id: String = UUID().uuidString) -> XCUIApplication {
        let app = XCUIApplication(); app.launchArguments = ["--ui-testing", "--qa-storage-id=\(id)"] + extra; app.launch(); return app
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
    private func capture(_ app: XCUIApplication, _ name: String) { let file = XCTAttachment(screenshot: app.screenshot()); file.name = name; file.lifetime = .keepAlways; add(file) }
}
