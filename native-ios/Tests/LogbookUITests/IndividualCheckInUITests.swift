import XCTest

final class IndividualCheckInUITests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }
    private func launch(_ extra: [String]) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--ui-testing", "--qa-phase4-review", "--qa-individual-checkins", "--qa-storage-id=\(UUID().uuidString)"] + extra
        app.launch(); return app
    }
    private func card(_ metric: String, in app: XCUIApplication) -> XCUIElement { app.descendants(matching: .any).matching(identifier: "lock-checkin-" + metric).firstMatch }
    func testFourSmallCardsShowRecordedValuesAndHideHealthWhenPrivate() throws {
        let app = launch(["--qa-usability", "--qa-checkins-pounds"])
        XCTAssertTrue(card("sleep", in: app).waitForExistence(timeout: 15))
        XCTAssertTrue(card("sleep", in: app).label.contains("8h0m"))
        XCTAssertTrue(card("weight", in: app).label.contains("180.8 lb"))
        XCTAssertTrue(card("supplements", in: app).label.contains("1/1"))
        XCTAssertTrue(card("workout", in: app).label.contains("Upper Body"))
        capture(app, "Four-separate-Lock-Screen-widgets-recorded-data")
        let toggle = app.switches["individual-checkins-private"]
        toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5)).tap()
        XCTAssertEqual(toggle.value as? String, "1")
        for metric in ["sleep", "weight", "supplements", "workout"] {
            let element = card(metric, in: app)
            let hidden = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@", "Private"), object: element)
            XCTAssertEqual(XCTWaiter.wait(for: [hidden], timeout: 5), .completed)
            XCTAssertTrue(element.label.contains("private"))
            XCTAssertFalse(element.label.contains("180.8")); XCTAssertFalse(element.label.contains("8h0m"))
        }
        capture(app, "Four-separate-Lock-Screen-widgets-private")
    }
    func testMissingTodayDoesNotShowYesterdayAsComplete() throws {
        let app = launch(["--qa-empty-home", "--qa-individual-yesterday"])
        XCTAssertTrue(card("sleep", in: app).waitForExistence(timeout: 15))
        XCTAssertTrue(card("sleep", in: app).label.contains("—"))
        XCTAssertTrue(card("weight", in: app).label.contains("—"))
        XCTAssertTrue(card("supplements", in: app).label.contains("None due"))
        XCTAssertTrue(card("workout", in: app).label.contains("No plan"))
        capture(app, "Four-separate-Lock-Screen-widgets-no-current-records")
    }
    private func capture(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot()); attachment.name = name; attachment.lifetime = .keepAlways; add(attachment)
    }
}
