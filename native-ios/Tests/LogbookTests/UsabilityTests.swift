import XCTest
@testable import Logbook

final class UsabilityTests: XCTestCase {
    private func date(_ day: String) -> Date { LocalDay.formatter.date(from: day)! }
    private func log(_ day: String, calories: Double) -> FoodLog {
        FoodLog(foodID: "synthetic", foodName: "Synthetic food", mealID: UUID(), mealName: "Meal", date: day, quantity: 1, unit: "each", calories: calories, protein: 20, carbohydrates: 30, fat: 10, confirmedAt: date(day))
    }
    private func folder() -> URL { FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true) }

    func testUnloggedFoodDaysAreAbsentFromAveragesAndAdherence() {
        var state = LogbookState.empty
        state.nutrition.targets = NutritionTargets(calories: 2000, protein: 100, carbohydrates: 200, fat: 70)
        state.nutrition.logs = [log("2026-01-01", calories: 250), log("2026-01-03", calories: 750)]
        let values = ["2026-01-01", "2026-01-02", "2026-01-03"].compactMap { state.nutritionTotals(on: $0).calories }
        XCTAssertEqual(values, [250, 750])
        XCTAssertEqual(values.reduce(0, +) / Double(values.count), 500)
        XCTAssertNil(state.nutritionTotals(on: "2026-01-02").protein)
        XCTAssertEqual(state.nutritionAdherence(on: "2026-01-02"), .unlogged)
    }
    func testIntentionalZeroFoodIsRecordedButWaterAloneIsNotFood() {
        var state = LogbookState.empty
        var zero = log("2026-01-01", calories: 0); zero.protein = 0; zero.carbohydrates = 0; zero.fat = 0
        state.nutrition.logs = [zero]
        state.nutrition.water = [WaterLog(date: "2026-01-02", milliliters: 250)]
        XCTAssertEqual(state.nutritionTotals(on: "2026-01-01").calories, 0)
        XCTAssertNil(state.nutritionTotals(on: "2026-01-02").calories)
        XCTAssertEqual(state.nutritionAdherence(on: "2026-01-02"), .unlogged)
    }
    func testDeletedFoodDoesNotLeaveAZeroDayInStatistics() {
        var state = LogbookState.empty
        var record = log("2026-01-01", calories: 500); record.deletedAt = .now
        state.nutrition.logs = [record]
        XCTAssertNil(state.nutritionTotals(on: record.date).calories)
        XCTAssertEqual(state.nutrition.logs.count, 1)
    }
    func testWeightScaleRevealsRecordedDropWithoutZeroBaseline() {
        let domain = WeightChartScale.domain(values: [85, 84.5, 82], unit: "kg")
        XCTAssertTrue(domain.contains(82)); XCTAssertTrue(domain.contains(85))
        XCTAssertEqual(domain.lowerBound, 81.4, accuracy: 0.00001)
        XCTAssertEqual(domain.upperBound, 85.6, accuracy: 0.00001)
        XCTAssertFalse(domain.contains(0))
    }
    func testWeightScaleHandlesSingleFlatAndPoundsValues() {
        let single = WeightChartScale.domain(values: [85, 85, .nan, .infinity, 0, -1], unit: "kg")
        XCTAssertLessThan(single.lowerBound, 85); XCTAssertGreaterThan(single.upperBound, 85)
        XCTAssertLessThan(single.upperBound - single.lowerBound, 2)
        let kg = WeightChartScale.domain(values: [85, 82], unit: "kg")
        let lb = WeightChartScale.domain(values: [85 * 2.2046226218, 82 * 2.2046226218], unit: "lb")
        XCTAssertEqual(lb.lowerBound, kg.lowerBound * 2.2046226218, accuracy: 0.000001)
        XCTAssertEqual(lb.upperBound, kg.upperBound * 2.2046226218, accuracy: 0.000001)
        XCTAssertEqual(WeightChartScale.domain(values: [], unit: "kg"), 0...1)
    }
    func testCalendarUsesFiveRecordedCategoriesAndHonorsDeletions() {
        var state = LogbookState.empty
        let day = "2026-01-01", start = date("2026-01-01")
        state.training.completedSessions = [WorkoutSession(templateName: "DA imported name", templateVersion: 1, localDate: day, startedAt: start, finishedAt: start.addingTimeInterval(600), exercises: [])]
        state.nutrition.logs = [log(day, calories: 100)]
        state.checkins.weights = [WeightLog(date: day, kilograms: 80)]
        state.checkins.sleep = [SleepLog(wakeDate: day, bedtime: start, wakeTime: start.addingTimeInterval(450 * 60))]
        let supplement = Supplement(name: "Synthetic supplement")
        state.checkins.supplements = [supplement]
        state.checkins.doses = [SupplementDose(supplementID: supplement.id, supplementName: supplement.name, date: day, taken: true, explicitlyMarked: true)]
        XCTAssertEqual(state.trackedCategories(on: day), TrackedCategory.allCases)
        XCTAssertEqual(Set(state.trackedCategories(on: day).map(\.symbol)).count, 5)
        state.training.completedSessions[0].deletedAt = .now
        state.nutrition.logs[0].deletedAt = .now
        state.checkins.weights[0].deletedAt = .now
        state.checkins.sleep[0].deletedAt = .now
        state.checkins.doses[0].deletedAt = .now
        XCTAssertTrue(state.trackedCategories(on: day).isEmpty)
    }
    func testWidgetUsesDatedTargetsAndActiveWaterForItsDisplayDate() {
        var state = LogbookState.empty
        state.nutrition.targets = NutritionTargets(calories: 9999, protein: 999, carbohydrates: 999, fat: 999)
        state.nutrition.targetHistory = [NutritionTargetSnapshot(effectiveDate: "2026-01-01", targets: NutritionTargets(calories: 2000, protein: 150, carbohydrates: 200, fat: 70))]
        state.nutrition.logs = [log("2026-01-02", calories: 500)]
        var deleted = WaterLog(date: "2026-01-02", milliliters: 250); deleted.deletedAt = .now
        state.nutrition.water = [WaterLog(date: "2026-01-01", milliliters: 1000), WaterLog(date: "2026-01-02", milliliters: 500), deleted]
        state.nutrition.waterGoalMilliliters = 3000
        let snapshot = WidgetNutritionSnapshot(state: state, date: date("2026-01-02"))
        XCTAssertEqual(snapshot.caloriesRemaining, 1500)
        XCTAssertEqual(snapshot.remaining(goal: snapshot.targets.protein, eaten: snapshot.totals.protein), 130)
        XCTAssertEqual(snapshot.waterMilliliters, 500)
        XCTAssertEqual(snapshot.waterGoal, 3000)
        XCTAssertNil(WidgetNutritionSnapshot(state: state, date: date("2026-01-03")).totals.calories)
    }
    func testWaterJournalSurvivesProjectionAndDoesNotReplayDeletedIDs() throws {
        let inbox = WidgetWaterInbox(directory: folder())
        let first = try inbox.enqueue(milliliters: 250, date: date("2026-01-01"))
        _ = try inbox.enqueue(milliliters: 500, date: date("2026-01-01"))
        let pending = try inbox.pending(); XCTAssertEqual(pending.count, 2)
        var state = LogbookState.empty
        var deleted = first; deleted.deletedAt = .now; state.nutrition.water = [deleted]
        let projected = WidgetWaterInbox.project(pending + pending, onto: state)
        XCTAssertEqual(projected.nutrition.water.count, 2)
        XCTAssertNotNil(projected.nutrition.water.first { $0.id == first.id }?.deletedAt)
        XCTAssertEqual(WidgetNutritionSnapshot(state: projected, date: date("2026-01-01")).waterMilliliters, 500)
        for item in pending { try inbox.acknowledge(item) }
        XCTAssertTrue(try inbox.pending().isEmpty)
    }
    func testWaterJournalRejectsBadAmountsAndPreservesUnreadableEvents() throws {
        let inbox = WidgetWaterInbox(directory: folder())
        XCTAssertThrowsError(try inbox.enqueue(milliliters: 0))
        XCTAssertThrowsError(try inbox.enqueue(milliliters: -250))
        try FileManager.default.createDirectory(at: inbox.directory, withIntermediateDirectories: true)
        let bad = inbox.directory.appendingPathComponent("water-\(UUID().uuidString).json")
        try Data("malformed".utf8).write(to: bad)
        XCTAssertThrowsError(try inbox.pending())
        XCTAssertEqual(try String(contentsOf: bad), "malformed")
    }

    func testFreshMealsAndWholeItemDefaults() throws {
        XCTAssertEqual(LogbookState.empty.nutrition.meals.map(\.name), ["Meal 1", "Meal 2", "Meal 3"])
        XCTAssertEqual(FoodPortionUnit.defaultAmount("each"), 1)
        XCTAssertEqual(FoodPortionUnit.defaultAmount("g"), 100)
        XCTAssertEqual(FoodPortionUnit.defaultAmount("ml"), 100)
        let sandwich = FoodDefinition(id: "sandwich", name: "Sandwich", basisAmount: 1, basisUnit: "each", calories: 500, protein: 25, carbohydrates: 55, fat: 17, source: "Synthetic")
        XCTAssertEqual(sandwich.multiplier(for: 1, unit: "each"), 1)
        XCTAssertEqual(sandwich.multiplier(for: 2, unit: "piece"), 2)
        XCTAssertNil(sandwich.multiplier(for: 100, unit: "g"))
    }

    @MainActor
    func testRemovingMealsPreservesHistoryAndCanBeRestoredAfterReload() throws {
        let repository = LogbookRepository(url: folder().appendingPathComponent("state.json"))
        let store = LogbookStore(repository: repository)
        let meal = try XCTUnwrap(store.state.nutrition.meals.first)
        let food = FoodDefinition(id: "sandwich", name: "Sandwich", basisAmount: 1, basisUnit: "each", calories: 500, protein: 25, carbohydrates: 55, fat: 17, source: "Synthetic")
        _ = store.logFood(food, meal: meal, quantity: 1, unit: "each", confirmed: true, date: "2026-01-01")
        let logs = store.state.nutrition.logs
        let persistedLogs = try repository.load().nutrition.logs
        store.removeMeal(meal.id)
        XCTAssertEqual(store.state.nutrition.meals.count, 2)
        XCTAssertEqual(store.state.nutrition.logs, logs)
        XCTAssertEqual(store.state.nutritionTotals(on: "2026-01-01").calories, 500)
        let reloaded = LogbookStore(repository: repository)
        XCTAssertEqual(reloaded.state.nutrition.archivedMeals?.first?.id, meal.id)
        reloaded.restoreMeal(meal.id)
        XCTAssertEqual(reloaded.state.nutrition.meals.count, 3)
        XCTAssertEqual(reloaded.state.nutrition.logs, persistedLogs)
        for item in reloaded.state.nutrition.meals { reloaded.removeMeal(item.id) }
        let newMeal = MealSlot(name: reloaded.nextMealName)
        _ = reloaded.logFood(food, meal: newMeal, quantity: 1, unit: "each", confirmed: true, date: "2026-01-02")
        XCTAssertEqual(reloaded.state.nutrition.meals.map(\.id), [newMeal.id])
        XCTAssertEqual(reloaded.state.nutritionTotals(on: "2026-01-02").calories, 500)
    }

    @MainActor
    func testWaterMergePreservesNewerAppChangesAndConsumesExactlyOnce() throws {
        let repository = LogbookRepository(url: folder().appendingPathComponent("state.json"))
        let store = LogbookStore(repository: repository)
        store.setNutritionTargets(calories: 2350, protein: 150, carbohydrates: 250, fat: 80)
        let inbox = WidgetWaterInbox(directory: repository.url.deletingLastPathComponent().appendingPathComponent("WidgetWaterActions"))
        let event = try inbox.enqueue(milliliters: 250)
        store.setWaterGoal(4000)
        store.consumeWidgetWaterActions(); store.consumeWidgetWaterActions()
        XCTAssertEqual(store.state.nutrition.water.count, 1)
        XCTAssertEqual(store.state.nutrition.water.first?.id, event.id)
        XCTAssertEqual(store.state.nutrition.targets.calories, 2350)
        XCTAssertEqual(store.state.nutrition.waterGoalMilliliters, 4000)
        XCTAssertTrue(try inbox.pending().isEmpty)
        XCTAssertEqual(try repository.load().nutrition.water.first?.id, event.id)
    }
    @MainActor
    func testFailedWaterSaveRetainsEventForRetry() throws {
        let repository = LogbookRepository(url: folder().appendingPathComponent("state.json"))
        let store = LogbookStore(repository: repository)
        let bytes = try Data(contentsOf: repository.url)
        let inbox = WidgetWaterInbox(directory: repository.url.deletingLastPathComponent().appendingPathComponent("WidgetWaterActions"))
        _ = try inbox.enqueue(milliliters: 250)
        try FileManager.default.removeItem(at: repository.url)
        try FileManager.default.createDirectory(at: repository.url, withIntermediateDirectories: true)
        store.consumeWidgetWaterActions()
        XCTAssertTrue(store.state.nutrition.water.isEmpty)
        XCTAssertNotNil(store.persistenceError)
        XCTAssertEqual(try inbox.pending().count, 1)
        try FileManager.default.removeItem(at: repository.url)
        try bytes.write(to: repository.url)
        store.consumeWidgetWaterActions()
        XCTAssertEqual(store.state.nutrition.water.count, 1)
        XCTAssertTrue(try inbox.pending().isEmpty)
    }
    @MainActor
    func testQueuedWaterSurvivesColdStartAndKeepsTapDate() throws {
        let repository = LogbookRepository(url: folder().appendingPathComponent("state.json"))
        let inbox = WidgetWaterInbox(directory: repository.url.deletingLastPathComponent().appendingPathComponent("WidgetWaterActions"))
        _ = try inbox.enqueue(milliliters: 250, date: date("2026-01-01"))
        _ = try inbox.enqueue(milliliters: 500, date: date("2026-01-02"))
        let store = LogbookStore(repository: repository)
        XCTAssertEqual(store.state.nutrition.water.count, 2)
        XCTAssertEqual(WidgetNutritionSnapshot(state: store.state, date: date("2026-01-02")).waterMilliliters, 500)
        XCTAssertTrue(try inbox.pending().isEmpty)
    }
    @MainActor
    func testDeletedWaterDoesNotResurrectWhenAcknowledgementWasInterrupted() throws {
        let repository = LogbookRepository(url: folder().appendingPathComponent("state.json"))
        let inbox = WidgetWaterInbox(directory: repository.url.deletingLastPathComponent().appendingPathComponent("WidgetWaterActions"))
        var record = try inbox.enqueue(milliliters: 250)
        record.deletedAt = .now
        var original = LogbookState.empty; original.nutrition.water = [record]; try repository.save(original)
        let store = LogbookStore(repository: repository)
        XCTAssertEqual(store.state.nutrition.water.count, 1)
        XCTAssertNotNil(store.state.nutrition.water.first?.deletedAt)
        XCTAssertTrue(try inbox.pending().isEmpty)
    }
}
