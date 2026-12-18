import XCTest
@testable import Logbook

final class WeeklySummaryTests: XCTestCase {
    private var calendar: Calendar { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "America/Toronto")!; c.firstWeekday = 2; return c }
    private let now = ISO8601DateFormatter().date(from: "2026-12-16T17:00:00Z")!
    private func food(_ key: String, deleted: Bool = false) -> FoodLog {
        var log = FoodLog(foodID: "synthetic", foodName: "Synthetic", mealID: UUID(), mealName: "Meal", date: key, quantity: 1, unit: "each", calories: 0, protein: 0, carbohydrates: 0, fat: 0, confirmedAt: now)
        if deleted { log.deletedAt = now }; return log
    }
    func testMissingObservationsStayMissing() {
        let value = WeeklySummary(state: .empty, now: now, calendar: calendar)
        XCTAssertEqual(value.workouts, 0); XCTAssertEqual(value.foodDays, 0)
        XCTAssertNil(value.averageSleepMinutes); XCTAssertNil(value.weightChangeKilograms)
        XCTAssertEqual(value.recordedNights, 0); XCTAssertEqual(value.weighInDays, 0)
    }
    func testActualRecordedDaysExcludeNapsDeletedFutureAndUnfinishedRecords() {
        var state = LogbookState.empty
        state.nutrition.logs = [food("2026-12-14"), food("2026-12-14"), food("2026-12-15"), food("2026-12-16", deleted: true), food("2026-12-17")]
        state.checkins.sleep = [SleepLog(wakeDate: "2026-12-14", bedtime: now, wakeTime: now, manualMinutes: 480, isNap: false), SleepLog(wakeDate: "2026-12-15", bedtime: now, wakeTime: now, manualMinutes: 420, isNap: false), SleepLog(wakeDate: "2026-12-15", bedtime: now, wakeTime: now, manualMinutes: 120, isNap: true)]
        state.checkins.weights = [WeightLog(date: "2026-12-14", kilograms: 83), WeightLog(date: "2026-12-16", kilograms: 82.5), WeightLog(date: "2026-12-17", kilograms: 90)]
        let complete = WorkoutSession(templateName: "Synthetic", templateVersion: 1, localDate: "2026-12-14", startedAt: now, finishedAt: now, exercises: [])
        var second = complete; second.id = UUID()
        var unfinished = complete; unfinished.id = UUID(); unfinished.finishedAt = nil
        var deleted = complete; deleted.id = UUID(); deleted.deletedAt = now
        state.training.completedSessions = [complete, second, unfinished, deleted]
        let value = WeeklySummary(state: state, now: now, calendar: calendar)
        XCTAssertEqual(value.workouts, 2); XCTAssertEqual(value.foodDays, 2)
        XCTAssertEqual(value.recordedNights, 2); XCTAssertEqual(value.averageSleepMinutes, 450)
        XCTAssertEqual(value.weighInDays, 2); XCTAssertEqual(value.weightChangeKilograms, -0.5)
        state.checkins.weights.removeAll { $0.date != "2026-12-16" }
        XCTAssertNil(WeeklySummary(state: state, now: now, calendar: calendar).weightChangeKilograms, "One weigh-in is not a fabricated zero change")
    }
    func testWeekUsesLocalCalendarAcrossDSTAndUTCMidnight() {
        var state = LogbookState.empty
        let sundayNight = ISO8601DateFormatter().date(from: "2026-11-02T04:30:00Z")!
        state.nutrition.logs = [food("2026-10-25"), food("2026-10-26"), food("2026-11-02")]
        state.checkins.weights = [WeightLog(date: "2026-10-26", kilograms: 80), WeightLog(date: "2026-11-01", kilograms: 79)]
        let value = WeeklySummary(state: state, now: sundayNight, calendar: calendar)
        XCTAssertEqual(value.foodDays, 1); XCTAssertEqual(value.weightChangeKilograms, -1)
    }
    func testIntroductionPreservesExistingIDsAndRemovalChoice() {
        var home = HomeState()
        home.pages[3].widgets.removeAll { $0.kind == .weeklySummary }
        let original = home.pages[3].widgets
        XCTAssertTrue(home.introduceWeeklySummary())
        XCTAssertEqual(home.pages[3].widgets.filter { $0.kind != .weeklySummary }, original)
        let summary = home.pages[3].widgets.filter { $0.kind == .weeklySummary }
        XCTAssertEqual(summary.count, 1); XCTAssertEqual(summary.first?.row, 2); XCTAssertEqual(summary.first?.size, .medium)
        XCTAssertFalse(home.introduceWeeklySummary())
        home.pages[3].widgets.removeAll { $0.kind == .weeklySummary }
        XCTAssertFalse(home.introduceWeeklySummary(), "Do not undo the user's later removal")
    }
    func testLegacyDecodingAndOccupiedSpaceNeverOverwriteCustomization() throws {
        var home = HomeState()
        home.pages[3].widgets.removeAll { $0.kind == .weeklySummary }
        home.pages[3].widgets.append(HomeWidget(kind: .water, size: .small, row: 2, column: 1))
        let original = home.pages
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(home)) as? [String: Any])
        object.removeValue(forKey: "weeklySummaryIntroduced")
        var decoded = try JSONDecoder().decode(HomeState.self, from: JSONSerialization.data(withJSONObject: object))
        XCTAssertTrue(decoded.introduceWeeklySummary()); XCTAssertEqual(decoded.pages, original)
        XCTAssertEqual(try JSONDecoder().decode(HomeState.self, from: JSONEncoder().encode(decoded)).pages, original)
    }
}
