import XCTest

final class SectionColourUITests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }
    func testEmptyWeeklySummaryUsesVacantRowAndOpensHistory() {
        let app = launch(theme: "default", empty: true)
        capture(app, "Theme-materials-empty-Default-Daily")
        app.buttons["Progress page"].tap()
        let summary = app.buttons["home-weekly-summary"]
        XCTAssertTrue(summary.waitForExistence(timeout: 8))
        XCTAssertTrue(summary.label.contains("0 completed workouts"), summary.label)
        XCTAssertTrue(summary.label.contains("Food: Not logged"))
        XCTAssertTrue(summary.label.contains("Sleep: Not logged"))
        XCTAssertTrue(summary.label.contains("Weight: Not logged"))
        capture(app, "Weekly-summary-empty-Default")
        summary.tap()
        XCTAssertTrue(app.navigationBars["Progress & History"].waitForExistence(timeout: 8))
        XCTAssertEqual(app.state, .runningForeground)
    }
    func testThemeMaterialsAndSemanticAccentsAcrossEveryHomeTheme() {
        executionTimeAllowance = 1200
        for theme in ["default", "modern-clean", "sunset-vibes", "ocean-breeze", "monochrome-pro", "premium-glass", "midnight-luxe", "cherry-blossom", "arctic-mountain", "slate-glass", "midnight-glass", "monochrome", "neon-gradient", "event-horizon", "imperial", "aurora", "holographic", "glacier", "cybernetic", "apex", "obsidian-flame", "ironworks", "blueprint", "olympian", "pulse", "titan", "sandstorm", "dune", "ember-clay", "olive-stone", "cocoa", "glacial-drift", "indigo-veil", "copper-coast", "basalt"] {
            let app = launch(theme: theme, empty: false)
            for title in ["Daily", "Training", "Nutrition", "Progress"] {
                app.buttons["\(title) page"].tap()
                expectation(for: NSPredicate(format: "selected == true"), evaluatedWith: app.buttons["\(title) page"])
                waitForExpectations(timeout: 5)
                if title == "Progress" { XCTAssertTrue(app.buttons["home-weekly-summary"].waitForExistence(timeout: 5)) }
                capture(app, "Section-colours-\(theme)-\(title)")
            }
            app.terminate()
        }
    }
    func testDunePageDotsSelectAndSettleUnderRepeatedNavigation() {
        executionTimeAllowance = 300
        let app = launch(theme: "dune", empty: false)
        for _ in 0..<5 {
            for page in ["Daily", "Training", "Nutrition", "Progress"] {
                let dot = app.buttons["\(page) page"]
                dot.tap()
                let selected = XCTNSPredicateExpectation(predicate: NSPredicate(format: "selected == true"), object: dot)
                XCTAssertEqual(XCTWaiter.wait(for: [selected], timeout: 5), .completed,
                               "Dune must select the requested page without another tap")
                assertSettledPage(page, in: app)
            }
        }
        capture(app, "Dune-repeated-page-selection")
    }

    private let cinematicThemes = ["event-horizon", "imperial", "aurora", "holographic", "glacier", "cybernetic", "apex", "obsidian-flame"]

    func testCinematicThemesPopulatedPagesAndEmptyDailyCaptures() {
        executionTimeAllowance = 600
        for theme in cinematicThemes {
            let app = launch(theme: theme, empty: false, name: "Jackson")
            for page in ["Daily", "Training", "Nutrition", "Progress"] {
                app.buttons["\(page) page"].tap()
                XCTAssertTrue(app.buttons["\(page) page"].isSelected)
                assertSettledPage(page, in: app)
                capture(app, "Cinematic-\(theme)-populated-\(page)")
            }
            app.terminate()
            let empty = launch(theme: theme, empty: true, name: "Jackson")
            XCTAssertTrue(empty.buttons["home-widget-kcal"].exists)
            capture(empty, "Cinematic-\(theme)-empty-Daily")
            empty.terminate()
        }
    }

    func testCinematicLightAndDarkDetailScreens() {
        executionTimeAllowance = 300
        for theme in ["holographic", "imperial"] {
            for page in ["food", "training", "sleep", "weight", "history"] {
                let app = XCUIApplication()
                app.launchArguments = ["--ui-testing", "--qa-storage-id=\(UUID().uuidString)", "--qa-theme=\(theme)", "--qa-phase5-page=\(page)"]
                app.launch()
                XCTAssertTrue(app.navigationBars.firstMatch.waitForExistence(timeout: 15))
                XCTAssertEqual(app.state, .runningForeground)
                capture(app, "Cinematic-\(theme)-detail-\(page)")
                app.terminate()
            }
        }
    }

    func testPageDotsStayBelowGridAndHeaderShowsOnlyCurrentPage() {
        let app = launch(theme: "default", empty: false)
        let dots = app.descendants(matching: .any)["home-current-page"].firstMatch
        let title = app.staticTexts["home-page-title"]
        XCTAssertTrue(title.waitForExistence(timeout: 5)); XCTAssertEqual(title.label, "Daily")
        XCTAssertGreaterThanOrEqual(dots.frame.minY, app.otherElements["home-widget-vitals"].frame.maxY - 1)
        XCTAssertGreaterThan(dots.frame.minY, app.descendants(matching: .any)["home-personalized-title"].firstMatch.frame.maxY)
        XCTAssertLessThanOrEqual(dots.frame.maxY, app.buttons["Training tab"].frame.minY)
        for (index, page) in ["Daily", "Training", "Nutrition", "Progress"].enumerated() {
            let dot = app.buttons["home-page-\(index)"]
            XCTAssertTrue(dot.isHittable); dot.tap()
            XCTAssertTrue(dot.isSelected)
            XCTAssertEqual(title.label, page)
            assertSettledPage(page, in: app)
            capture(app, "Restored-dots-\(page)")
        }
    }

    func testPopulatedPagerScrollingMetricsAndStableSelection() {
        let app = launch(theme: "default", empty: false)
        let options = XCTMeasureOptions(); options.iterationCount = 2
        measure(metrics: [XCTClockMetric(), XCTOSSignpostMetric.scrollingAndDecelerationMetric], options: options) {
            for page in ["Training", "Nutrition", "Progress"] {
                app.swipeLeft()
                let selected = XCTNSPredicateExpectation(predicate: NSPredicate(format: "selected == true"), object: app.buttons["\(page) page"])
                XCTAssertEqual(XCTWaiter.wait(for: [selected], timeout: 5), .completed)
                assertSettledPage(page, in: app)
            }
            for page in ["Nutrition", "Training", "Daily"] {
                app.swipeRight()
                let selected = XCTNSPredicateExpectation(predicate: NSPredicate(format: "selected == true"), object: app.buttons["\(page) page"])
                XCTAssertEqual(XCTWaiter.wait(for: [selected], timeout: 5), .completed)
                assertSettledPage(page, in: app)
            }
        }
        capture(app, "Populated-pager-after-measured-swipes")
    }

    func testRepeatedNativeSwipesSettleOnEveryHomePage() {
        let app = launch(theme: "default", empty: true)
        for _ in 0..<2 {
            for title in ["Training", "Nutrition", "Progress"] {
                app.swipeLeft()
                expectation(for: NSPredicate(format: "selected == true"), evaluatedWith: app.buttons["\(title) page"])
                waitForExpectations(timeout: 5)
            }
            for title in ["Nutrition", "Training", "Daily"] {
                app.swipeRight()
                expectation(for: NSPredicate(format: "selected == true"), evaluatedWith: app.buttons["\(title) page"])
                waitForExpectations(timeout: 5)
            }
        }
        XCTAssertEqual(app.state, .runningForeground)
        capture(app, "Repeated-native-swipes-Daily")
    }
    private func assertSettledPage(_ page: String, in app: XCUIApplication) {
        let content: XCUIElement
        switch page {
        case "Daily": content = app.buttons["home-widget-kcal"]
        case "Training": content = app.otherElements["home-widget-workout-split"]
        case "Nutrition": content = app.segmentedControls["food-home-trend-picker"]
        default: content = app.segmentedControls["progress-metric-picker"]
        }
        XCTAssertTrue(content.waitForExistence(timeout: 5))
        XCTAssertGreaterThan(content.frame.width, app.frame.width * 0.7)
        XCTAssertGreaterThanOrEqual(content.frame.minX, app.frame.minX - 1)
        XCTAssertLessThanOrEqual(content.frame.maxX, app.frame.maxX + 1, "The selected page must settle fully onscreen, not between two pages")
    }

    private func launch(theme: String, empty: Bool, name: String? = nil) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing", "--qa-storage-id=\(UUID().uuidString)", "--qa-theme=\(theme)"] + (empty ? ["--qa-empty-home"] : [])
        if let name { app.launchArguments.append("--qa-profile-name=\(name)") }
        app.launch()
        XCTAssertTrue(app.buttons["Daily page"].waitForExistence(timeout: 15))
        return app
    }
    private func capture(_ app: XCUIApplication, _ name: String) {
        let image = XCTAttachment(screenshot: app.screenshot()); image.name = name; image.lifetime = .keepAlways; add(image)
    }
}
