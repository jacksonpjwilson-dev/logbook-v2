import XCTest

final class SectionColourUITests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }
    func testEmptyWeeklySummaryUsesVacantRowAndOpensHistory() {
        let app = launch(theme: "default", empty: true)
        capture(app, "Theme-materials-empty-Default-Daily")
        app.buttons["Progress & History page"].tap()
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
        executionTimeAllowance = 600
        for theme in ["default", "modern-clean", "sunset-vibes", "ocean-breeze", "monochrome-pro", "soft-pastel", "premium-glass", "mountain-dawn", "coastal-minimal", "midnight-luxe", "cherry-blossom", "arctic-mountain", "slate-glass", "midnight-glass", "monochrome", "neon-gradient", "teal-coral"] {
            let app = launch(theme: theme, empty: false)
            for title in ["Daily", "Training", "Food", "Progress & History"] {
                app.buttons["\(title) page"].tap()
                expectation(for: NSPredicate(format: "label == %@", title), evaluatedWith: app.staticTexts["home-current-page"])
                waitForExpectations(timeout: 5)
                if title == "Progress & History" { XCTAssertTrue(app.buttons["home-weekly-summary"].waitForExistence(timeout: 5)) }
                capture(app, "Section-colours-\(theme)-\(title)")
            }
            app.terminate()
        }
    }
    func testRepeatedNativeSwipesSettleOnEveryHomePage() {
        let app = launch(theme: "default", empty: true)
        let current = app.staticTexts["home-current-page"]
        for _ in 0..<2 {
            for title in ["Training", "Food", "Progress & History"] {
                app.swipeLeft()
                XCTAssertTrue(NSPredicate(format: "label == %@", title).evaluate(with: current) || current.waitForExistence(timeout: 3))
                expectation(for: NSPredicate(format: "label == %@", title), evaluatedWith: current)
                waitForExpectations(timeout: 5)
            }
            for title in ["Food", "Training", "Daily"] {
                app.swipeRight()
                expectation(for: NSPredicate(format: "label == %@", title), evaluatedWith: current)
                waitForExpectations(timeout: 5)
            }
        }
        XCTAssertEqual(app.state, .runningForeground)
        capture(app, "Repeated-native-swipes-Daily")
    }
    private func launch(theme: String, empty: Bool) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing", "--qa-storage-id=\(UUID().uuidString)", "--qa-theme=\(theme)"] + (empty ? ["--qa-empty-home"] : [])
        app.launch()
        XCTAssertTrue(app.buttons["Daily page"].waitForExistence(timeout: 15))
        return app
    }
    private func capture(_ app: XCUIApplication, _ name: String) {
        let image = XCTAttachment(screenshot: app.screenshot()); image.name = name; image.lifetime = .keepAlways; add(image)
    }
}
