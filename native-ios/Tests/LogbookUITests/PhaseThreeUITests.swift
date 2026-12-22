import XCTest
import CoreGraphics

final class PhaseThreeUITests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }

    func testExerciseLibrarySearchDetailsAndPlanReplacementRemainReachable() throws {
        let app = launch()
        XCTAssertTrue(app.buttons["Training tab"].waitForExistence(timeout: 12)); app.buttons["Training tab"].tap()
        let library = app.buttons["training-exercise-library"]
        for _ in 0..<7 { if library.exists && library.isHittable { break }; app.swipeUp() }
        XCTAssertTrue(library.waitForExistence(timeout: 5)); library.tap()
        XCTAssertTrue(app.navigationBars["Exercise Library"].waitForExistence(timeout: 5))
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 3)); search.tap(); search.typeText("Trap Bar Deadlift")
        let result = app.buttons["exercise-library-result-catalog-v2-trap-bar-deadlift"]
        XCTAssertTrue(result.waitForExistence(timeout: 5)); result.tap()
        let primary = app.descendants(matching: .any)["exercise-library-primary"].firstMatch
        XCTAssertTrue(primary.waitForExistence(timeout: 5))
        XCTAssertEqual(primary.value as? String, "Quadriceps · Glutes")
        XCTAssertTrue(app.buttons["exercise-library-add-to-workout"].exists)
        capture(app, "Exercise-library-structured-targets-technique-and-explicit-add")
        app.buttons["exercise-library-add-to-workout"].tap()
        app.buttons["Upper Body"].tap()
        XCTAssertTrue(app.staticTexts["Added to Upper Body"].waitForExistence(timeout: 5))
        app.terminate(); app.launch()
        XCTAssertTrue(app.buttons["Training tab"].waitForExistence(timeout: 12)); app.buttons["Training tab"].tap()
        XCTAssertTrue(app.buttons["Preview Workout"].waitForExistence(timeout: 5)); app.buttons["Preview Workout"].tap()
        let added = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@ AND label CONTAINS %@", "planned-exercise-", "Trap Bar Deadlift")).firstMatch
        for _ in 0..<8 { if added.exists && added.isHittable { break }; app.swipeUp() }
        XCTAssertTrue(added.exists, "Adding from Library must persist in the selected plan after relaunch")
    }

    func testReviewedExerciseDemonstrationsRenderInLightAndDarkThemes() throws {
        for theme in ["default", "midnight-glass"] {
            let app = launch(extra: ["--qa-theme=\(theme)"])
            XCTAssertTrue(app.buttons["Training tab"].waitForExistence(timeout: 12)); app.buttons["Training tab"].tap()
            let library = app.buttons["training-exercise-library"]
            for _ in 0..<7 { if library.exists && library.isHittable { break }; app.swipeUp() }
            library.tap()
            let search = app.searchFields.firstMatch
            XCTAssertTrue(search.waitForExistence(timeout: 5)); search.tap(); search.typeText("Flat barbell bench press")
            let result = app.buttons["exercise-library-result-builtin-2"]
            XCTAssertTrue(result.waitForExistence(timeout: 5)); result.tap()
            let demonstration = app.descendants(matching: .any)["exercise-library-demonstration"].firstMatch
            XCTAssertTrue(demonstration.waitForExistence(timeout: 5))
            XCTAssertGreaterThan(demonstration.frame.width, 100)
            XCTAssertGreaterThan(demonstration.frame.height, 100)
            let screenshot = capture(app, "Reviewed-exercise-demonstration-\(theme)")
            try assertDemonstrationInk(screenshot, within: demonstration.frame, screenWidth: app.frame.width)
        }
    }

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
        XCTAssertTrue(actions.firstMatch.waitForExistence(timeout: 5))
        let firstID = String(actions.firstMatch.identifier.dropFirst("planned-exercise-actions-".count))
        let menu = app.buttons["planned-exercise-actions-\(firstID)"]
        menu.tap()
        XCTAssertFalse(app.buttons["Move up"].exists, "The initial first exercise cannot move upward")
        XCTAssertTrue(app.buttons["Move down"].exists, "The plan must contain a following exercise")
        app.buttons["Move down"].tap()
        for _ in 0..<8 { if menu.exists && menu.isHittable && menu.frame.maxY < app.frame.maxY - 90 { break }; app.swipeUp() }
        menu.tap()
        XCTAssertTrue(app.buttons["Move up"].exists, "Moving the same record down must change its actual position; compact Lists need not mount both rows together")
        app.buttons["Replace exercise"].tap()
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
        try reviewInternalPages(themes: ["default", "midnight-glass", "ocean-breeze"])
    }

    func testMixedWallpaperHistoryRangeRemainsReadableAndSelectable() throws {
        for theme in ["ember-clay", "cocoa", "indigo-veil", "copper-coast", "basalt"] {
            let app = launch(extra: ["--qa-theme=\(theme)"])
            XCTAssertTrue(app.buttons["History tab"].waitForExistence(timeout: 15))
            app.buttons["History tab"].tap()
            XCTAssertTrue(app.navigationBars["Progress & History"].waitForExistence(timeout: 10))
            let range = app.segmentedControls["history-time-range"]
            XCTAssertTrue(range.waitForExistence(timeout: 8))
            range.buttons["7d"].tap()
            XCTAssertTrue(range.buttons["7d"].isSelected)
            capture(app, "Full-update-\(theme)-protected-history-range")
            app.terminate()
        }
    }

    func testPerformanceInternalPagesPreserveLightAndDarkWorkflows() throws {
        try reviewInternalPages(themes: ["olympian", "blueprint", "cocoa"], includeTraining: true)
    }

    private func reviewInternalPages(themes: [String], includeTraining: Bool = false) throws {
        for theme in themes {
            for empty in [false, true] {
                let app = launch(extra: ["--qa-theme=\(theme)"] + (empty ? ["--qa-empty-home"] : []))
                XCTAssertTrue(app.buttons["Sleep tab"].waitForExistence(timeout: 15))
                app.buttons["Sleep tab"].tap()
                let date = app.staticTexts["sleep-journal-date"]
                XCTAssertTrue(date.waitForExistence(timeout: 8))
                XCTAssertGreaterThanOrEqual(date.frame.minY, app.navigationBars["Sleep"].frame.maxY, "The date must remain below the safe navigation header")
                capture(app, "Phase3-\(theme)-\(empty ? "empty" : "populated")-Sleep")
                if includeTraining {
                    let history = app.buttons["sleep-history-link"]
                    for _ in 0..<8 { if history.isHittable { break }; app.swipeUp() }
                    XCTAssertTrue(history.isHittable)
                    capture(app, "Full-update-\(theme)-\(empty ? "empty" : "populated")-Sleep-lower")
                }
                back(from: "Sleep", in: app)
                XCTAssertTrue(app.buttons["Food tab"].waitForExistence(timeout: 8)); app.buttons["Food tab"].tap()
                XCTAssertTrue(app.staticTexts["food-calories-total"].waitForExistence(timeout: 8))
                capture(app, "Phase3-\(theme)-\(empty ? "empty" : "populated")-Food")
                if includeTraining {
                    let library = app.buttons["food-full-library"]
                    for _ in 0..<8 { if library.isHittable { break }; app.swipeUp() }
                    XCTAssertTrue(library.isHittable)
                    capture(app, "Full-update-\(theme)-\(empty ? "empty" : "populated")-Food-lower")
                }
                back(from: "Nutrition", in: app)
                XCTAssertTrue(app.buttons["History tab"].waitForExistence(timeout: 8)); app.buttons["History tab"].tap()
                XCTAssertTrue(app.buttons["history-category-sleep"].waitForExistence(timeout: 8))
                capture(app, "Phase3-\(theme)-\(empty ? "empty" : "populated")-History")
                if includeTraining {
                    back(from: "Progress & History", in: app)
                    app.buttons["Training tab"].tap()
                    XCTAssertTrue(app.navigationBars["Training"].waitForExistence(timeout: 8))
                    capture(app, "Full-update-\(theme)-\(empty ? "empty" : "populated")-Training-upper")
                    let library = app.buttons["training-exercise-library"]
                    for _ in 0..<8 { if library.isHittable { break }; app.swipeUp() }
                    XCTAssertTrue(library.isHittable)
                    capture(app, "Full-update-\(theme)-\(empty ? "empty" : "populated")-Training-lower")
                    library.tap()
                    XCTAssertTrue(app.navigationBars["Exercise Library"].waitForExistence(timeout: 5))
                }
                app.terminate()
            }
        }
    }

    func testFourteenPerformanceThemesActualDailyScreenshots() throws {
        let themes = ["ironworks", "blueprint", "olympian", "pulse", "titan", "sandstorm", "dune", "ember-clay", "olive-stone", "cocoa", "glacial-drift", "indigo-veil", "copper-coast", "basalt"]
        for theme in themes {
            let app = launch(extra: ["--qa-theme=\(theme)"])
            XCTAssertTrue(app.buttons["Daily page"].waitForExistence(timeout: 15))
            let title = app.descendants(matching: .any).matching(identifier: "home-personalized-title").firstMatch
            XCTAssertTrue(title.waitForExistence(timeout: 5))
            let calories = app.buttons["home-widget-kcal"]
            XCTAssertTrue(calories.exists)
            let dock = app.buttons["Food tab"]
            XCTAssertTrue(dock.isHittable)
            XCTAssertLessThan(calories.frame.maxY, dock.frame.minY)
            capture(app, "Full-update-theme-Daily-\(theme)")
            for (page, name) in [("Training page", "Training"), ("Nutrition page", "Nutrition"), ("Progress page", "Progress")] {
                app.buttons[page].tap()
                XCTAssertTrue(app.buttons[page].isSelected)
                capture(app, "Full-update-theme-\(name)-\(theme)")
            }
            app.terminate()
        }
    }

    func testPerformanceGalleryGroupsWholeTileSelectionAndPersistence() throws {
        let app = launch()
        XCTAssertTrue(app.buttons["Settings tab"].waitForExistence(timeout: 15)); app.buttons["Settings tab"].tap()
        let themeControl = app.buttons["settings-theme"]
        for _ in 0..<8 { if themeControl.isHittable { break }; app.swipeUp() }
        XCTAssertTrue(themeControl.isHittable); themeControl.tap()
        XCTAssertTrue(app.navigationBars["Theme Gallery"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Essentials"].exists)
        for id in ["soft-pastel", "mountain-dawn", "coastal-minimal", "teal-coral"] {
            XCTAssertFalse(app.buttons["theme-preview-\(id)"].exists)
        }
        let tile = app.buttons["theme-preview-dune"]
        for _ in 0..<32 {
            let top = app.navigationBars.firstMatch.frame.maxY
            if tile.exists && tile.frame.minY >= top && tile.frame.maxY < app.frame.maxY - 12 && tile.isHittable { break }
            let above = tile.exists && tile.frame.minY < top
            let scroll = app.scrollViews.firstMatch
            let from = scroll.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: above ? 0.35 : 0.65))
            let to = scroll.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: above ? 0.65 : 0.35))
            from.press(forDuration: 0.05, thenDragTo: to)
        }
        XCTAssertTrue(tile.isHittable)
        XCTAssertGreaterThanOrEqual(tile.frame.minY, app.navigationBars.firstMatch.frame.maxY)
        XCTAssertLessThan(tile.frame.maxY, app.frame.maxY - 12)
        capture(app, "Full-update-grouped-performance-gallery")
        tile.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.35)).tap()
        XCTAssertTrue(themeControl.waitForExistence(timeout: 5))
        XCTAssertTrue(themeControl.label.contains("Dune"), themeControl.label)
        app.terminate(); app.launch()
        XCTAssertTrue(app.buttons["Settings tab"].waitForExistence(timeout: 15)); app.buttons["Settings tab"].tap()
        for _ in 0..<8 { if themeControl.isHittable { break }; app.swipeUp() }
        XCTAssertTrue(themeControl.label.contains("Dune"), "Whole preview selection must persist after relaunch")
    }

    func testCompactDailyCardsKeepContentWithinTheirFootprints() throws {
        for theme in ["default", "olympian", "blueprint"] {
            let app = launch(extra: ["--qa-theme=\(theme)"])
            let habits = app.descendants(matching: .any).matching(identifier: "home-widget-streak").firstMatch
            XCTAssertTrue(habits.waitForExistence(timeout: 15))
            let count = app.staticTexts["habits-completion-count"]
            XCTAssertTrue(count.exists)
            for id in ["habit-sleep", "habit-weight", "habit-supplements"] {
                XCTAssertGreaterThanOrEqual(app.buttons[id].frame.height, 20, "Compact fitting must preserve the existing minimum interactive height")
            }
            XCTAssertLessThanOrEqual(count.frame.maxY, habits.frame.maxY - 5, "Completion text must fit above the rounded bottom edge")
            let checkIn = app.descendants(matching: .any).matching(identifier: "home-widget-vitals").firstMatch
            let supplements = app.buttons["checkin-supplements"]
            XCTAssertTrue(supplements.exists)
            XCTAssertLessThanOrEqual(supplements.frame.maxY, checkIn.frame.maxY - 5)
            capture(app, "Compact-daily-card-fitting-\(theme)")
            app.terminate()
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
    @discardableResult
    private func capture(_ app: XCUIApplication, _ name: String) -> XCUIScreenshot {
        // AX can exist before a push transition finishes compositing. Capture the
        // actual screen after a bounded settle, never a transient application crop.
        Thread.sleep(forTimeInterval: 0.5)
        let screenshot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name; attachment.lifetime = .keepAlways; add(attachment)
        return screenshot
    }

    private func assertDemonstrationInk(_ screenshot: XCUIScreenshot, within frame: CGRect, screenWidth: CGFloat) throws {
        let image = try XCTUnwrap(screenshot.image.cgImage)
        let scale = CGFloat(image.width) / screenWidth
        let inset = frame.insetBy(dx: 12, dy: 12)
        let crop = try XCTUnwrap(image.cropping(to: CGRect(x: inset.minX * scale, y: inset.minY * scale, width: inset.width * scale, height: inset.height * scale)))
        var pixels = [UInt8](repeating: 0, count: crop.width * crop.height * 4)
        let ink: Int = pixels.withUnsafeMutableBytes { bytes in
            guard let context = CGContext(data: bytes.baseAddress, width: crop.width, height: crop.height, bitsPerComponent: 8, bytesPerRow: crop.width * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return 0 }
            context.draw(crop, in: CGRect(x: 0, y: 0, width: crop.width, height: crop.height))
            let p = bytes.bindMemory(to: UInt8.self)
            return stride(from: 0, to: p.count, by: 4).filter { p[$0] < 70 && p[$0+1] < 70 && p[$0+2] < 70 }.count
        }
        XCTAssertGreaterThan(ink, max(100, crop.width * crop.height / 500), "A valid image AX container must contain the actual visible black-line demonstration, not a blank canvas")
    }
}
