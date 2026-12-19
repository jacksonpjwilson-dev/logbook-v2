import XCTest
@testable import Logbook

final class DailyJournalTests: XCTestCase {
    @MainActor
    func testBulkSupplementCompletionPersistsAndUndoKeepsExistingDoses() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("bulk-doses-\(UUID()).json")
        defer { try? FileManager.default.removeItem(at: url) }
        let day = try XCTUnwrap(LocalDay.formatter.date(from: "2026-12-18"))
        let weekday = Calendar.current.component(.weekday, from: day)
        let a = Supplement(name: "Already taken", doseDescription: "One tablet")
        let b = Supplement(name: "Remaining", doseDescription: "Two capsules")
        let c = Supplement(name: "Another weekday", schedule: "weekdays", weekdays: [weekday % 7 + 1])
        var state = LogbookState.empty
        state.checkins.supplements = [a, b, c]
        state.checkins.doses = [SupplementDose(supplementID: a.id, supplementName: a.name, date: LocalDay.string(day), taken: true, explicitlyMarked: true)]
        let repository = LogbookRepository(url: url)
        try repository.save(state)
        let store = LogbookStore(repository: repository)
        store.markSupplements([b.id, c.id], taken: true, on: day)
        XCTAssertEqual(DailyHomeMetrics(state: store.state, date: day).takenSupplementCount, 2)
        XCTAssertFalse(store.state.checkins.doses.contains { $0.supplementID == c.id })
        let reloaded = LogbookStore(repository: repository)
        XCTAssertEqual(DailyHomeMetrics(state: reloaded.state, date: day).takenSupplementCount, 2)
        reloaded.markSupplements([b.id], taken: false, on: day)
        XCTAssertEqual(DailyHomeMetrics(state: reloaded.state, date: day).takenSupplementCount, 1)
        XCTAssertTrue(reloaded.state.checkins.doses.first { $0.supplementID == a.id }?.taken == true)
        let tomorrow = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: 1, to: day))
        XCTAssertEqual(DailyHomeMetrics(state: reloaded.state, date: tomorrow).takenSupplementCount, 0)
    }

    func testChartRangesUseLocalCalendarAcrossDaylightSaving() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "America/Toronto"))
        let now = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 3, day: 10, hour: 12)))
        let start = try XCTUnwrap(LogbookChartRange.week.start(now: now, calendar: calendar))
        XCTAssertEqual(calendar.component(.day, from: start), 4)
        XCTAssertEqual(calendar.component(.hour, from: start), 0)
        XCTAssertEqual(calendar.dateComponents([.day], from: start, to: calendar.startOfDay(for: now)).day, 6)
        XCTAssertNil(LogbookChartRange.all.start(now: now, calendar: calendar))
    }

    func testLegacyStateDecodesWithoutJournalAndPreservesRecords() throws {
        var state = LogbookState.empty
        state.checkins.weights = [WeightLog(date: "2026-12-14", kilograms: 80)]
        let data = try JSONEncoder.logbook.encode(state)
        let decoded = try JSONDecoder.logbook.decode(LogbookState.self, from: data)
        XCTAssertNil(decoded.dailyJournal)
        XCTAssertEqual(decoded.checkins.weights.map(\.id), state.checkins.weights.map(\.id))
        XCTAssertTrue(DailyJournal().enabled)
    }
    func testDailyJournalRoundTripKeepsSeenDatesAndIntentionSeparateFromCompletion() throws {
        var state = LogbookState.empty
        state.dailyJournal = DailyJournal(enabled: false, presentedDays: ["2026-12-14"], plans: ["2026-12-14": DailyPlan(intention: .rest)])
        let decoded = try JSONDecoder.logbook.decode(LogbookState.self, from: JSONEncoder.logbook.encode(state))
        XCTAssertEqual(decoded.dailyJournal?.enabled, false)
        XCTAssertEqual(decoded.dailyJournal?.presentedDays, ["2026-12-14"])
        XCTAssertEqual(decoded.dailyJournal?.plans["2026-12-14"]?.intention, .rest)
        XCTAssertTrue(decoded.training.visibleCompletedSessions.isEmpty)
        XCTAssertNil(decoded.training.activeSession)
    }
    func testArbitraryQuantitiesPreserveDefinitionAndConvertUnits() throws {
        let food = FoodDefinition(id: "chicken", name: "Chicken", basisAmount: 100, basisUnit: "g", calories: 165, protein: 31, carbohydrates: 0, fat: 3.6, verifiedServingGrams: 150)
        let original = try JSONEncoder.logbook.encode(food)
        XCTAssertEqual(try XCTUnwrap(food.multiplier(for: 173, unit: "g")) * food.calories, 285.45, accuracy: 0.001)
        XCTAssertEqual(try XCTUnwrap(food.multiplier(for: 0.5, unit: "serving")), 0.75, accuracy: 0.00001)
        XCTAssertEqual(try XCTUnwrap(food.multiplier(for: 2, unit: "oz")), 0.5669904625, accuracy: 0.00001)
        XCTAssertNil(food.multiplier(for: -1, unit: "g")); XCTAssertNil(food.multiplier(for: .infinity, unit: "g"))
        XCTAssertEqual(try JSONEncoder.logbook.encode(food), original)
        let each = FoodDefinition(id: "sandwich", name: "Sandwich", basisAmount: 1, basisUnit: "each", calories: 500, protein: 25, carbohydrates: 55, fat: 17)
        XCTAssertEqual(try XCTUnwrap(each.multiplier(for: 1.5, unit: "item")) * each.calories, 750)
        let perGram = FoodDefinition(id: "pergram", name: "Per gram", basisAmount: 1, basisUnit: "g", calories: 4, protein: 0, carbohydrates: 1, fat: 0)
        XCTAssertEqual(try XCTUnwrap(perGram.multiplier(for: 12.5, unit: "g")) * perGram.calories, 50)
        let fluid = FoodDefinition(id: "milk", name: "Milk", basisAmount: 100, basisUnit: "ml", calories: 60, protein: 3, carbohydrates: 5, fat: 3)
        XCTAssertEqual(try XCTUnwrap(fluid.multiplier(for: 125.5, unit: "ml")) * fluid.calories, 75.3, accuracy: 0.00001)
    }
    func testSevenNightWindowIncludesFirstAndLastLocalDaysAcrossDST() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "America/New_York"))
        let date = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 3, day: 11, hour: 13)))
        XCTAssertEqual(DayTracking.weekKeys(ending: date, calendar: calendar), ["2026-03-05", "2026-03-06", "2026-03-07", "2026-03-08", "2026-03-09", "2026-03-10", "2026-03-11"])
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Pacific/Chatham"))
        XCTAssertEqual(DayTracking.weekKeys(ending: date, calendar: calendar), ["2026-03-06", "2026-03-07", "2026-03-08", "2026-03-09", "2026-03-10", "2026-03-11", "2026-03-12"])
    }
    @MainActor
    func testFirstOpenPersistsDismissalAcrossRelaunchAndRespectsDisabledPreference() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("daily-\(UUID()).json")
        defer { try? FileManager.default.removeItem(at: url) }
        let date = try XCTUnwrap(LocalDay.formatter.date(from: "2026-12-14"))
        let store = LogbookStore(repository: LogbookRepository(url: url))
        XCTAssertTrue(store.shouldPresentDailyCheckIn(at: date))
        store.beginDailyCheckIn(at: date)
        let reopened = LogbookStore(repository: LogbookRepository(url: url))
        XCTAssertFalse(reopened.shouldPresentDailyCheckIn(at: date))
        let tomorrow = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: 1, to: date))
        XCTAssertTrue(reopened.shouldPresentDailyCheckIn(at: tomorrow))
        reopened.setDailyCheckInEnabled(false)
        XCTAssertFalse(reopened.shouldPresentDailyCheckIn(at: tomorrow))
        XCTAssertTrue(reopened.state.checkins.sleep.isEmpty); XCTAssertTrue(reopened.state.checkins.weights.isEmpty)
    }
    @MainActor
    func testTrainingIntentionNeverStartsCompletesOrAdvancesWorkout() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("plans-\(UUID()).json")
        defer { try? FileManager.default.removeItem(at: url) }
        let store = LogbookStore(repository: LogbookRepository(url: url))
        let first = try XCTUnwrap(store.addTemplate(name: "First")); let second = try XCTUnwrap(store.addTemplate(name: "Second"))
        _ = store.setNextWorkout(first)
        store.setTrainingIntention(.rest)
        XCTAssertEqual(store.state.training.scheduledTemplate?.id, first)
        store.setTrainingIntention(.training)
        XCTAssertEqual(store.dailyPlan().templateID, first)
        XCTAssertNil(store.state.training.activeSession); XCTAssertTrue(store.state.training.visibleCompletedSessions.isEmpty)
        _ = store.setNextWorkout(second)
        XCTAssertEqual(store.dailyPlan().templateID, second)
        store.setTrainingIntention(.undecided)
        XCTAssertEqual(store.state.training.scheduledTemplate?.id, second)
        XCTAssertEqual(DayTracking(state: store.state, date: .now).workoutCount, 0)
    }
    @MainActor
    func testConfirmedFoodOnlyAndUndoPreserveDefinitionAndLastQuantity() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("quantity-\(UUID()).json")
        defer { try? FileManager.default.removeItem(at: url) }
        let store = LogbookStore(repository: LogbookRepository(url: url))
        let meal = try XCTUnwrap(store.state.nutrition.meals.first)
        let food = FoodDefinition(id: "q", name: "Food", calories: 200, protein: 10, carbohydrates: 20, fat: 5)
        store.addFoodDefinition(food)
        XCTAssertFalse(store.logFood(food, meal: meal, quantity: 173, unit: "g", confirmed: false))
        XCTAssertTrue(store.state.nutrition.logs.isEmpty)
        XCTAssertTrue(store.logFood(food, meal: meal, quantity: 173, unit: "g", confirmed: true))
        let log = try XCTUnwrap(store.state.nutrition.logs.last)
        XCTAssertEqual(log.calories, 346, accuracy: 0.001); XCTAssertEqual(log.quantity, 173)
        store.deleteFoodLog(log.id)
        XCTAssertNil(store.state.nutritionTotals(on: LocalDay.string()).calories)
        XCTAssertEqual(store.state.nutrition.foods.first { $0.id == food.id }?.basisAmount, 100)
        XCTAssertFalse(store.logFood(food, meal: meal, quantity: Double.greatestFiniteMagnitude, unit: "g", confirmed: true))
    }
    @MainActor
    func testDurationOnlyCheckInDoesNotDuplicateSleep() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("sleep-\(UUID()).json")
        defer { try? FileManager.default.removeItem(at: url) }
        let store = LogbookStore(repository: LogbookRepository(url: url)); let wake = Date.now
        XCTAssertTrue(store.addSleep(bedtime: wake.addingTimeInterval(-495 * 60), wakeTime: wake, manualMinutes: 495, durationOnly: true))
        XCTAssertFalse(store.addSleep(bedtime: wake.addingTimeInterval(-480 * 60), wakeTime: wake, manualMinutes: 480, durationOnly: true))
        XCTAssertEqual(store.state.checkins.sleep.filter { $0.deletedAt == nil }.count, 1)
        XCTAssertEqual(store.state.checkins.sleep.first?.durationMinutes, 495)
        XCTAssertEqual(store.state.checkins.sleep.first?.durationOnly, true)
    }
}
