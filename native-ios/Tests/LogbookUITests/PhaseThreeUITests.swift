import XCTest

final class PhaseThreeUITests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }

    func testAllSixAnatomicalSplitMapsAndUnknownWorkout() throws {
        let app = launch(extra: ["--qa-anatomy-review"])
        let expected = [
            ("Back and Hamstrings", "Hamstrings · Lats · Lower back · Upper back"),
            ("Chest and Shoulders", "Chest · Shoulders"),
            ("Back and Biceps", "Biceps · Lats · Lower back · Upper back"),
            ("Shoulders and Triceps", "Shoulders · Triceps"),
            ("Quads and Hamstrings", "Hamstrings · Quadriceps"),
            ("Arms and Calves", "Biceps · Calves · Triceps"),
            ("Custom workout", "No targets configured")
        ]
        for (title, targets) in expected {
            XCTAssertTrue(app.staticTexts["anatomy-review-title"].waitForExistence(timeout: 10))
            XCTAssertEqual(app.staticTexts["anatomy-review-title"].label, title)
            XCTAssertEqual(app.staticTexts["anatomy-review-targets"].label, targets)
            capture(app, "Phase3-Anatomy-\(title)")
            app.buttons["anatomy-review-next"].tap()
        }
    }

    func testExplicitEmptyChestShouldersTargetsRenderAndPersistWithoutStartingEmptyPlan() throws {
        let app = launch(extra: ["--qa-empty-chest-shoulders"])
        XCTAssertTrue(app.buttons["Training tab"].waitForExistence(timeout: 12)); app.buttons["Training tab"].tap()
        XCTAssertTrue(app.buttons["training-configure-empty"].waitForExistence(timeout: 5))
        app.buttons["training-configure-empty"].tap()
        XCTAssertTrue(app.staticTexts["workout-target-summary"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["workout-target-summary"].label, "Chest · Shoulders")
        XCTAssertFalse(app.buttons["workout-template-start"].exists)
        XCTAssertTrue(app.buttons["workout-empty-add-exercises"].exists)
        let configure = app.buttons["workout-configure-targets"]
        for _ in 0..<4 { if configure.isHittable { break }; app.swipeUp() }
        capture(app, "Exact-Chest-and-Shoulders-zero-exercises")
        configure.tap()
        XCTAssertTrue(app.buttons["Use exercise metadata"].waitForExistence(timeout: 3), "The entire Edit targets control must open its menu")
        for _ in 0..<4 { if app.buttons["Quadriceps"].exists { break }; app.swipeUp() }
        XCTAssertTrue(app.buttons["Quadriceps"].waitForExistence(timeout: 3)); app.buttons["Quadriceps"].tap()
        XCTAssertEqual(app.staticTexts["workout-target-summary"].label, "Chest · Quadriceps · Shoulders")
        capture(app, "Explicit-empty-plan-targets-and-safe-Add-Exercises")
        app.terminate(); app.launch()
        XCTAssertTrue(app.buttons["Training tab"].waitForExistence(timeout: 12)); app.buttons["Training tab"].tap()
        app.buttons["training-configure-empty"].tap()
        XCTAssertTrue(app.staticTexts["workout-target-summary"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["workout-target-summary"].label, "Chest · Quadriceps · Shoulders", "Explicit configuration must persist with zero exercises")
        XCTAssertFalse(app.buttons["workout-template-start"].exists)
    }

    func testPlannedExerciseVisibleActionsMoveReplaceAndConfirmRemoval() throws {
        let app = launch()
        XCTAssertTrue(app.buttons["Training tab"].waitForExistence(timeout: 12)); app.buttons["Training tab"].tap()
        app.buttons["Preview Workout"].tap()
        let actions = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "planned-exercise-actions-"))
        for _ in 0..<8 { if actions.firstMatch.exists && actions.firstMatch.isHittable { break }; app.swipeUp() }
        XCTAssertGreaterThanOrEqual(actions.count, 2)
        let firstID = String(actions.element(boundBy: 0).identifier.dropFirst("planned-exercise-actions-".count))
        let secondID = String(actions.element(boundBy: 1).identifier.dropFirst("planned-exercise-actions-".count))
        let menu = app.buttons["planned-exercise-actions-\(firstID)"]
        menu.tap(); app.buttons["Move down"].tap()
        XCTAssertGreaterThan(app.buttons["planned-exercise-\(firstID)"].frame.minY, app.buttons["planned-exercise-\(secondID)"].frame.minY)
        menu.tap(); app.buttons["Replace exercise"].tap()
        XCTAssertTrue(app.navigationBars["Choose exercise"].waitForExistence(timeout: 5))
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 5)); search.tap(); search.typeText("Flat barbell bench press")
        let replacement = app.buttons["exercise-picker-result-builtin-2"]
        XCTAssertTrue(replacement.waitForExistence(timeout: 5)); replacement.tap()
        let changed = app.buttons["planned-exercise-\(firstID)"]
        XCTAssertTrue(changed.waitForExistence(timeout: 5)); XCTAssertTrue(changed.label.contains("Flat barbell bench press"))
        capture(app, "Plan-actions-reorder-and-replacement-preserve-row")
        menu.tap(); app.buttons["Remove exercise"].tap()
        let confirmation = app.sheets["Remove planned exercise?"]
        XCTAssertTrue(confirmation.waitForExistence(timeout: 3), "Removal must require explicit confirmation")
        if app.buttons["Cancel"].exists { app.buttons["Cancel"].tap() }
        else {
            // iOS 27 adapts a menu-origin confirmation to a dismissible popover.
            let outsideY = min(0.9, (confirmation.frame.maxY + 40) / app.frame.height)
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: outsideY)).tap()
        }
        let dismissed = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: confirmation)
        XCTAssertEqual(XCTWaiter.wait(for: [dismissed], timeout: 3), .completed)
        XCTAssertTrue(changed.exists, "Cancelling or dismissing must preserve the exercise")
        menu.tap(); app.buttons["Remove exercise"].tap()
        app.buttons["Remove Flat barbell bench press"].tap()
        let removed = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: changed)
        XCTAssertEqual(XCTWaiter.wait(for: [removed], timeout: 5), .completed)
        capture(app, "Plan-exercise-removal-requires-confirmation")
    }

    func testFoodQuickActionsAndPersonalLibraryKeepSelectedDate() throws {
        let app = launch()
        XCTAssertTrue(app.buttons["Food tab"].waitForExistence(timeout: 15))
        app.buttons["Food tab"].tap()
        XCTAssertTrue(app.staticTexts["food-date-key"].waitForExistence(timeout: 8))
        app.buttons["food-day-previous"].tap()
        let selected = app.staticTexts["food-date-key"].label
        capture(app, "Phase3-Food-summary")
        for (id, title) in [("personal", "My Foods"), ("recent", "Recent Foods"), ("search", "Search Foods")] {
            if id == "personal" { app.buttons["Nutrition options"].tap() }
            else { app.buttons["food-add-food"].tap() }
            let action = id == "personal" ? app.buttons["food-library-personal"] : app.buttons.matching(identifier: "food-option-\(id)").firstMatch
            XCTAssertTrue(action.waitForExistence(timeout: 5)); action.tap()
            XCTAssertTrue(app.navigationBars[title].waitForExistence(timeout: 8))
            capture(app, "Phase3-Food-\(id)")
            app.buttons["food-add-done"].tap()
            XCTAssertTrue(app.staticTexts["food-date-key"].waitForExistence(timeout: 5))
            XCTAssertEqual(app.staticTexts["food-date-key"].label, selected)
        }
    }

    func testSettingsAndHomeUseSharedGalleryWithPageManagement() throws {
        let app = launch()
        XCTAssertTrue(app.buttons["Settings tab"].waitForExistence(timeout: 15))
        app.buttons["Settings tab"].tap()
        let edit = app.buttons["Edit pages and widgets"]
        if !edit.isHittable { app.swipeUp() }
        XCTAssertTrue(edit.waitForExistence(timeout: 8)); edit.tap()
        XCTAssertTrue(app.navigationBars["Widget Gallery"].waitForExistence(timeout: 8))
        capture(app, "Phase3-Settings-gallery")
        app.buttons["Pages & Layout"].tap()
        XCTAssertTrue(app.navigationBars["Manage Pages"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.textFields["Page name"].firstMatch.exists)
        let tidy = app.buttons["Preview Smart Tidy"]
        for _ in 0..<4 { if tidy.exists { break }; app.swipeUp() }
        XCTAssertTrue(tidy.exists)
        capture(app, "Phase3-Page-management")
        let newPage = app.textFields["New page name"]
        for _ in 0..<4 { if newPage.isHittable { break }; app.swipeDown() }
        XCTAssertTrue(newPage.isHittable)
        newPage.tap()
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 5))
        newPage.typeText("QA Temporary Page")
        // CI #216 recorded Q at assertion time and QA in its final frame:
        // native keyboard events were still being delivered after typeText.
        let inputDelivered = XCTNSPredicateExpectation(
            predicate: NSPredicate { _, _ in newPage.value as? String == "QA Temporary Page" }, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [inputDelivered], timeout: 8), .completed)
        XCTAssertEqual(newPage.value as? String, "QA Temporary Page")
        app.buttons["Add"].tap()
        let remove = app.buttons["Remove QA Temporary Page page"]
        for _ in 0..<4 { if remove.isHittable { break }; app.swipeUp() }
        XCTAssertTrue(remove.isHittable); remove.tap()
        XCTAssertFalse(app.textFields.containing(NSPredicate(format: "value == %@", "QA Temporary Page")).firstMatch.exists)
        app.terminate(); app.launch()
        XCTAssertTrue(app.buttons["Daily page"].waitForExistence(timeout: 15))
        XCTAssertFalse(app.buttons["QA Temporary Page page"].exists, "Page removal must survive relaunch")
    }

    func testInternalPagesUseLightDarkAndOceanThemesWithoutObscuringDate() throws {
        for theme in ["default", "midnight-glass", "ocean-breeze"] {
            for empty in [false, true] {
                let app = launch(extra: ["--qa-theme=\(theme)"] + (empty ? ["--qa-empty-home"] : []))
                XCTAssertTrue(app.buttons["Sleep tab"].waitForExistence(timeout: 15))
                app.buttons["Sleep tab"].tap()
                let date = app.staticTexts["sleep-journal-date"]
                XCTAssertTrue(date.waitForExistence(timeout: 8))
                XCTAssertGreaterThanOrEqual(date.frame.minY, app.navigationBars["Sleep"].frame.maxY, "The date must remain below the safe navigation header")
                capture(app, "Phase3-\(theme)-\(empty ? "empty" : "populated")-Sleep")
                back(from: "Sleep", in: app)
                XCTAssertTrue(app.buttons["Food tab"].waitForExistence(timeout: 8)); app.buttons["Food tab"].tap()
                XCTAssertTrue(app.staticTexts["food-calories-total"].waitForExistence(timeout: 8))
                capture(app, "Phase3-\(theme)-\(empty ? "empty" : "populated")-Food")
                back(from: "Nutrition", in: app)
                XCTAssertTrue(app.buttons["History tab"].waitForExistence(timeout: 8)); app.buttons["History tab"].tap()
                XCTAssertTrue(app.buttons["history-category-sleep"].waitForExistence(timeout: 8))
                capture(app, "Phase3-\(theme)-\(empty ? "empty" : "populated")-History")
                app.terminate()
            }
        }
    }

    private func back(from title: String, in app: XCUIApplication) {
        let navigation = app.navigationBars[title]
        XCTAssertTrue(navigation.waitForExistence(timeout: 5))
        navigation.buttons.firstMatch.tap()
        let departed = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: navigation)
        XCTAssertEqual(XCTWaiter.wait(for: [departed], timeout: 5), .completed, "Back must finish before selecting another dock destination")
    }

    private func launch(extra: [String] = []) -> XCUIApplication {
        let app = XCUIApplication()
        if app.state != .notRunning { app.terminate() }
        app.launchArguments = ["--ui-testing", "--qa-storage-id=\(UUID().uuidString)"] + extra
        app.launch()
        return app
    }
    private func capture(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name; attachment.lifetime = .keepAlways; add(attachment)
    }
}
