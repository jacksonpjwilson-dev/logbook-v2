import XCTest

final class DashboardPolishUITests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }
    func testDirectFoodSheetRequiresConfirmationContinuesAndUndoes() {
        let app = launch()
        let calories = app.buttons["home-widget-kcal"]
        let baseline = calories.label
        app.buttons["home-calories-add-food"].tap()
        XCTAssertTrue(app.navigationBars["Add Food"].waitForExistence(timeout: 5))
        let plus = app.buttons["food-search-plus-qa-breakfast"]
        XCTAssertTrue(plus.waitForExistence(timeout: 5)); plus.tap()
        XCTAssertTrue(app.navigationBars["Choose quantity"].waitForExistence(timeout: 5))
        app.buttons["Cancel"].tap()
        app.buttons["food-add-done"].tap()
        XCTAssertEqual(calories.label, baseline, "Cancelling the quantity step must not create a record")
        app.buttons["home-calories-add-food"].tap()
        XCTAssertTrue(plus.waitForExistence(timeout: 5)); plus.tap()
        let amount = app.textFields["food-quantity"]
        XCTAssertTrue(amount.waitForExistence(timeout: 5)); amount.tap()
        amount.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 12) + "1.73")
        XCTAssertEqual(app.staticTexts["food-quantity-calories-preview"].label, "778 kcal")
        app.buttons["food-confirm-log"].tap()
        XCTAssertTrue(plus.waitForExistence(timeout: 5), "Confirmation returns to the same library for the next item")
        let undo = app.buttons["food-quick-undo"]
        XCTAssertTrue(undo.waitForExistence(timeout: 5)); undo.tap()
        XCTAssertFalse(undo.exists)
        app.buttons["food-add-done"].tap()
        XCTAssertEqual(calories.label, baseline, "Undo removes only the newly confirmed entry")
    }

    func testSupplementGalleryWidgetTogglesBulkCompletionAndUndo() {
        let app = launch()
        app.buttons["Edit Home Screen"].tap()
        app.buttons["Remove Calories left widget"].tap()
        app.buttons["Add widgets"].tap()
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 5)); search.tap(); search.typeText("Supplements")
        app.buttons["keyboard-done"].tap()
        app.buttons["gallery-supps"].tap()
        // The full interactive checklist and bulk actions belong to Large.
        let sizes = app.descendants(matching: .any).matching(identifier: "gallery-size-previews").firstMatch
        XCTAssertTrue(sizes.waitForExistence(timeout: 5)); sizes.swipeLeft()
        XCTAssertTrue(app.staticTexts["Large"].waitForExistence(timeout: 5))
        app.buttons["gallery-add-widget"].tap()
        if app.navigationBars["Widget Gallery"].waitForExistence(timeout: 2) { app.navigationBars["Widget Gallery"].buttons["Done"].tap() }
        XCTAssertTrue(app.buttons["Finish editing Home Screen"].waitForExistence(timeout: 5)); app.buttons["Finish editing Home Screen"].tap()
        let count = app.staticTexts["supplement-widget-count"]
        XCTAssertTrue(count.waitForExistence(timeout: 5)); XCTAssertEqual(count.label, "1/1 taken")
        let toggle = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "supplement-widget-toggle-")).firstMatch
        XCTAssertTrue(toggle.exists); toggle.tap(); XCTAssertEqual(count.label, "0/1 taken")
        app.buttons["supplement-widget-mark-all"].tap(); XCTAssertEqual(count.label, "1/1 taken")
        app.buttons["supplement-widget-undo-all"].tap(); XCTAssertEqual(count.label, "0/1 taken")
        app.terminate(); app.launch()
        XCTAssertTrue(count.waitForExistence(timeout: 10)); XCTAssertEqual(count.label, "0/1 taken")
        capture(app, "Interactive-supplement-widget-persisted-undo")
    }

    func testVisualizationChoicePersistsAndOriginalBarsRemainAvailable() {
        let app = launch()
        choose(.macroRings, in: app)
        let rings = app.descendants(matching: .any)["nutrition-concentric-rings"]
        XCTAssertTrue(rings.waitForExistence(timeout: 5))
        XCTAssertTrue(rings.label.contains("Protein: 35 of 150 grams"), rings.label)
        XCTAssertTrue(rings.label.contains("Carbs: 50 of 220 grams"), rings.label)
        capture(app, "Dashboard-concentric-populated")
        app.terminate(); app.launch()
        XCTAssertTrue(rings.waitForExistence(timeout: 10), "The user's widget preference must survive relaunch")
        choose(.calorieRing, in: app)
        XCTAssertTrue(app.descendants(matching: .any)["calorie-progress-ring"].waitForExistence(timeout: 5))
        XCTAssertFalse(rings.exists)
        capture(app, "Dashboard-original-bars-restored")
    }
    func testRestPlanDoesNotCreateCompletionAndCanBeChanged() {
        let app = launch()
        app.buttons["workout-day-plan"].tap()
        app.buttons["Rest day"].tap()
        XCTAssertTrue(app.staticTexts["Recovery today"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["dynamic-workout-primary"].exists)
        capture(app, "Dashboard-rest-day")
        app.terminate(); app.launch()
        XCTAssertTrue(app.staticTexts["Recovery today"].waitForExistence(timeout: 10))
        app.buttons["dynamic-workout-primary"].tap()
        XCTAssertTrue(app.buttons["start-next-workout"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["home-page-0"].isSelected)
        app.buttons["Training page"].tap()
        XCTAssertTrue(app.buttons["home-page-1"].isSelected)
        app.swipeLeft()
        expectation(for: NSPredicate(format: "selected == true"), evaluatedWith: app.buttons["Nutrition page"])
        waitForExpectations(timeout: 5)
        capture(app, "Dashboard-selector-swipe-synchronized")
    }
    func testActiveAndCompletedWidgetsShowRealSessionAndOpenItsHistory() {
        for status in ["planned", "active", "completed", "unconfigured"] {
            let app = XCUIApplication()
            app.launchArguments = ["--ui-testing", "--qa-storage-id=\(UUID().uuidString)", "--qa-theme=default", "--qa-dashboard-state=\(status)"]
            app.launch(); XCTAssertTrue(app.buttons["Daily page"].waitForExistence(timeout: 15))
            if status == "active" {
                XCTAssertTrue(app.staticTexts["dashboard-workout-elapsed"].waitForExistence(timeout: 5))
                XCTAssertEqual(app.buttons["dynamic-workout-primary"].label, "Resume Workout")
            } else if status == "completed" {
                XCTAssertEqual(app.buttons["dynamic-workout-primary"].label, "View Session")
                app.buttons["dynamic-workout-primary"].tap()
                XCTAssertTrue(app.navigationBars["Upper Body"].waitForExistence(timeout: 5))
                app.buttons["Done"].tap()
            } else {
                XCTAssertTrue(app.buttons["start-next-workout"].waitForExistence(timeout: 5))
            }
            capture(app, "Dashboard-workout-\(status)"); app.terminate()
        }
    }

    func testAdditionalCustomPageRemainsReachableFromCompactSelector() {
        let app = launch()
        app.buttons["Edit Home Screen"].tap(); app.buttons["Add widgets"].tap()
        app.buttons["Pages & Layout"].tap()
        let field = app.textFields["New page name"]
        XCTAssertTrue(field.waitForExistence(timeout: 5)); field.tap(); field.typeText("Recovery\n")
        app.navigationBars["Manage Pages"].buttons["Done"].tap()
        if app.navigationBars["Widget Gallery"].waitForExistence(timeout: 3) { app.navigationBars["Widget Gallery"].buttons["Done"].tap() }
        if app.buttons["Finish editing Home Screen"].exists { app.buttons["Finish editing Home Screen"].tap() }
        let selector = app.descendants(matching: .any)["home-current-page"]
        let custom = app.buttons["Recovery page"]
        for _ in 0..<3 { if custom.isHittable { break }; selector.swipeLeft() }
        XCTAssertTrue(custom.isHittable); custom.tap(); XCTAssertTrue(custom.isSelected)
        XCTAssertTrue(app.staticTexts["This page is ready for your widgets."].waitForExistence(timeout: 5))
        capture(app, "Dashboard-custom-page-selector")
    }

    func testConcentricNutritionFitsSmallMediumAndLargeFootprints() {
        let app = launch(); choose(.macroRings, in: app)
        for size in ["Small", "Medium", "Large"] {
            app.buttons["Edit Home Screen"].tap(); app.buttons["resize-home-widget-kcal"].tap()
            app.buttons[size].tap(); app.buttons["Finish editing Home Screen"].tap()
            let concentric = app.descendants(matching: .any)["nutrition-concentric-rings"]
            let rings = size == "Large" ? concentric : app.descendants(matching: .any)["calorie-progress-ring"]
            XCTAssertTrue(rings.waitForExistence(timeout: 5))
            if size != "Large" {
                XCTAssertFalse(concentric.exists, "Only Large may display the three macro rings")
                XCTAssertTrue(app.descendants(matching: .any)["calorie-macro-bars"].exists)
            }
            let card = app.buttons["home-widget-kcal"]
            XCTAssertGreaterThan(card.frame.width, 0); XCTAssertGreaterThan(card.frame.height, 0)
            XCTAssertGreaterThanOrEqual(rings.frame.minX, card.frame.minX - 1)
            XCTAssertLessThanOrEqual(rings.frame.maxX, card.frame.maxX + 1)
            XCTAssertLessThanOrEqual(rings.frame.maxY, card.frame.maxY + 1)
            XCTAssertLessThan(card.frame.maxY, app.buttons["Training tab"].frame.minY)
            capture(app, "Dashboard-concentric-\(size)")
        }
    }

    private enum Visualization: String { case macroRings, calorieRing }
    private func choose(_ style: Visualization, in app: XCUIApplication) {
        app.buttons["Edit Home Screen"].tap()
        app.buttons["resize-home-widget-kcal"].tap()
        let option = app.buttons["nutrition-style-\(style.rawValue)"]
        XCTAssertTrue(option.waitForExistence(timeout: 5)); option.tap()
        app.buttons["Finish editing Home Screen"].tap()
    }
    private func launch() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing", "--qa-storage-id=\(UUID().uuidString)", "--qa-theme=default"]
        app.launch(); XCTAssertTrue(app.buttons["Daily page"].waitForExistence(timeout: 15)); return app
    }
    private func capture(_ app: XCUIApplication, _ title: String) {
        let a=XCTAttachment(screenshot: app.screenshot());a.name=title;a.lifetime = .keepAlways;add(a)
    }
}
