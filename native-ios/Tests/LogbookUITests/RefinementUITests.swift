import XCTest

final class RefinementUITests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }

    func testHomePageCapturesShowMatchingContent() throws {
        for empty in [false, true] {
            let app = launch(empty: empty)
            for page in ["Daily", "Training", "Nutrition", "Progress"] {
                selectHomePage(page, in: app)
                let capture = XCTAttachment(screenshot: app.screenshot())
                capture.name = "Page-readiness-\(empty ? "empty" : "populated")-\(page)"
                capture.lifetime = .keepAlways
                add(capture)
            }
            app.terminate()
        }
    }

    func testEveryThemeKeepsSharedDailyWidgetsAndSelectionPersists() throws {
        executionTimeAllowance = 4200 // 70 real gallery/relaunch cycles plus280 page captures; bounded snapshot headroom.
        let titles = ["Default", "Modern Clean", "Sunset Vibes", "Ocean Breeze", "Monochrome Pro", "Premium Glass", "Midnight Luxe", "Cherry Blossom", "Arctic Mountain", "Slate Glass", "Midnight Glass", "Monochrome", "Neon Gradient", "Event Horizon", "Imperial", "Aurora", "Holographic", "Glacier", "Cybernetic", "Apex", "Obsidian Flame", "Ironworks", "Blueprint", "Olympian", "Pulse", "Titan", "Sandstorm", "Dune", "Ember Clay", "Olive Stone", "Cocoa", "Glacial Drift", "Indigo Veil", "Copper Coast", "Basalt"]
        let ids = ["default", "modern-clean", "sunset-vibes", "ocean-breeze", "monochrome-pro", "premium-glass", "midnight-luxe", "cherry-blossom", "arctic-mountain", "slate-glass", "midnight-glass", "monochrome", "neon-gradient", "event-horizon", "imperial", "aurora", "holographic", "glacier", "cybernetic", "apex", "obsidian-flame", "ironworks", "blueprint", "olympian", "pulse", "titan", "sandstorm", "dune", "ember-clay", "olive-stone", "cocoa", "glacial-drift", "indigo-veil", "copper-coast", "basalt"]
        for empty in [false, true] {
            let app = launch(empty: empty)
            for (index, id) in ids.enumerated() {
                app.buttons["Settings tab"].tap()
                app.buttons["settings-theme"].tap()
                XCTAssertTrue(app.navigationBars["Theme Gallery"].waitForExistence(timeout: 5), "The visible theme row opens the gallery")
                applyTheme(id, in: app)
                XCTAssertTrue(app.staticTexts[titles[index]].waitForExistence(timeout: 3), "Selected theme must match the preview")
                app.terminate()
                app.launch()
                XCTAssertTrue(app.buttons["home-widget-kcal"].waitForExistence(timeout: 15), id)
                XCTAssertTrue(app.otherElements["home-widget-streak"].exists, id)
                XCTAssertTrue(app.otherElements["home-widget-vitals"].exists, id)
                for page in ["Daily", "Training", "Nutrition", "Progress"] {
                    selectHomePage(page, in: app)
                    let screenshot = XCTAttachment(screenshot: app.screenshot())
                    screenshot.name = "\(id)-\(empty ? "empty" : "populated")-\(page)"
                    screenshot.lifetime = .keepAlways
                    add(screenshot)
                }
                selectHomePage("Daily", in: app)
                app.buttons["Settings tab"].tap()
                XCTAssertTrue(app.staticTexts[titles[index]].waitForExistence(timeout: 3), "Theme survives relaunch")
                app.navigationBars["Settings"].buttons.firstMatch.tap()
            }
        }
    }

    func testFreshSetupResumesAndOpensDashboard() throws {
        let app = launch(empty: true, setup: true)
        XCTAssertTrue(app.navigationBars["Welcome"].waitForExistence(timeout: 8))
        app.buttons["setup-continue"].tap()
        XCTAssertTrue(app.navigationBars["About you"].waitForExistence(timeout: 4), "The deferred account screen must not add a redundant step")
        app.textFields["Preferred name"].tap()
        app.textFields["Preferred name"].typeText("Synthetic athlete")
        let delivered = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@", "Synthetic athlete"), object: app.textFields["Preferred name"])
        XCTAssertEqual(XCTWaiter.wait(for: [delivered], timeout: 5), .completed, "All input must reach the field before interruption")
        XCTAssertEqual(app.textFields["Preferred name"].value as? String, "Synthetic athlete", "All input must reach the field before interruption")
        app.terminate()
        app.launch()
        XCTAssertTrue(app.navigationBars["About you"].waitForExistence(timeout: 10))
        XCTAssertEqual(app.textFields["Preferred name"].value as? String, "Synthetic athlete")
        for _ in 0..<5 { app.buttons["setup-continue"].tap() }
        XCTAssertTrue(app.navigationBars["Ready to begin"].waitForExistence(timeout: 3))
        app.buttons["setup-continue"].tap()
        XCTAssertTrue(app.buttons["home-widget-kcal"].waitForExistence(timeout: 8))
        XCTAssertEqual(app.descendants(matching: .any)["home-personalized-title"].label, "Synthetic's Logbook")
        app.terminate(); app.launch()
        XCTAssertTrue(app.buttons["home-widget-kcal"].waitForExistence(timeout: 10), "Completed setup must not repeat")
    }

    func testLaunchVideoCompletesAndRevealsHome() throws {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing", "--qa-launch-video", "--qa-empty-home", "--qa-storage-id=\(UUID().uuidString)"]
        app.launch()
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Launch-video"
        screenshot.lifetime = .keepAlways
        add(screenshot)
        XCTAssertTrue(app.buttons["home-widget-kcal"].waitForExistence(timeout: 12), "Playback completion or its timeout must reveal Home")
    }

    func testThemeGalleryCanSelectOffscreenAndEarlierThemes() throws {
        let app = launch(empty: false)
        XCTAssertTrue(app.buttons["home-widget-kcal"].waitForExistence(timeout: 15))
        for (id, title) in [("premium-glass", "Premium Glass"), ("basalt", "Basalt"), ("ocean-breeze", "Ocean Breeze")] {
            app.buttons["Settings tab"].tap()
            app.buttons["settings-theme"].tap()
            XCTAssertTrue(app.navigationBars["Theme Gallery"].waitForExistence(timeout: 5))
            applyTheme(id, in: app)
            XCTAssertTrue(app.staticTexts[title].waitForExistence(timeout: 5))
            app.navigationBars["Settings"].buttons.firstMatch.tap()
        }
        app.terminate(); app.launch()
        XCTAssertTrue(app.buttons["home-widget-kcal"].waitForExistence(timeout: 15))
        app.buttons["Settings tab"].tap()
        XCTAssertTrue(app.staticTexts["Ocean Breeze"].waitForExistence(timeout: 5), "The selected offscreen theme survives relaunch")
    }

    func testCinematicThemeGallerySelectionPersists() throws {
        executionTimeAllowance = 600
        let app = launch(empty: false)
        for (id, title) in [("event-horizon", "Event Horizon"), ("imperial", "Imperial"), ("aurora", "Aurora"), ("holographic", "Holographic"), ("glacier", "Glacier"), ("cybernetic", "Cybernetic"), ("apex", "Apex"), ("obsidian-flame", "Obsidian Flame")] {
            app.buttons["Settings tab"].tap()
            XCTAssertTrue(app.buttons["settings-theme"].waitForExistence(timeout: 5))
            app.buttons["settings-theme"].tap()
            XCTAssertTrue(app.navigationBars["Theme Gallery"].waitForExistence(timeout: 5))
            applyTheme(id, in: app)
            XCTAssertTrue(app.staticTexts[title].waitForExistence(timeout: 5), "Selection updates Settings immediately")
            let screenshot = XCTAttachment(screenshot: app.screenshot()); screenshot.name = "Cinematic-gallery-selected-\(id)"; screenshot.lifetime = .keepAlways; add(screenshot)
            app.terminate(); app.launch()
            XCTAssertTrue(app.buttons["home-widget-kcal"].waitForExistence(timeout: 15))
            app.buttons["Settings tab"].tap()
            XCTAssertTrue(app.staticTexts[title].waitForExistence(timeout: 5), "Every new theme persists after relaunch without a theme launch override")
            app.navigationBars["Settings"].buttons.firstMatch.tap()
        }
    }

    private func selectHomePage(_ page: String, in app: XCUIApplication) {
        app.buttons["\(page) page"].tap()
        // Use the actual element roles, as the functional tests do. The broad
        // Any-descendant query timed out resolving a visibly correct Daily page
        // in #211, exhausting the readiness window inside one snapshot lookup.
        let widget: XCUIElement
        switch page {
        case "Daily": widget = app.buttons["home-widget-kcal"]
        case "Training": widget = app.otherElements["home-widget-workout-split"]
        case "Nutrition": widget = app.otherElements["home-widget-food-kcal"]
        default: widget = app.segmentedControls["progress-metric-picker"]
        }
        let heading = app.buttons["\(page) page"]
        let settled = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
            guard heading.exists, heading.isSelected, widget.exists else { return false }
            let frame = widget.frame
            let viewport = app.frame
            return frame.width >= viewport.width * 0.75 && frame.minX >= viewport.minX + 12
                && frame.maxX <= viewport.maxX - 12
        }, object: nil)
        // A single simulator AX snapshot took13s in the complete35-theme
        // sweep even though the resulting frame was correct. Keep every
        // selection/inset condition and allow that bounded snapshot to finish.
        XCTAssertEqual(XCTWaiter.wait(for: [settled], timeout: 30), .completed,
                       "Capture must show the selected \(page) page inside its approved side insets. Widget: \(widget.frame), viewport: \(app.frame), heading: \(heading.exists ? heading.label : "missing")")
    }

    private func applyTheme(_ id: String, in app: XCUIApplication) {
        let preview = app.buttons["theme-preview-\(id)"]
        for _ in 0..<32 {
            if preview.exists && preview.isHittable && preview.frame.minY >= app.navigationBars.firstMatch.frame.maxY && preview.frame.maxY < app.frame.maxY - 12 { break }
            let aboveHeader = preview.exists && preview.frame.height > 0
                && preview.frame.minY < app.navigationBars.firstMatch.frame.maxY
            let scroll = app.scrollViews.firstMatch
            // Short drags avoid bouncing a partly visible card past the opposite
            // edge on compact screens. Keep the whole-card visibility assertion.
            let start = scroll.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: aboveHeader ? 0.35 : 0.65))
            let end = scroll.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: aboveHeader ? 0.65 : 0.35))
            start.press(forDuration: 0.05, thenDragTo: end)
        }
        XCTAssertTrue(preview.waitForExistence(timeout: 3), id)
        XCTAssertTrue(preview.isHittable, id)
        XCTAssertGreaterThanOrEqual(preview.frame.minY, app.navigationBars.firstMatch.frame.maxY, id)
        XCTAssertLessThan(preview.frame.maxY, app.frame.maxY - 12, id)
        let screenshot = XCTAttachment(screenshot: app.screenshot()); screenshot.name = "Theme-gallery-preview-\(id)"; screenshot.lifetime = .keepAlways; add(screenshot)
        preview.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        let closed = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: app.navigationBars["Theme Gallery"])
        XCTAssertEqual(XCTWaiter.wait(for: [closed], timeout: 10), .completed, "Applying a preview closes the gallery")
    }

    private func launch(empty: Bool, setup: Bool = false) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing", "--qa-storage-id=\(UUID().uuidString)"]
        if empty { app.launchArguments.append("--qa-empty-home") }
        if setup { app.launchArguments.append("--qa-show-setup") }
        if app.state != .notRunning { app.terminate() }
        app.launch()
        if !setup {
            let qaDate = app.staticTexts["WEDNESDAY, NOVEMBER 4"]
            if !qaDate.waitForExistence(timeout: 10) { app.terminate(); app.launch() }
            XCTAssertTrue(qaDate.waitForExistence(timeout: 10), "The screenshot host must use isolated QA launch arguments")
        }
        return app
    }
}
