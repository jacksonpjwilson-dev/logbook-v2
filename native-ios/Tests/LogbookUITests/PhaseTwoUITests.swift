import XCTest

final class PhaseTwoUITests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }

    func testManualCycleSelectionPersistsWithoutStartingSession() throws {
        let app = launch()
        app.buttons["Training page"].tap()
        let second = app.buttons["training-split-workout-2"]
        XCTAssertTrue(second.waitForExistence(timeout: 5))
        let original = second.label
        XCTAssertFalse(original.contains("next scheduled"))
        second.tap()
        app.buttons["Set as Next Workout"].tap()
        XCTAssertTrue(app.buttons["training-split-workout-1"].label.contains("next scheduled"))
        app.buttons["Daily page"].tap()
        XCTAssertEqual(app.buttons["start-next-workout"].label, "Start workout", "Setting next must not start a session")
        let selected = app.descendants(matching: .any)["home-widget-next"].label
        XCTAssertTrue(selected.contains("Lower Body"))
        app.terminate(); app.launch()
        XCTAssertTrue(app.buttons["home-widget-kcal"].waitForExistence(timeout: 15))
        XCTAssertTrue(app.descendants(matching: .any)["home-widget-next"].label.contains("Lower Body"))
        app.buttons["Training page"].tap()
        app.buttons["training-split-workout-1"].tap()
        app.buttons["View Workout"].tap()
        XCTAssertTrue(app.buttons["workout-template-set-next"].waitForExistence(timeout: 5))
        capture(app, "Phase2-Workout-detail")
    }

    func testGalleryRejectsFullPageAndAddsWithoutReplacingWidgets() throws {
        let app = launch()
        app.buttons["Edit Home Screen"].tap()
        app.buttons["Add widgets"].tap()
        XCTAssertTrue(app.navigationBars["Widget Gallery"].waitForExistence(timeout: 5))
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 4)); search.tap(); search.typeText("Water"); app.buttons["keyboard-done"].tap()
        app.buttons["gallery-water"].tap()
        app.buttons["gallery-add-widget"].tap()
        XCTAssertTrue(app.alerts["Not enough room"].waitForExistence(timeout: 4))
        capture(app, "Phase2-Gallery-placement-validation")
        app.alerts.buttons["OK"].tap()
        app.buttons["Back"].tap()
        app.buttons["Done"].tap()
        XCTAssertTrue(app.buttons["Remove Calories left widget"].exists)
        app.buttons["Remove Calories left widget"].tap()
        app.buttons["Add widgets"].tap()
        let nextSearch = app.searchFields.firstMatch
        XCTAssertTrue(nextSearch.waitForExistence(timeout: 4)); nextSearch.tap(); nextSearch.typeText("Water"); app.buttons["keyboard-done"].tap()
        app.buttons["gallery-water"].tap()
        app.buttons["gallery-add-widget"].tap()
        XCTAssertTrue(app.buttons["Finish editing Home Screen"].waitForExistence(timeout: 5))
        app.buttons["Finish editing Home Screen"].tap()
        XCTAssertTrue(app.buttons["home-widget-water"].exists)
        XCTAssertTrue(app.otherElements["home-widget-streak"].exists)
        XCTAssertTrue(app.otherElements["home-widget-vitals"].exists)
        capture(app, "Phase2-Gallery-added-widget")
        app.buttons["Edit Home Screen"].tap()
        let habits = app.otherElements["home-widget-streak"]
        let checkIn = app.otherElements["home-widget-vitals"]
        XCTAssertTrue(habits.exists && checkIn.exists)
        XCTAssertLessThan(habits.frame.midX, checkIn.frame.midX)
        habits.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))
            .press(forDuration: 1.0, thenDragTo: checkIn.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)), withVelocity: .slow, thenHoldForDuration: 0.8)
        let moved = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in habits.frame.midX > checkIn.frame.midX }, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [moved], timeout: 5), .completed, "Dragging onto an occupied cell must reflow without dropping a widget")
        app.buttons["resize-home-widget-streak"].tap()
        XCTAssertTrue(app.buttons["Medium"].waitForExistence(timeout: 4))
        let medium = app.buttons["Medium"].firstMatch
        let visibleMenuItem = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
            guard medium.exists else { return false }
            let frame = medium.frame
            return frame.width > 0 && frame.height > 0 && frame.midX.isFinite && frame.midY.isFinite
                && app.frame.contains(CGPoint(x: frame.midX, y: frame.midY))
        }, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [visibleMenuItem], timeout: 10), .completed, "The native resize option must have a real visible frame")
        medium.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        let resized = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in habits.frame.width > checkIn.frame.width * 1.8 }, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [resized], timeout: 5), .completed, "Resize uses the available cells and preserves the neighbouring widget")
        XCTAssertTrue(app.buttons["home-widget-water"].exists)
        XCTAssertTrue(app.descendants(matching: .any)["home-widget-next"].exists)
        app.buttons["Finish editing Home Screen"].tap()
        capture(app, "Phase2-Direct-drag-resize")
    }

    func testCompactWorkoutCalendarFitsAndRoutesExactDate() throws {
        let app = launch()
        app.buttons["Edit Home Screen"].tap()
        app.buttons["Remove Calories left widget"].tap()
        app.buttons["Add widgets"].tap()
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        search.tap(); search.typeText("Workout Calendar"); app.buttons["keyboard-done"].tap()
        app.buttons["gallery-preset-Workout Calendar"].tap()
        let previews = app.descendants(matching: .any)["gallery-size-previews"].firstMatch
        XCTAssertTrue(previews.waitForExistence(timeout: 5))
        previews.swipeRight()
        XCTAssertTrue(app.staticTexts["Medium"].isHittable)
        app.buttons["gallery-add-widget"].tap()
        XCTAssertTrue(app.buttons["Finish editing Home Screen"].waitForExistence(timeout: 5))
        app.buttons["Finish editing Home Screen"].tap()
        let widget = app.descendants(matching: .any)["home-widget-workout-calendar"].firstMatch
        XCTAssertTrue(widget.waitForExistence(timeout: 5))
        let month = app.descendants(matching: .any)["training-calendar-month-label"].firstMatch
        let original = month.label
        app.buttons["training-calendar-previous"].tap()
        XCTAssertNotEqual(month.label, original)
        app.buttons["training-calendar-next"].tap()
        XCTAssertEqual(month.label, original)
        let days = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "training-calendar-day-"))
        XCTAssertEqual(days.count, 7)
        for day in days.allElementsBoundByIndex {
            XCTAssertGreaterThanOrEqual(day.frame.minY, widget.frame.minY - 2)
            XCTAssertLessThanOrEqual(day.frame.maxY, widget.frame.maxY + 2)
        }
        let selected = days.element(boundBy: 3)
        let expected = String(selected.identifier.dropFirst("training-calendar-day-".count))
        capture(app, "Phase2-Compact-workout-calendar")
        selected.tap()
        XCTAssertTrue(app.navigationBars["Workout Calendar"].waitForExistence(timeout: 5))
        let date = app.staticTexts["workout-calendar-selected-date"]
        if !date.isHittable { app.swipeUp() }
        XCTAssertTrue(date.waitForExistence(timeout: 5))
        XCTAssertEqual(date.value as? String, expected, "The displayed workout-history date must match the tapped date")
        let parser = DateFormatter()
        parser.locale = Locale(identifier: "en_US_POSIX")
        parser.timeZone = .current
        parser.dateFormat = "yyyy-MM-dd"
        let expectedDate = try XCTUnwrap(parser.date(from: expected))
        XCTAssertEqual(date.label, expectedDate.formatted(date: .complete, time: .omitted), "The visible date label must also match the selected calendar day")
        capture(app, "Phase2-Compact-calendar-exact-date")
    }

    func testReadOnlyCalendarReviewKeepsDateGeometryAccessible() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing", "--qa-widget-review", "--qa-calendar-review", "--qa-storage-id=\(UUID().uuidString)"]
        app.launch()
        let label = app.staticTexts["qa-widget-label"]
        XCTAssertTrue(label.waitForExistence(timeout: 15))
        XCTAssertEqual(label.label, "calheat-Workout Calendar-medium")
        let calendar = app.descendants(matching: .any)["qa-widget-renderer"].firstMatch
        XCTAssertTrue(calendar.exists)
        let days = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "training-calendar-day-"))
        XCTAssertEqual(days.count, 7, "A read-only preview must still expose each rendered date for geometry verification")
        XCTAssertFalse(days.firstMatch.isEnabled, "Reviewing geometry must not enable data-changing actions")
        for day in days.allElementsBoundByIndex {
            XCTAssertGreaterThanOrEqual(day.frame.minY, calendar.frame.minY - 2)
            XCTAssertLessThanOrEqual(day.frame.maxY, calendar.frame.maxY + 2)
        }
        capture(app, "Phase2-Read-only-calendar-geometry")
    }

    func testEveryLibraryWidgetHasEmptyAndPopulatedSizeCaptures() throws {
        for empty in [false, true] {
            let app = XCUIApplication()
            app.launchArguments = ["--ui-testing", "--qa-widget-review", "--qa-storage-id=\(UUID().uuidString)"]
            if empty { app.launchArguments.append("--qa-empty-home") }
            app.launch()
            let title = app.staticTexts["qa-widget-label"]
            XCTAssertTrue(title.waitForExistence(timeout: 15))
            var count = 0
            repeat {
                let before = title.label
                if before.contains("Workout Calendar") && !before.hasSuffix("small") {
                    let calendar = app.descendants(matching: .any)["qa-widget-renderer"].firstMatch
                    let days = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "training-calendar-day-"))
                    XCTAssertTrue(calendar.exists)
                    XCTAssertGreaterThan(days.count, 0)
                    for day in days.allElementsBoundByIndex {
                        XCTAssertGreaterThanOrEqual(day.frame.minY, calendar.frame.minY - 2)
                        XCTAssertLessThanOrEqual(day.frame.maxY, calendar.frame.maxY + 2, "Calendar dates must remain inside their selected widget footprint")
                    }
                }
                capture(app, "Library-\(empty ? "empty" : "populated")-\(before)")
                count += 1
                let next = app.buttons["qa-widget-next"]
                if !next.isEnabled { break }
                next.tap()
                let changed = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label != %@", before), object: title)
                XCTAssertEqual(XCTWaiter.wait(for: [changed], timeout: 4), .completed)
            } while count < 200
            XCTAssertGreaterThanOrEqual(count, 38 * 3, "All existing kinds need each of their three size captures, plus dashboard variants")
            XCTAssertFalse(app.buttons["qa-widget-next"].isEnabled, "The capture inventory must reach the final widget")
            app.terminate()
        }
    }

    func testPersonalizedTitlesFitEveryPageForShortLongAndMissingNames() throws {
        for (name, expected) in [("Jackson", "Jackson's Logbook"), ("Ada", "Ada's Logbook"), ("Alexandrianna-Verylongname", "Alexandrianna-Verylongname's Logbook"), ("", "Logbook")] {
            let app = XCUIApplication()
            app.launchArguments = ["--ui-testing", "--qa-storage-id=\(UUID().uuidString)", "--qa-profile-name=\(name)"]
            app.launch()
            XCTAssertTrue(app.buttons["home-widget-kcal"].waitForExistence(timeout: 15))
            for page in ["Daily", "Training", "Nutrition", "Progress"] {
                app.buttons["\(page) page"].tap()
                let title = app.descendants(matching: .any)["home-personalized-title"]
                XCTAssertEqual(title.label, expected)
                XCTAssertFalse(title.frame.intersects(app.buttons["Edit Home Screen"].frame), "The title must not cover Edit")
                XCTAssertLessThanOrEqual(title.frame.maxX, app.staticTexts["home-page-title"].frame.minX, "The complete personalized title must not overlap the current page")
                XCTAssertLessThanOrEqual(title.frame.height, 40, "The personalized header remains one line")
                capture(app, "Profile-\(name.isEmpty ? "missing" : name)-\(page)")
            }
            app.terminate()
        }
    }

    private func launch() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing", "--qa-training-split-eight", "--qa-storage-id=\(UUID().uuidString)"]
        if app.state != .notRunning { app.terminate() }
        app.launch()
        XCTAssertTrue(app.buttons["home-widget-kcal"].waitForExistence(timeout: 15))
        return app
    }
    private func capture(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot()); attachment.name = name; attachment.lifetime = .keepAlways; add(attachment)
    }
}
