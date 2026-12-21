import XCTest

final class PhaseFourUITests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }
    func testCalendarAndDailyCheckInSharedViewsAcrossAllThemes() throws {
        let app = XCUIApplication(); app.launchArguments = ["--ui-testing", "--qa-usability", "--qa-phase4-review", "--qa-storage-id=\(UUID().uuidString)"]; app.launch()
        let label = app.staticTexts["phase4-theme-index"]
        XCTAssertTrue(label.waitForExistence(timeout: 15))
        // Exact approved inventory; do not infer an acceptable count from the UI.
        let expected = ["default", "modern-clean", "sunset-vibes", "ocean-breeze", "monochrome-pro", "premium-glass", "midnight-luxe", "cherry-blossom", "arctic-mountain", "slate-glass", "midnight-glass", "monochrome", "neon-gradient", "event-horizon", "imperial", "aurora", "holographic", "glacier", "cybernetic", "apex", "obsidian-flame", "ironworks", "blueprint", "olympian", "pulse", "titan", "sandstorm", "dune", "ember-clay", "olive-stone", "cocoa", "glacial-drift", "indigo-veil", "copper-coast", "basalt"]
        for (offset, theme) in expected.enumerated() {
            let index = offset + 1
            XCTAssertEqual(label.label, "\(index) / \(expected.count): \(theme)")
            XCTAssertTrue(app.descendants(matching: .any).matching(identifier: "native-daily-check-in").firstMatch.exists)
            capture(app, "Phase4-shared-calendar-and-accessory-\(index)")
            app.buttons["phase4-next-theme"].tap()
        }
        let toggle = app.switches["phase4-privacy-toggle"]
        toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.95, dy: 0.5)).tap()
        XCTAssertEqual(toggle.value as? String, "1", "Activate the actual trailing switch, not the row's empty center")
        let privateWidget = app.descendants(matching: .any).matching(identifier: "native-daily-check-in").firstMatch
        let privateState = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@", "Private"), object: privateWidget)
        XCTAssertEqual(XCTWaiter.wait(for: [privateState], timeout: 5), .completed)
        XCTAssertFalse(app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH %@", "Sleep:")).firstMatch.exists, "Privacy mode must remove health values and completion icons from accessibility")
        capture(app, "Phase4-privacy-redaction-preview")
    }
    func testGalleryKeepsPrimaryCalendarAndExcludesRetiredHeatmap() throws {
        let app = XCUIApplication(); app.launchArguments = ["--ui-testing", "--qa-empty-home", "--qa-storage-id=\(UUID().uuidString)"]; app.launch()
        XCTAssertTrue(app.buttons["Edit Home Screen"].waitForExistence(timeout: 15))
        app.buttons["Edit Home Screen"].tap(); app.buttons["Add widgets"].tap()
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 5))
        search.tap(); search.typeText("heatmap"); app.buttons["keyboard-done"].tap()
        XCTAssertFalse(app.buttons["gallery-calheat"].exists)
        search.tap(); search.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 7) + "Workout Calendar"); app.buttons["keyboard-done"].tap()
        XCTAssertTrue(app.buttons["gallery-preset-Workout Calendar"].exists, "The primary calendar remains available")
        capture(app, "Phase4-primary-calendar-gallery-retired-heatmap-absent")
    }

    func testExternalAudioSurvivesColdLaunchAndForeground() throws {
        let app = XCUIApplication(); app.launchArguments = ["--ui-testing", "--qa-empty-home", "--qa-launch-video", "--qa-external-audio", "--qa-storage-id=\(UUID().uuidString)"]; app.launch()
        let status = app.staticTexts["external-audio-observation"]
        XCTAssertTrue(status.waitForExistence(timeout: 15))
        let initial = (status.value as? String ?? "").components(separatedBy: "|")
        guard initial.first == "playing" else { throw XCTSkip("External music/podcast was not playing at launch; manual acceptance still required") }
        let animation = app.descendants(matching: .any).matching(identifier: "logbook-launch-animation").firstMatch
        let finished = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in !animation.exists }, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [finished], timeout: 15), .completed, "Entire approved animation must finish")
        XCTAssertTrue(app.buttons["Food tab"].waitForExistence(timeout: 5))
        assertContinuous(status)
        print("External audio after full animation: \(status.value as? String ?? "unavailable")")
        let beforeBackground = Int((status.value as? String ?? "").components(separatedBy: "|").last ?? "") ?? 0
        XCUIDevice.shared.press(.home)
        app.activate()
        XCTAssertTrue(app.buttons["Food tab"].waitForExistence(timeout: 8))
        let resumed = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
            let count = Int((status.value as? String ?? "").components(separatedBy: "|").last ?? "") ?? 0
            return count > beforeBackground + 2
        }, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [resumed], timeout: 5), .completed)
        assertContinuous(status)
        print("External audio after foreground return: \(status.value as? String ?? "unavailable")")
        capture(app, "Phase4-external-audio-survives-launch-and-reopen")
    }
    private func assertContinuous(_ status: XCUIElement) {
        let values = (status.value as? String ?? "").components(separatedBy: "|")
        XCTAssertEqual(values.count, 3)
        guard values.count == 3 else { return }
        XCTAssertGreaterThanOrEqual(Int(values[2]) ?? 0, 20)
        XCTAssertEqual(Int(values[1]), Int(values[2]), "Every observed sample must retain external playback")
    }
    private func capture(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot()); attachment.name = name; attachment.lifetime = .keepAlways; add(attachment)
    }
}
