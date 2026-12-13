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
        let fileCalories = app.staticTexts["import-food-calories"]
        reveal(fileCalories, in: app)
        XCTAssertTrue(fileCalories.exists)
        XCTAssertTrue(fileCalories.label.hasPrefix("200"), "50 g at 4 kcal/g must preview 200 kcal")
        XCTAssertTrue(fileCalories.label.contains("kcal"))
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
    private func reveal(_ element: XCUIElement, in app: XCUIApplication) {
        for _ in 0..<14 {
            if element.exists && element.isHittable { return }
            app.swipeUp()
        }
    }
}
