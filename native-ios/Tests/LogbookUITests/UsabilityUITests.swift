import XCTest

final class UsabilityUITests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }
    private func launch(extra: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing", "--qa-storage-id=\(UUID().uuidString)", "--qa-usability"] + extra
        app.launch(); return app
    }
    func testUnloggedFoodDaysWeightScaleAndCalendarSymbols() throws {
        let app = launch()
        XCTAssertTrue(app.buttons["Food tab"].waitForExistence(timeout: 15))
        app.buttons["Food tab"].tap()
        let tools = app.buttons["Food library, recipes and tools"]
        for _ in 0..<10 { if tools.isHittable { break }; app.swipeUp() }
        if tools.isHittable { tools.tap() }
        let average = app.staticTexts["food-average-calories"]
        for _ in 0..<12 { if average.exists && average.isHittable { break }; app.swipeUp() }
        XCTAssertTrue(average.exists)
        XCTAssertTrue(average.label.contains("500"), "Only two logged days (250 and 750 kcal) belong in the average")
        capture(app, "Logged-days-average-excludes-five-unlogged-days")
        app.navigationBars["Nutrition"].buttons.firstMatch.tap()
        app.buttons["Progress page"].tap()
        let chart = app.otherElements["progress-metric-chart"]
        XCTAssertTrue(chart.waitForExistence(timeout: 8))
        let range = chart.value as? String ?? ""
        XCTAssertTrue(range.contains("81.4")); XCTAssertTrue(range.contains("85.6"))
        capture(app, "Weight-30-day-recorded-range")
        app.buttons["Training page"].tap()
        let day = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@ AND label CONTAINS %@", "training-calendar-day-", "Food: tracked, Supplements: complete, Weight: tracked, Sleep: tracked")).firstMatch
        XCTAssertTrue(day.waitForExistence(timeout: 8), "Calendar announces four fixed tracking states and completed workouts")
        let key = String(day.identifier.dropFirst("training-calendar-day-".count))
        capture(app, "Calendar-recorded-category-symbols")
        day.tap()
        let selected = app.staticTexts["workout-calendar-selected-date"]
        XCTAssertTrue(selected.waitForExistence(timeout: 8))
        XCTAssertEqual(selected.value as? String, key, "Symbols must retain exact-day routing")
    }
    func testEmptyNutritionTracksAndLargeOnlyRingsAcrossNeutralAndDarkThemes() throws {
        for theme in ["default", "monochrome", "midnight-glass"] {
            let app = launch(extra: ["--qa-device-widgets", "--qa-nutrition-empty", "--qa-theme=\(theme)"])
            XCTAssertTrue(app.staticTexts["device-widget-preview-index"].waitForExistence(timeout: 15))
            for number in 1...3 {
                let id = number == 3 ? "device-widget-macro-rings" : "device-widget-calorie-ring"
                let ring = app.descendants(matching: .any)[id].firstMatch
                XCTAssertTrue(ring.exists)
                XCTAssertEqual(Int(ring.label.filter(\.isNumber)), 2000, "An unlogged food day retains its exact target and zero consumed progress, regardless of localized grouping")
                XCTAssertTrue(ring.label.contains("calories remaining"))
                capture(app, "Native-empty-\(theme)-size-\(number)")
                app.buttons["device-widget-preview-next"].tap()
            }
            app.terminate()
        }
    }

    func testCustomWaterKeyboardPreservesTotalsAndLayout() throws {
        let app = launch()
        XCTAssertTrue(app.buttons["Food tab"].waitForExistence(timeout: 15)); app.buttons["Food tab"].tap()
        let tools = app.buttons["food-tools-disclosure"]
        for _ in 0..<8 { if tools.isHittable { break }; app.swipeUp() }
        XCTAssertTrue(tools.isHittable); tools.tap()
        let custom = app.buttons["water-custom-entry"]
        for _ in 0..<8 { if custom.isHittable { break }; app.swipeUp() }
        XCTAssertTrue(custom.isHittable)
        let total = app.staticTexts["food-water-total"]
        let baseline = try XCTUnwrap(Int(total.label.components(separatedBy: " mL")[0].filter(\.isNumber)))
        custom.tap()
        XCTAssertTrue(app.navigationBars["Add water"].waitForExistence(timeout: 5))
        let amount = app.textFields["water-entry-amount"]
        amount.tap(); amount.typeText("375")
        app.navigationBars["Add water"].buttons["Save"].tap()
        XCTAssertTrue(app.navigationBars["Nutrition"].waitForExistence(timeout: 5))
        XCTAssertEqual(Int(total.label.components(separatedBy: " mL")[0].filter(\.isNumber)), baseline + 375)
        capture(app, "Custom-water-keyboard-layout")
    }

    func testNativeWidgetLayoutsAllIPhoneSizesAndWaterPreview() throws {
        let app = launch(extra: ["--qa-device-widgets"])
        let index = app.staticTexts["device-widget-preview-index"]
        XCTAssertTrue(index.waitForExistence(timeout: 15))
        for number in 1...6 {
            XCTAssertEqual(index.label, "\(number) of 6")
            if number <= 3 {
                let ringID = number == 3 ? "device-widget-macro-rings" : "device-widget-calorie-ring"
                XCTAssertTrue(app.descendants(matching: .any)[ringID].firstMatch.exists)
                if number < 3 { XCTAssertFalse(app.descendants(matching: .any)["device-widget-macro-rings"].exists, "Small and Medium must remain single-ring layouts") }
                let water = app.staticTexts["device-widget-water-total"]
                XCTAssertTrue(water.exists)
                app.buttons["device-widget-add-water"].tap()
                let updated = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
                    Int((water.label.components(separatedBy: "/").first ?? "").filter(\.isNumber)) == 1000 + number * 250
                }, object: nil)
                XCTAssertEqual(XCTWaiter.wait(for: [updated], timeout: 8), .completed)
                let consumed = String((water.label.components(separatedBy: "/").first ?? "").filter(\.isNumber))
                XCTAssertEqual(Int(consumed), 1000 + number * 250, "Actual water label: \(water.label)")
                XCTAssertTrue(app.staticTexts["Protein"].exists)
                XCTAssertTrue(app.staticTexts["Carbs"].exists)
                XCTAssertTrue(app.staticTexts["Fat"].exists)
            } else {
                XCTAssertTrue(app.staticTexts["Upper Body"].exists, "Widget must show the scheduled next template")
            }
            capture(app, "Native-widget-layout-\(number)")
            app.buttons["device-widget-preview-next"].tap()
        }
    }
    func testThreeMealDefaultWholeItemAndRemovalRetainFood() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing", "--qa-storage-id=\(UUID().uuidString)", "--qa-empty-home"]
        app.launch()
        XCTAssertTrue(app.buttons["Food tab"].waitForExistence(timeout: 15)); app.buttons["Food tab"].tap()
        let manage = app.buttons["food-manage-meals"]
        for _ in 0..<8 { if manage.isHittable { break }; app.swipeUp() }
        manage.tap()
        XCTAssertEqual(app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "remove-meal-")).count, 3)
        for name in ["Meal 1", "Meal 2", "Meal 3"] { app.buttons["Remove \(name)"].tap() }
        app.navigationBars["Manage meals"].buttons["Done"].tap()
        let custom = app.buttons["food-create-custom"]
        for _ in 0..<8 { if custom.isHittable { break }; app.swipeDown() }
        custom.tap()
        app.buttons["manual-food-unit"].tap(); app.buttons["Whole item"].tap()
        XCTAssertEqual(app.descendants(matching: .any).matching(identifier: "manual-food-whole-item-basis").firstMatch.value as? String, "1 item")
        for (id, value) in [("name", "Synthetic sandwich"), ("calories", "500"), ("protein", "25"), ("carbohydrates", "55"), ("fat", "17")] {
            let field = app.textFields["manual-food-\(id)"]
            for _ in 0..<5 { if field.isHittable { break }; app.swipeUp() }
            field.tap(); field.typeText(value)
            if app.buttons["keyboard-done"].exists { app.buttons["keyboard-done"].tap() }
        }
        if app.buttons["keyboard-done"].exists { app.buttons["keyboard-done"].tap() }
        app.buttons["manual-food-save"].tap()
        XCTAssertTrue(app.buttons["food-confirm-log"].waitForExistence(timeout: 5), "Creating a definition must still require consumed-quantity confirmation")
        XCTAssertEqual(app.textFields["food-quantity"].value as? String, "1", "A whole item starts at one, not 100")
        app.buttons["food-confirm-log"].tap()
        let quantityClosed = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: app.navigationBars["Choose quantity"])
        XCTAssertEqual(XCTWaiter.wait(for: [quantityClosed], timeout: 8), .completed)
        XCTAssertTrue(app.navigationBars["Nutrition"].waitForExistence(timeout: 8))
        for _ in 0..<8 { if manage.isHittable { break }; app.swipeUp() }
        manage.tap()
        XCTAssertTrue(app.navigationBars["Manage meals"].waitForExistence(timeout: 8))
        XCTAssertTrue(app.buttons["Remove Meal 4"].waitForExistence(timeout: 5))
        app.buttons["Remove Meal 4"].tap()
        capture(app, "Removed-meals-remain-restorable")
        app.navigationBars["Manage meals"].buttons["Done"].tap()
        let retained = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "retained-meal-food-")).firstMatch
        for _ in 0..<8 { if retained.isHittable { break }; app.swipeUp() }
        XCTAssertTrue(retained.exists); retained.tap()
        XCTAssertEqual(app.textFields["food-log-calories"].value as? String, "500.0")
        capture(app, "Whole-item-nutrition-retained-after-meal-removal")
    }

    private func capture(_ app: XCUIApplication, _ name: String) {
        let image = XCTAttachment(screenshot: app.screenshot()); image.name = name; image.lifetime = .keepAlways; add(image)
    }
}
