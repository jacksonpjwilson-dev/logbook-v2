import XCTest

final class BackupImportUITests: XCTestCase {
    func testPreviewConfirmationAndRetainedArchive() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing", "--qa-storage-id=\(UUID().uuidString)", "--qa-import-review"]
        app.launch()
        XCTAssertTrue(app.buttons["import-load-synthetic"].waitForExistence(timeout: 15))
        app.buttons["import-load-synthetic"].tap()
        reveal(app.buttons["Preview import"], in: app)
        app.buttons["Preview import"].tap()
        let fileCalories = app.descendants(matching: .any).matching(identifier: "import-food-calories").firstMatch
        reveal(fileCalories, in: app)
        XCTAssertTrue(fileCalories.exists)
        let caloriesValue = fileCalories.value as? String ?? ""
        XCTAssertEqual(Double(caloriesValue.components(separatedBy: " ").first ?? ""), 200, "50 g at 4 kcal/g must preview 200 kcal")
        XCTAssertTrue(caloriesValue.hasSuffix(" kcal"))
        let apply = app.buttons["Import and preserve current data"]
        reveal(apply, in: app)
        XCTAssertTrue(apply.exists)
        apply.tap()
        let confirm = app.buttons["Create safety backup and import"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 5))
        confirm.tap()
        let saved = app.staticTexts["Records saved on this device"]
        reveal(saved, in: app)
        XCTAssertTrue(saved.waitForExistence(timeout: 5))
        reveal(app.staticTexts["Retained legacy archives"], in: app)
        XCTAssertTrue(app.buttons["Share pre-import safety backup"].exists)
        let image = XCTAttachment(screenshot: app.screenshot())
        image.name = "JSON-import-complete-and-archive"; image.lifetime = .keepAlways; add(image)
    }
    func testSettingsNutritionTargetsCanSaveAndReopenWithoutNavigationCrash() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing", "--qa-storage-id=\(UUID().uuidString)", "--qa-legacy-supplements"]
        app.launch()
        XCTAssertTrue(app.buttons["Settings tab"].waitForExistence(timeout: 15))
        app.buttons["Settings tab"].tap()
        reveal(app.buttons["settings-nutrition-targets"], in: app)
        app.buttons["settings-nutrition-targets"].tap()
        let field = app.textFields["nutrition-target-calories"]
        XCTAssertTrue(field.waitForExistence(timeout: 8))
        field.tap()
        let text = field.value as? String ?? ""
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: text.count) + "2200")
        app.navigationBars["Nutrition targets"].buttons["Save"].tap()
        XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 5))
        for _ in 0..<2 {
            reveal(app.buttons["settings-nutrition-targets"], in: app)
            app.buttons["settings-nutrition-targets"].tap()
            XCTAssertTrue(field.waitForExistence(timeout: 5))
            XCTAssertEqual(field.value as? String, "2200")
            let image = XCTAttachment(screenshot: app.screenshot()); image.name = "Settings-nutrition-targets-reopen"; image.lifetime = .keepAlways; add(image)
            app.navigationBars["Nutrition targets"].buttons["Cancel"].tap()
        }
        XCTAssertEqual(app.state, .runningForeground)
    }
    func testRepairedImportedSupplementsCountAlongsideManualVitaminC() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing", "--qa-storage-id=\(UUID().uuidString)", "--qa-legacy-supplements"]
        app.launch()
        let widget = app.buttons["checkin-supplements"]
        XCTAssertTrue(widget.waitForExistence(timeout: 15))
        XCTAssertTrue(widget.label.contains("0 of 4 taken"))
        widget.tap()
        for name in ["Creatine", "Vitamin D", "Omega", "Vitamin C"] {
            let take = app.buttons["Mark \(name) taken"]
            reveal(take, in: app)
            XCTAssertTrue(take.isEnabled, "Imported supplements must have a usable schedule")
            take.tap()
            XCTAssertTrue(app.buttons["Undo \(name)"].exists)
        }
        app.navigationBars["Sleep & Check-ins"].buttons.firstMatch.tap()
        XCTAssertTrue(widget.waitForExistence(timeout: 5))
        XCTAssertTrue(widget.label.contains("4 of 4 taken"))
        let image = XCTAttachment(screenshot: app.screenshot()); image.name = "Imported-supplements-widget-four-of-four"; image.lifetime = .keepAlways; add(image)
        app.terminate(); app.launch()
        XCTAssertTrue(widget.waitForExistence(timeout: 15))
        XCTAssertTrue(widget.label.contains("4 of 4 taken"), "Dose links and repaired schedules must persist")
    }
    func testAllHistoryCategoriesAndSettingsDestinationsStayInNavigation() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing", "--qa-storage-id=\(UUID().uuidString)"]
        app.launch()
        XCTAssertTrue(app.buttons["History tab"].waitForExistence(timeout: 15))
        app.buttons["History tab"].tap()
        for (key, title) in [("training", "Workout Calendar"), ("nutrition", "Food History"), ("weight", "Weight History"), ("sleep", "Sleep History"), ("supplements", "Supplements History"), ("habits", "Habits History")] {
            let link = app.buttons["history-category-" + key]
            reveal(link, in: app)
            link.tap()
            XCTAssertTrue(app.navigationBars[title].waitForExistence(timeout: 8), "History category \(key) must open without a navigation trap")
            let image = XCTAttachment(screenshot: app.screenshot()); image.name = "Navigation-" + key; image.lifetime = .keepAlways; add(image)
            app.navigationBars[title].buttons.firstMatch.tap()
            XCTAssertTrue(app.navigationBars["History"].waitForExistence(timeout: 5))
        }
        app.navigationBars["History"].buttons.firstMatch.tap()
        XCTAssertTrue(app.buttons["Settings tab"].waitForExistence(timeout: 5))
        app.buttons["Settings tab"].tap()
        for (label, title) in [("Your profile", "Your profile"), ("Training reminders", "Reminders"), ("Nutrition reminders", "Reminders"), ("Import JSON backup", "Import JSON")] {
            let link = app.buttons[label]
            reveal(link, in: app); link.tap()
            XCTAssertTrue(app.navigationBars[title].waitForExistence(timeout: 10))
            app.navigationBars[title].buttons.firstMatch.tap()
            XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 5))
        }
        XCTAssertEqual(app.state, .runningForeground)
    }
    private func reveal(_ element: XCUIElement, in app: XCUIApplication) {
        if element.exists && element.isHittable { return }
        let surface = app.collectionViews.firstMatch.exists ? app.collectionViews.firstMatch : (app.tables.firstMatch.exists ? app.tables.firstMatch : app)
        // Small drags keep compact-device rows from jumping past the viewport.
        for upward in [false, true] {
            for _ in 0..<(upward ? 40 : 30) {
                if element.exists && element.isHittable { return }
                let from = surface.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: upward ? 0.65 : 0.4))
                let to = surface.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: upward ? 0.4 : 0.65))
                from.press(forDuration: 0.05, thenDragTo: to)
            }
        }
        XCTFail("Required control was not reachable: \(element)")
    }
}
