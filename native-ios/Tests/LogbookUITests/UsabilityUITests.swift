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
        for name in ["Meal 1", "Meal 2", "Meal 3"] {
            app.buttons["Archive \(name) template"].tap()
            XCTAssertTrue(app.buttons["Archive \(name)"].waitForExistence(timeout: 3))
            app.buttons["Archive \(name)"].tap()
        }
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
        XCTAssertTrue(app.buttons["Archive Meal 4 template"].waitForExistence(timeout: 5))
        app.buttons["Archive Meal 4 template"].tap()
        XCTAssertTrue(app.buttons["Archive Meal 4"].waitForExistence(timeout: 3))
        app.buttons["Archive Meal 4"].tap()
        capture(app, "Removed-meals-remain-restorable")
        app.navigationBars["Manage meals"].buttons["Done"].tap()
        let retained = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "retained-meal-food-")).firstMatch
        for _ in 0..<8 { if retained.isHittable { break }; app.swipeUp() }
        XCTAssertTrue(retained.exists); retained.tap()
        XCTAssertEqual(app.textFields["food-log-calories"].value as? String, "500.0")
        capture(app, "Whole-item-nutrition-retained-after-meal-removal")
    }

    func testLoggedMealDeletionHasVisibleControlsAndUndoRestoresTotals() throws {
        let app = launch()
        XCTAssertTrue(app.buttons["Food tab"].waitForExistence(timeout: 15))
        app.buttons["Food tab"].tap()
        let delete = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "delete-logged-meal-")).firstMatch
        for _ in 0..<10 { if delete.exists && delete.isHittable { break }; app.swipeUp() }
        XCTAssertTrue(delete.exists, "Logged meals need an explicit visible deletion control")
        let entry = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "food-entry-actions-")).firstMatch
        XCTAssertTrue(entry.exists, "ScrollView rows must expose actions without relying on unsupported swipe actions")
        capture(app, "Food-visible-entry-and-meal-delete-controls")
        delete.tap()
        let confirm = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Delete food in ")).firstMatch
        XCTAssertTrue(confirm.waitForExistence(timeout: 3)); confirm.tap()
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label ENDSWITH %@", "food entries deleted")).firstMatch.waitForExistence(timeout: 3))
        XCTAssertFalse(delete.exists, "The emptied meal cannot offer deletion of nonexistent food")
        capture(app, "Food-deletion-confirmed")
        app.buttons["Undo"].tap()
        XCTAssertTrue(delete.waitForExistence(timeout: 3), "Undo restores the deleted meal entries")
        capture(app, "Food-deletion-undone")
    }

    func testFoodQuantityCorrectionScalesHistoricalNutrients() throws {
        let app = launch()
        XCTAssertTrue(app.buttons["Food tab"].waitForExistence(timeout: 15)); app.buttons["Food tab"].tap()
        let entry = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "food-entry-actions-")).firstMatch
        for _ in 0..<10 { if entry.exists && entry.isHittable { break }; app.swipeUp() }
        XCTAssertTrue(entry.exists); entry.tap()
        app.buttons["Edit quantity or details"].tap()
        let quantity = app.textFields["food-log-quantity"]
        XCTAssertTrue(quantity.waitForExistence(timeout: 5))
        quantity.tap()
        quantity.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: (quantity.value as? String ?? "").count))
        quantity.typeText("2")
        XCTAssertEqual(app.textFields["food-log-calories"].value as? String, "1500.0")
        XCTAssertEqual(app.textFields["food-log-protein"].value as? String, "75.0")
        capture(app, "Quantity-correction-scales-snapshot-macros")
        app.buttons["food-log-edit-save"].tap()
        XCTAssertTrue(app.navigationBars["Nutrition"].waitForExistence(timeout: 5))
        let correctedEntry = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "food-log-")).firstMatch
        XCTAssertTrue(correctedEntry.waitForExistence(timeout: 5)); correctedEntry.tap()
        XCTAssertTrue(app.textFields["food-log-calories"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.textFields["food-log-calories"].value as? String, "1500.0", "Corrected values must persist after reopening the editor")
        let delete = app.buttons["food-log-delete"]
        for _ in 0..<5 { if delete.isHittable { break }; app.swipeUp() }
        delete.tap(); app.buttons["Delete entry"].tap()
        XCTAssertTrue(app.staticTexts["Entry deleted"].waitForExistence(timeout: 3))
        app.buttons["Undo"].tap()
        XCTAssertFalse(app.staticTexts["Entry deleted"].exists)
        XCTAssertEqual(app.textFields["food-log-calories"].value as? String, "1500.0", "Undo must restore the corrected snapshot, not an obsolete definition")

    }

    func testCompleteFoodLibraryOpensUnitGroupsAndRequiresQuantityConfirmation() throws {
        let app = launch()
        XCTAssertTrue(app.buttons["Food tab"].waitForExistence(timeout: 15)); app.buttons["Food tab"].tap()
        capture(app, "Food-upper-layout-preserved")
        let library = app.buttons["food-full-library"]
        for _ in 0..<12 {
            if library.exists && library.isHittable && library.frame.maxY < app.buttons["Food tab"].frame.minY - 12 { break }
            app.swipeUp()
        }
        XCTAssertTrue(library.isHittable)
        capture(app, "Food-lower-theme-cards")
        library.tap()
        XCTAssertTrue(app.navigationBars["Food Library"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Create custom food"].exists)
        let quickAdd = app.buttons["Quick Add"].firstMatch
        for _ in 0..<8 { if quickAdd.isHittable { break }; app.swipeUp() }
        XCTAssertTrue(quickAdd.isHittable)
        capture(app, "Full-food-library-unit-groups")
        quickAdd.tap()
        XCTAssertTrue(app.buttons["food-confirm-log"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.textFields["food-quantity"].exists)
        capture(app, "Library-quick-add-explicit-quantity-confirmation")
        app.buttons["Cancel"].tap()
        XCTAssertTrue(app.navigationBars["Food Library"].waitForExistence(timeout: 5))
        app.buttons["Edit"].firstMatch.tap()
        XCTAssertTrue(app.navigationBars["Edit food definition"].waitForExistence(timeout: 5))
        let archive = app.buttons["Archive food definition"]
        for _ in 0..<6 { if archive.isHittable { break }; app.swipeUp() }
        XCTAssertTrue(archive.isHittable); archive.tap()
        app.buttons["Archive definition"].tap()
        XCTAssertTrue(app.navigationBars["Food Library"].waitForExistence(timeout: 5))
        let showArchived = app.switches["Show archived definitions"]
        for _ in 0..<6 { if showArchived.isHittable { break }; app.swipeDown() }
        showArchived.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
        XCTAssertEqual(showArchived.value as? String, "1", "The archive filter must actually switch on before looking for restored definitions")
        capture(app, "Food-library-archive-filter-enabled")
        let restore = app.buttons["Restore definition"].firstMatch
        for _ in 0..<6 { if restore.isHittable { break }; app.swipeUp() }
        XCTAssertTrue(restore.isHittable)
        capture(app, "Food-library-reversible-definition-archive")
        restore.tap()
        XCTAssertFalse(restore.exists, "Restored definitions return to Quick Add without creating another definition")
    }

    private func capture(_ app: XCUIApplication, _ name: String) {
        let image = XCTAttachment(screenshot: app.screenshot()); image.name = name; image.lifetime = .keepAlways; add(image)
    }
}
