import XCTest

final class DashboardPolishUITests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }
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
            let rings = app.descendants(matching: .any)["nutrition-concentric-rings"]
            XCTAssertTrue(rings.waitForExistence(timeout: 5))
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
