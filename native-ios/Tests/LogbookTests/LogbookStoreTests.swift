import XCTest
import UIKit
@testable import Logbook

@MainActor
final class LogbookStoreTests: XCTestCase {
    func testDatedMealDeletionRecalculatesAllMacrosAndUndoPreservesHistory() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        let meal = try XCTUnwrap(store.state.nutrition.meals.first)
        let food = FoodDefinition(id: "qa-sushi", name: "Sushi", basisAmount: 1, basisUnit: "item", calories: 195, protein: 10, carbohydrates: 32, fat: 3)
        for day in ["2026-12-19", "2026-12-20", "2026-12-20"] {
            XCTAssertTrue(store.logFood(food, meal: meal, quantity: 1, unit: "item", confirmed: true, date: day))
        }
        let receipt = try XCTUnwrap(store.deleteLoggedMeal(meal.id, on: "2026-12-20"))
        XCTAssertEqual(receipt.logs.count, 2)
        let totals = store.state.nutritionTotals(on: "2026-12-20")
        XCTAssertEqual(totals.calories ?? 0, 0)
        XCTAssertEqual(totals.protein ?? 0, 0)
        XCTAssertEqual(totals.carbohydrates ?? 0, 0)
        XCTAssertEqual(totals.fat ?? 0, 0)
        XCTAssertEqual(store.state.nutritionTotals(on: "2026-12-19").calories, 195)
        XCTAssertTrue(store.state.nutrition.meals.contains(meal))
        XCTAssertNil(store.deleteLoggedMeal(meal.id, on: "2026-12-20"))
        let reopened = LogbookStore(repository: repository)
        XCTAssertEqual(reopened.state.nutritionTotals(on: "2026-12-20").calories ?? 0, 0)
        XCTAssertTrue(reopened.undoFoodDeletion(receipt))
        XCTAssertFalse(reopened.undoFoodDeletion(receipt))
        XCTAssertEqual(reopened.state.nutritionTotals(on: "2026-12-20").calories, 390)
        XCTAssertEqual(reopened.state.nutrition.logs.count, 3)
        XCTAssertNotNil(reopened.deleteLoggedMeal(meal.id, on: "2026-12-19"))
        XCTAssertEqual(reopened.state.nutritionTotals(on: "2026-12-20").calories, 390, "Deleting yesterday cannot change today")
    }

    func testFoodDeletionRejectsWrongDateAndConflictingUndo() throws {
        let store = LogbookStore(repository: temporaryRepository())
        let meal = try XCTUnwrap(store.state.nutrition.meals.first)
        let food = FoodDefinition(id: "qa-grams", name: "Food", basisAmount: 100, basisUnit: "g", calories: 200, protein: 10, carbohydrates: 30, fat: 4)
        XCTAssertTrue(store.logFood(food, meal: meal, quantity: 25.5, unit: "g", confirmed: true, date: "2026-12-20"))
        let log = try XCTUnwrap(store.state.nutrition.logs.first)
        XCTAssertNil(store.deleteFoodEntries([log.id], on: "2026-12-19"))
        let first = try XCTUnwrap(store.deleteFoodEntries([log.id], on: log.date, at: Date(timeIntervalSince1970: 100)))
        XCTAssertTrue(store.undoFoodDeletion(first))
        let second = try XCTUnwrap(store.deleteFoodEntries([log.id], on: log.date, at: Date(timeIntervalSince1970: 200)))
        XCTAssertFalse(store.undoFoodDeletion(first))
        XCTAssertTrue(store.undoFoodDeletion(second))
        XCTAssertEqual(store.state.nutrition.logs.first?.quantity, 25.5)
        XCTAssertEqual(store.state.nutritionTotals(on: log.date).calories ?? 0, 51, accuracy: 0.001)
    }

    func testArchivedMealOrphanCanBeMovedWithoutChangingNutrientSnapshot() throws {
        let store = LogbookStore(repository: temporaryRepository())
        let meal = try XCTUnwrap(store.state.nutrition.meals.first)
        let destination = try XCTUnwrap(store.state.nutrition.meals.last)
        let food = FoodDefinition(id: "qa-volume", name: "Milk", basisAmount: 100, basisUnit: "ml", calories: 60, protein: 3, carbohydrates: 5, fat: 3)
        XCTAssertTrue(store.logFood(food, meal: meal, quantity: 125.5, unit: "ml", confirmed: true, date: "2026-12-20"))
        let log = try XCTUnwrap(store.state.nutrition.logs.first)
        store.removeMeal(meal.id)
        XCTAssertEqual(store.state.nutritionTotals(on: log.date).calories ?? 0, 75.3, accuracy: 0.001)
        XCTAssertFalse(store.moveFoodEntry(log.id, on: "2026-12-19", to: destination.id))
        XCTAssertTrue(store.moveFoodEntry(log.id, on: log.date, to: destination.id))
        var expected = log
        expected.mealID = destination.id
        expected.mealName = destination.name
        XCTAssertEqual(store.state.nutrition.logs.first, expected)
    }

    func testFoodDefinitionEditsAndArchiveDoNotRewriteHistoricalSnapshots() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        let meal = try XCTUnwrap(store.state.nutrition.meals.first)
        var food = FoodDefinition(id: "qa-definition", name: "Sandwich", basisAmount: 1, basisUnit: "item", calories: 195, protein: 10, carbohydrates: 32, fat: 3)
        store.addFoodDefinition(food)
        XCTAssertTrue(store.logFood(food, meal: meal, quantity: 1.5, unit: "item", confirmed: true, date: "2026-12-19"))
        let snapshot = try XCTUnwrap(store.state.nutrition.logs.first)
        food.name = "Updated sandwich"; food.calories = 250; food.archivedAt = .now
        food.isPersonal = true
        store.addFoodDefinition(food)
        XCTAssertEqual(store.state.nutrition.logs.first, snapshot)
        var providerCopy = food
        providerCopy.archivedAt = nil; providerCopy.isPersonal = false; providerCopy.calories = 999
        store.cacheFoodDefinitions([providerCopy])
        XCTAssertEqual(store.state.nutrition.foods.first { $0.id == food.id }, food, "Provider refresh cannot overwrite the user’s edit or archive")
        let reopened = LogbookStore(repository: repository)
        XCTAssertNotNil(reopened.state.nutrition.foods.first { $0.id == food.id }?.archivedAt)
        XCTAssertEqual(reopened.state.nutritionTotals(on: snapshot.date).calories, 292.5)
        food.archivedAt = nil; reopened.addFoodDefinition(food)
        XCTAssertNil(reopened.state.nutrition.foods.first { $0.id == food.id }?.archivedAt)
    }

    func testMixedUnitMealDeletionAndSingleDuplicateDeletionUseLogIdentities() throws {
        let store = LogbookStore(repository: temporaryRepository())
        let meal = try XCTUnwrap(store.state.nutrition.meals.first)
        let day = "2026-12-20"
        let foods = [
            FoodDefinition(id: "qa-g", name: "Grams", basisAmount: 100, basisUnit: "g", calories: 100, protein: 10, carbohydrates: 20, fat: 3),
            FoodDefinition(id: "qa-ml", name: "Volume", basisAmount: 100, basisUnit: "ml", calories: 50, protein: 2, carbohydrates: 5, fat: 1),
            FoodDefinition(id: "recipe-qa", name: "Recipe serving", basisAmount: 1, basisUnit: "item", calories: 195, protein: 10, carbohydrates: 30, fat: 5)
        ]
        for food in foods { XCTAssertTrue(store.logFood(food, meal: meal, quantity: food.basisAmount, unit: food.basisUnit, confirmed: true, date: day)) }
        XCTAssertTrue(store.logFood(foods[2], meal: meal, quantity: 1, unit: "item", confirmed: true, date: day))
        let duplicate = try XCTUnwrap(store.state.nutrition.logs.last)
        let single = try XCTUnwrap(store.deleteFoodEntries([duplicate.id], on: day))
        XCTAssertEqual(store.state.nutritionTotals(on: day).calories, 345)
        XCTAssertEqual(store.state.nutritionTotals(on: day).protein, 22)
        XCTAssertEqual(store.state.nutritionTotals(on: day).carbohydrates, 55)
        XCTAssertEqual(store.state.nutritionTotals(on: day).fat, 9)
        XCTAssertEqual(store.state.nutrition.logs.filter { $0.foodID == "recipe-qa" && $0.deletedAt == nil }.count, 1)
        XCTAssertTrue(store.undoFoodDeletion(single))
        let mealReceipt = try XCTUnwrap(store.deleteLoggedMeal(meal.id, on: day))
        XCTAssertEqual(mealReceipt.logs.count, 4)
        XCTAssertEqual(store.state.nutritionTotals(on: day).calories ?? 0, 0)
        XCTAssertTrue(store.undoFoodDeletion(mealReceipt))
        XCTAssertEqual(store.state.nutritionTotals(on: day).calories, 540)
        XCTAssertEqual(store.state.nutritionTotals(on: day).protein, 32)
        XCTAssertEqual(store.state.nutritionTotals(on: day).carbohydrates, 85)
        XCTAssertEqual(store.state.nutritionTotals(on: day).fat, 14)
    }

    func testKnownEmptySplitMigrationIsOnceOnlyAndPreservesExplicitNeutralTargets() throws {
        let repository = temporaryRepository()
        var state = LogbookState()
        let names = ["Back and Hamstrings", "Chest and Shoulders", "Back and Biceps", "Shoulders and Triceps", "Quads and Hamstrings", "Arms and Calves"]
        state.training.templates = names.map { WorkoutTemplate(name: $0) }
        let neutral = WorkoutTemplate(targetMuscleIDs: [], name: "Chest and Shoulders")
        state.training.templates.append(neutral)
        try repository.save(state)
        let store = LogbookStore(repository: repository)
        XCTAssertEqual(store.state.training.targetConfigurationVersion, 1)
        for name in names {
            let plan = try XCTUnwrap(store.state.training.templates.first { $0.name == name && $0.id != neutral.id })
            XCTAssertEqual(plan.targetMuscles, MuscleRegion.knownLegacySplitTargets(name: name))
            XCTAssertTrue(plan.exercises.isEmpty)
        }
        XCTAssertEqual(store.state.training.templates.first { $0.id == neutral.id }?.targetMuscleIDs, [])
        let newID = try XCTUnwrap(store.addTemplate(name: "Chest and Shoulders"))
        let reopened = LogbookStore(repository: repository)
        XCTAssertNil(reopened.state.training.templates.first { $0.id == newID }?.targetMuscleIDs, "A newly named plan cannot acquire anatomical facts on relaunch")
    }

    func testManualWorkoutTargetsOverrideMetadataAndRemainInActiveSnapshot() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        let id = try XCTUnwrap(store.addTemplate(name: "Manual targets"))
        store.appendExercise(try XCTUnwrap(store.state.training.exercises.first), toTemplate: id)
        let plan = try XCTUnwrap(store.state.training.templates.first { $0.id == id })
        store.setTemplateTargetMuscles(plan.id, regions: ["Chest", "Shoulders"])
        let configured = try XCTUnwrap(store.state.training.templates.first { $0.id == plan.id })
        XCTAssertEqual(configured.targetMuscles, [.chest, .shoulders])
        store.startWorkout(configured)
        XCTAssertEqual(store.state.training.activeSession?.targetMuscles, [.chest, .shoulders])
        store.setTemplateTargetMuscles(plan.id, regions: ["Quads"])
        XCTAssertEqual(store.state.training.activeSession?.targetMuscles, [.chest, .shoulders])
        let reopened = LogbookStore(repository: repository)
        XCTAssertEqual(reopened.state.training.activeSession?.targetMuscles, [.chest, .shoulders])
        XCTAssertEqual(reopened.state.training.templates.first { $0.id == plan.id }?.targetMuscles, [.quads])
    }

    func testPlanReplacementReorderingAndRemovalPreserveActiveWorkAndRotation() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        let id = try XCTUnwrap(store.addTemplate(name: "Plan edits"))
        for exercise in store.state.training.exercises.prefix(2) { store.appendExercise(exercise, toTemplate: id) }
        let initial = try XCTUnwrap(store.state.training.templates.first { $0.id == id })
        let row = try XCTUnwrap(initial.exercises.first)
        store.configurePlannedExercise(templateID: initial.id, exerciseID: row.id, setCount: 4, reps: 12, restSeconds: 120)
        let planned = try XCTUnwrap(store.state.training.templates.first { $0.id == initial.id })
        store.startWorkout(planned)
        let active = store.state.training.activeSession
        let history = store.state.training.completedSessions
        let rotation = store.state.training.rotationIndex
        let oldRow = try XCTUnwrap(planned.exercises.first)
        let replacement = try XCTUnwrap(store.state.training.exercises.first { $0.id != oldRow.exerciseID })
        XCTAssertTrue(store.replacePlannedExercise(oldRow.id, inTemplate: planned.id, with: replacement))
        let updated = try XCTUnwrap(store.state.training.templates.first { $0.id == planned.id })
        XCTAssertEqual(updated.version, planned.version + 1)
        XCTAssertEqual(updated.exercises.first?.sets, oldRow.sets)
        XCTAssertEqual(updated.exercises.first?.restSeconds, 120)
        XCTAssertEqual(updated.exercises.first?.id, oldRow.id)
        store.reorderTemplateExercises(templateID: planned.id, orderedIDs: [oldRow.id, oldRow.id, UUID()])
        let reordered = try XCTUnwrap(store.state.training.templates.first { $0.id == planned.id })
        XCTAssertEqual(Set(reordered.exercises.map(\.id)).count, reordered.exercises.count)
        XCTAssertEqual(reordered.exercises.count, planned.exercises.count)
        store.removeExercise(oldRow.id, fromTemplate: planned.id)
        XCTAssertFalse(store.state.training.templates.first { $0.id == planned.id }!.exercises.contains { $0.id == oldRow.id })
        XCTAssertEqual(store.state.training.activeSession, active)
        XCTAssertEqual(store.state.training.completedSessions, history)
        XCTAssertEqual(store.state.training.rotationIndex, rotation)
        let reopened = LogbookStore(repository: repository)
        XCTAssertEqual(reopened.state.training.activeSession?.id, active?.id)
        XCTAssertEqual(reopened.state.training.activeSession?.exercises, active?.exercises)
        XCTAssertEqual(reopened.state.training.activeSession?.templateVersion, active?.templateVersion)
        XCTAssertEqual(reopened.state.training.activeSession?.localDate, active?.localDate)
        XCTAssertEqual(reopened.state.training.activeSession?.startedAt.timeIntervalSince1970 ?? 0, active?.startedAt.timeIntervalSince1970 ?? 0, accuracy: 0.001, "Repository dates retain millisecond precision")
        XCTAssertEqual(reopened.state.training.templates.first { $0.id == planned.id }?.exercises.count, planned.exercises.count - 1)
    }

    func testEmptyPlanCannotStartButExplicitQuickWorkoutRemainsAvailable() {
        let store = LogbookStore(repository: temporaryRepository())
        let rotation = store.state.training.rotationIndex
        store.startWorkout(WorkoutTemplate(name: "Empty plan"))
        XCTAssertNil(store.state.training.activeSession)
        XCTAssertEqual(store.state.training.rotationIndex, rotation)
        store.startQuickWorkout()
        XCTAssertNotNil(store.state.training.activeSession)
        XCTAssertTrue(store.state.training.activeSession?.exercises.isEmpty == true)
        XCTAssertEqual(store.finishWorkout(confirmIncomplete: true), 0)
        XCTAssertTrue(store.state.training.completedSessions.isEmpty, "An empty freeform draft cannot fabricate a completed workout")
        XCTAssertNotNil(store.state.training.activeSession, "Rejected completion keeps the draft available for adding exercises")
        XCTAssertEqual(store.state.training.rotationIndex, rotation)
    }

    func testActiveReplacementPreservesPlanningButRejectsLoggedWork() throws {
        let store = LogbookStore(repository: temporaryRepository())
        let id = try XCTUnwrap(store.addTemplate(name: "Active replacement"))
        let first = try XCTUnwrap(store.state.training.exercises.first)
        let replacement = try XCTUnwrap(store.state.training.exercises.last)
        store.appendExercise(first, toTemplate: id)
        var plan = try XCTUnwrap(store.state.training.templates.first { $0.id == id })
        let rowID = try XCTUnwrap(plan.exercises.first?.id)
        store.configurePlannedExercise(templateID: id, exerciseID: rowID, setCount: 3, reps: 10, restSeconds: 45)
        plan = try XCTUnwrap(store.state.training.templates.first { $0.id == id })
        store.startWorkout(plan)
        let activeRow = try XCTUnwrap(store.state.training.activeSession?.exercises.first)
        store.updateExerciseNotes("Keep bench setup", exerciseID: activeRow.id)
        XCTAssertTrue(store.replaceUnstartedActiveExercise(activeRow.id, with: replacement))
        let updated = try XCTUnwrap(store.state.training.activeSession?.exercises.first)
        XCTAssertEqual(updated.sets, activeRow.sets)
        XCTAssertEqual(updated.restSeconds, 45)
        XCTAssertEqual(updated.notes, "Keep bench setup")
        let set = try XCTUnwrap(updated.sets.first)
        store.updateSet(exerciseID: updated.id, setID: set.id, weightKg: 10, reps: 10)
        let protected = store.state.training.activeSession
        XCTAssertFalse(store.replaceUnstartedActiveExercise(updated.id, with: first))
        XCTAssertEqual(store.state.training.activeSession, protected)
    }

    func testNutritionHistorySeriesExcludesDeletedEntriesAndAggregatesSameDay() throws {
        var first = FoodLog(
            foodID: "oats", foodName: "Oats", mealID: UUID(), mealName: "Breakfast",
            date: "2026-11-08", quantity: 100, unit: "g", calories: 380,
            protein: 13, carbohydrates: 68, fat: 7, confirmedAt: .now
        )
        let second = FoodLog(
            foodID: "milk", foodName: "Milk", mealID: UUID(), mealName: "Breakfast",
            date: "2026-11-08", quantity: 100, unit: "g", calories: 60,
            protein: 3, carbohydrates: 5, fat: 3, confirmedAt: .now
        )
        let outsideRange = FoodLog(
            foodID: "egg", foodName: "Egg", mealID: UUID(), mealName: "Breakfast",
            date: "2026-11-07", quantity: 1, unit: "piece", calories: 70,
            protein: 6, carbohydrates: 1, fat: 5, confirmedAt: .now
        )
        first.deletedAt = .now
        let logs = [first, second, outsideRange]

        let calories = NutritionHistorySeries.calories(from: logs, since: "2026-11-08")
        let protein = NutritionHistorySeries.protein(from: logs, since: "2026-11-08")

        XCTAssertEqual(calories, [DailyHistoryPoint(date: "2026-11-08", value: 60)])
        XCTAssertEqual(protein, [DailyHistoryPoint(date: "2026-11-08", value: 3)])
    }

    func testBundledExerciseDemonstrationsResolveOfflineAndDeclareCoverageExactly() throws {
        let store = LogbookStore(repository: temporaryRepository())
        let illustrated = store.state.training.exercises.filter { !($0.demonstrationAssets ?? []).isEmpty }
        XCTAssertEqual(illustrated.count, 30)
        XCTAssertEqual(illustrated.flatMap { $0.demonstrationAssets ?? [] }.count, 59)
        XCTAssertEqual(store.state.training.exercises.filter { ($0.demonstrationAssets ?? []).isEmpty }.count, 331)
        for exercise in illustrated {
            let credit = try XCTUnwrap(exercise.attribution, exercise.name)
            XCTAssertNotNil(credit.imageAuthor)
            XCTAssertTrue(["CC BY-SA 3.0", "CC BY-SA 4.0"].contains(credit.imageLicense ?? ""))
            for name in exercise.demonstrationAssets ?? [] { XCTAssertNotNil(UIImage(named: name), "Missing local demonstration: \(name)") }
        }
    }

    func testExpandedCatalogMergesOnceWithoutOverwritingPersonalOrHistoricalDefinitions() throws {
        let repository = temporaryRepository()
        var saved = LogbookState()
        let personal = ExerciseDefinition(id: "builtin-2", name: "My preserved bench", group: "Chest", equipment: "Barbell", description: "My personal cue", isCustom: true)
        let named = ExerciseDefinition(id: "custom-existing", name: "Dumbbell Floor Press", group: "Chest", equipment: "Dumbbell", isCustom: true)
        saved.training.exercises = [personal, named]
        try repository.save(saved)
        let store = LogbookStore(repository: repository)
        XCTAssertEqual(store.state.training.exercises.first { $0.id == personal.id }, personal)
        XCTAssertEqual(store.state.training.exercises.filter { $0.name.caseInsensitiveCompare(named.name) == .orderedSame }, [named])
        XCTAssertTrue(store.state.training.exercises.contains { $0.id == "catalog-v2-trap-bar-deadlift" })
        XCTAssertEqual(store.state.training.exerciseCatalogRevision, 2)
        let reopened = LogbookStore(repository: repository)
        XCTAssertEqual(reopened.state.training.exercises, store.state.training.exercises)
    }

    func testExpandedCatalogSizeAndStructuredTargetsSurvivePlanAndSessionSnapshots() throws {
        let store = LogbookStore(repository: temporaryRepository())
        let catalogue = store.state.training.exercises
        XCTAssertGreaterThanOrEqual(catalogue.count, 300)
        XCTAssertLessThanOrEqual(catalogue.count, 500)
        XCTAssertEqual(Set(catalogue.map(\.id)).count, catalogue.count)
        let exercise = try XCTUnwrap(catalogue.first { $0.id == "catalog-v2-trap-bar-deadlift" })
        XCTAssertEqual(exercise.primaryMuscleLabels, ["Quadriceps", "Glutes"])
        let id = try XCTUnwrap(store.addTemplate(name: "Catalog snapshot"))
        store.appendExercise(exercise, toTemplate: id)
        let template = try XCTUnwrap(store.state.training.templates.first { $0.id == id })
        XCTAssertEqual(template.targetMuscles, [.quads, .glutes])
        XCTAssertEqual(template.secondaryTargets(in: catalogue), [.hamstrings, .lowerBack])
        store.startWorkout(template)
        let active = try XCTUnwrap(store.state.training.activeSession)
        XCTAssertEqual(active.targetMuscles, [.quads, .glutes])
        XCTAssertEqual(active.secondaryTargets(in: []), [.hamstrings, .lowerBack], "Snapshots retain secondary metadata without depending on later catalog edits")
        store.removeExercise(template.exercises[0].id, fromTemplate: id)
        XCTAssertEqual(store.state.training.activeSession?.exercises, active.exercises)
    }

    func testBundledExerciseAndFoodCatalogsLoadForAnEmptyRepository() {
        let store = LogbookStore(repository: temporaryRepository())
        XCTAssertTrue(store.state.training.exercises.contains { $0.id == "builtin-2" && $0.name == "Flat barbell bench press" })
        XCTAssertFalse(store.state.nutrition.foods.isEmpty)
    }

    func testFoodAdditionRequiresQuantityConfirmationAndPersistsSnapshot() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        let meal = try XCTUnwrap(store.state.nutrition.meals.first)
        let food = FoodDefinition(id: "test-oats", name: "Oats", basisAmount: 100, basisUnit: "g", calories: 380, protein: 13, carbohydrates: 68, fat: 7)

        store.addFoodDefinition(food)
        XCTAssertFalse(store.logFood(food, meal: meal, quantity: 50, unit: "g", confirmed: false))
        XCTAssertTrue(store.state.nutrition.logs.isEmpty)
        XCTAssertTrue(store.logFood(food, meal: meal, quantity: 50, unit: "g", confirmed: true))
        XCTAssertEqual(store.state.nutritionTotals(on: LocalDay.string()).calories ?? 0, 190, accuracy: 0.001)
        XCTAssertEqual(store.state.nutritionTotals(on: LocalDay.string()).protein ?? 0, 6.5, accuracy: 0.001)

        let reopened = LogbookStore(repository: repository)
        let log = try XCTUnwrap(reopened.state.nutrition.logs.first)
        XCTAssertEqual(log.foodName, "Oats")
        XCTAssertEqual(log.quantity, 50)
        XCTAssertEqual(log.calories, 190, accuracy: 0.001)
        XCTAssertEqual(log.mealName, meal.name)
    }

    func testCachedProviderFoodsRemainSearchableAfterRepositoryReopen() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        let food = FoodDefinition(
            id: "off-cached-oats", name: "Oats · QA Foods", basisAmount: 100, basisUnit: "g",
            calories: 380, protein: 13, carbohydrates: 68, fat: 7,
            source: "Open Food Facts · community-contributed",
            verifiedServingGrams: 40,
            barcode: "0123456789012",
            sourceURL: "https://world.openfoodfacts.org/product/0123456789012"
        )

        store.cacheFoodDefinitions([food])
        let reopened = LogbookStore(repository: repository)

        XCTAssertEqual(reopened.state.nutrition.foods.first(where: { $0.id == food.id }), food)
    }

    func testVerifiedFoodPortionsHistoricalGoalsAndAdherenceAreConsistent() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        let meal = try XCTUnwrap(store.state.nutrition.meals.first)
        let oats = FoodDefinition(id: "cnf-oats-test", name: "Oats", basisAmount: 100, basisUnit: "g",
            calories: 380, protein: 13, carbohydrates: 68, fat: 7, source: "Canadian Nutrient File",
            verifiedServingGrams: 40, sourceURL: "https://food-nutrition.canada.ca/cnf-fce/")

        XCTAssertEqual(oats.multiplier(for: 1, unit: "serving") ?? -1, 0.4, accuracy: 0.0001)
        XCTAssertEqual(oats.multiplier(for: 1, unit: "oz") ?? -1, 0.283495, accuracy: 0.0001)
        XCTAssertNil(oats.multiplier(for: 1, unit: "cup"), "Unverified volume conversions are not offered")
        store.setNutritionTargets(calories: 2_000, protein: 100, carbohydrates: 220, fat: 65, effectiveDate: "2026-11-07")
        store.setNutritionTargets(calories: 2_200, protein: 120, carbohydrates: 240, fat: 70, effectiveDate: "2026-11-08")
        store.setNutritionTargets(calories: -1, protein: nil, carbohydrates: nil, fat: nil, effectiveDate: "2026-11-08")
        XCTAssertEqual(store.state.nutritionTargets(on: "2026-11-07").calories ?? -1, 2_000)
        XCTAssertEqual(store.state.nutritionTargets(on: "2026-11-08").calories ?? -1, 2_200)
        XCTAssertTrue(store.logFood(oats, meal: meal, quantity: 1, unit: "serving", confirmed: true, date: "2026-11-07"))
        XCTAssertEqual(store.state.nutritionTotals(on: "2026-11-07").calories ?? 0, 152, accuracy: 0.001)
        XCTAssertEqual(store.state.nutritionTotals(on: "2026-11-07").protein ?? 0, 5.2, accuracy: 0.001)
        XCTAssertEqual(store.state.nutritionAdherence(on: "2026-11-08"), .unlogged)
        XCTAssertEqual(store.state.nutritionAdherence(on: "2026-11-07"), .belowGoal)

        let reopened = LogbookStore(repository: repository)
        XCTAssertEqual(reopened.state.nutrition.targetHistory?.count, 3, "The legacy baseline remains alongside the two effective-dated goals")
        XCTAssertEqual(reopened.state.nutrition.foods.first(where: { $0.id == oats.id })?.verifiedServingGrams, 40)
        XCTAssertEqual(reopened.state.nutrition.logs.first?.date, "2026-11-07")
    }

    func testNutritionOnTargetStreakCountsBeyondChartWindowAndSkipsOnlyTodayWhenUnlogged() throws {
        let store = LogbookStore(repository: temporaryRepository())
        let today = Calendar.current.startOfDay(for: .now)
        let food = FoodDefinition(id: "streak-food", name: "Balanced meal", basisAmount: 1, basisUnit: "serving",
            calories: 2_000, protein: 120, carbohydrates: 220, fat: 65, isPersonal: true)
        let meal = try XCTUnwrap(store.state.nutrition.meals.first)
        for daysAgo in 1...9 {
            let date = try XCTUnwrap(Calendar.current.date(byAdding: .day, value: -daysAgo, to: today))
            let key = LocalDay.string(date)
            store.setNutritionTargets(calories: 2_000, protein: 100, carbohydrates: 220, fat: 65, effectiveDate: key)
            XCTAssertTrue(store.logFood(food, meal: meal, quantity: 1, unit: "serving", confirmed: true, date: key))
        }

        XCTAssertEqual(store.state.nutritionAdherence(on: LocalDay.string(today)), .unlogged)
        XCTAssertEqual(store.state.nutritionOnTargetStreak(asOf: today), 9, "An unlogged current day retains yesterday's streak, beyond the seven-day chart range")
        XCTAssertTrue(store.logFood(food, meal: meal, quantity: 1, unit: "serving", confirmed: true, date: LocalDay.string(today)))
        XCTAssertEqual(store.state.nutritionOnTargetStreak(asOf: today), 10, "A successful current day joins the existing streak")
    }

    func testMealCopyReplaceOnlyTouchesMatchingMealsAndKeepsEntrySnapshots() throws {
        let store = LogbookStore(repository: temporaryRepository())
        let foods = [
            FoodDefinition(id: "copy-a", name: "Egg", basisAmount: 1, basisUnit: "piece", calories: 70, protein: 6, carbohydrates: 0, fat: 5),
            FoodDefinition(id: "copy-b", name: "Toast", basisAmount: 1, basisUnit: "slice", calories: 90, protein: 4, carbohydrates: 15, fat: 1)
        ]
        let breakfast = MealSlot(name: "Breakfast")
        let snack = MealSlot(name: "Snack")
        let dinner = MealSlot(name: "Dinner")
        XCTAssertTrue(store.logFood(foods[0], meal: breakfast, quantity: 2, unit: "piece", confirmed: true, date: "2026-11-06"))
        XCTAssertTrue(store.logFood(foods[1], meal: snack, quantity: 1, unit: "slice", confirmed: true, date: "2026-11-06"))
        XCTAssertTrue(store.logFood(foods[1], meal: breakfast, quantity: 1, unit: "slice", confirmed: true, date: "2026-11-07"))
        XCTAssertTrue(store.logFood(foods[0], meal: dinner, quantity: 1, unit: "piece", confirmed: true, date: "2026-11-07"))

        XCTAssertEqual(store.copyMeals(from: "2026-11-06", to: "2026-11-07", replaceMatchingMeals: false), 2)
        XCTAssertEqual(store.state.nutrition.logs.filter { $0.date == "2026-11-07" && $0.deletedAt == nil }.count, 4, "Add appends copied entries without removing existing destination foods")
        XCTAssertEqual(store.copyMeals(from: "2026-11-06", to: "2026-11-07", replaceMatchingMeals: true), 2)
        let copied = store.state.nutrition.logs.filter { $0.date == "2026-11-07" && $0.deletedAt == nil }
        XCTAssertEqual(copied.count, 3, "The matching breakfast is replaced; unrelated dinner remains")
        XCTAssertEqual(copied.filter { $0.mealName == "Breakfast" }.map(\.foodName), ["Egg"])
        XCTAssertTrue(copied.contains { $0.mealName == "Dinner" && $0.foodName == "Egg" })
        XCTAssertEqual(store.recentlyDeletedFoodLogs().filter { $0.date == "2026-11-07" }.count, 3, "Replace preserves every matching destination record removed by Add then Replace")
        XCTAssertEqual(copied.first(where: { $0.foodName == "Egg" && $0.mealName == "Breakfast" })?.calories, 140)
        XCTAssertNotEqual(copied.first(where: { $0.mealName == "Breakfast" })?.id, store.state.nutrition.logs.first(where: { $0.date == "2026-11-06" })?.id)
    }

    func testFoodDeleteRestoreFavoritesRecipeAndWaterPersist() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        let meal = try XCTUnwrap(store.state.nutrition.meals.first)
        let banana = FoodDefinition(id: "personal-banana", name: "Banana", basisAmount: 100, basisUnit: "g", calories: 89, protein: 1.1, carbohydrates: 22.8, fat: 0.3, source: "Personal manual entry", isPersonal: true)
        XCTAssertTrue(store.logFood(banana, meal: meal, quantity: 100, unit: "g", confirmed: true, date: "2026-11-08"))
        let log = try XCTUnwrap(store.state.nutrition.logs.first)
        store.setFoodFavorite(banana.id, isFavorite: true)
        let ingredient = try XCTUnwrap(store.makeRecipeIngredient(food: banana, quantity: 100, unit: "g"))
        let recipeID = try XCTUnwrap(store.saveRecipe(name: "Banana bowl", ingredients: [ingredient], yieldAmount: 2, yieldUnit: "servings"))
        let recipe = try XCTUnwrap(store.state.nutrition.recipes?.first(where: { $0.id == recipeID }))
        let recipeFood = store.foodDefinition(for: recipe)
        XCTAssertEqual(recipeFood.calories, 44.5, accuracy: 0.001)
        XCTAssertTrue(store.logFood(recipeFood, meal: meal, quantity: 1, unit: "servings", confirmed: true, date: "2026-11-08"))
        store.addWater(500, date: "2026-11-08")
        store.setWaterGoal(2_000)
        let water = try XCTUnwrap(store.state.nutrition.water.first)
        XCTAssertTrue(store.updateWaterLog(water.id, milliliters: 750, date: "2026-11-07"))
        store.removeWater(water.id)
        XCTAssertEqual(store.recentlyDeletedWaterLogs().map(\.id), [water.id])
        XCTAssertTrue(store.restoreDeletedWaterLog(water.id))
        store.deleteRecipe(recipeID)
        XCTAssertEqual(store.recentlyDeletedRecipes().map(\.id), [recipeID])
        XCTAssertTrue(store.restoreDeletedRecipe(recipeID))
        store.deleteFoodLog(log.id)
        XCTAssertTrue((store.state.nutritionTotals(on: "2026-11-08").calories ?? 0) < 100)
        XCTAssertEqual(store.recentlyDeletedFoodLogs().map(\.id), [log.id])
        XCTAssertTrue(store.restoreDeletedFoodLog(log.id))

        let reopened = LogbookStore(repository: repository)
        XCTAssertTrue(reopened.state.nutrition.favoriteFoodIDs?.contains(banana.id) == true)
        XCTAssertEqual(reopened.state.nutrition.waterGoalMilliliters, 2_000)
        XCTAssertEqual(reopened.state.nutrition.water.first?.milliliters, 750)
        XCTAssertEqual(reopened.state.nutrition.water.first?.date, "2026-11-07")
        XCTAssertEqual(reopened.state.nutrition.recipes?.first?.name, "Banana bowl")
        XCTAssertNil(reopened.state.nutrition.logs.first(where: { $0.id == log.id })?.deletedAt)
    }

    func testCustomWaterAmountValidatesRangeAndKeepsItsHistoricalDate() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        store.addWater(0, date: "2026-11-07")
        store.addWater(5_001, date: "2026-11-07")
        XCTAssertTrue(store.state.nutrition.water.isEmpty, "Amounts outside the supported custom-entry range are ignored")
        store.addWater(375, date: "2026-11-07")
        XCTAssertEqual(store.state.nutrition.water.first?.milliliters, 375)
        XCTAssertEqual(store.state.nutrition.water.first?.date, "2026-11-07")
        let reopened = LogbookStore(repository: repository)
        XCTAssertEqual(reopened.state.nutrition.water.first?.milliliters, 375)
        XCTAssertEqual(reopened.state.nutrition.water.first?.date, "2026-11-07")
    }

    func testEditingRecipeChangesFutureNutritionWithoutRewritingLoggedSnapshot() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        let meal = try XCTUnwrap(store.state.nutrition.meals.first)
        let oats = FoodDefinition(id: "recipe-oats", name: "Oats", basisAmount: 100, basisUnit: "g", calories: 380, protein: 13, carbohydrates: 68, fat: 7, isPersonal: true)
        let firstIngredient = try XCTUnwrap(store.makeRecipeIngredient(food: oats, quantity: 100, unit: "g"))
        let recipeID = try XCTUnwrap(store.saveRecipe(name: "Oat bowl", ingredients: [firstIngredient], yieldAmount: 1, yieldUnit: "servings"))
        let initialRecipe = try XCTUnwrap(store.state.nutrition.recipes?.first { $0.id == recipeID })
        XCTAssertTrue(store.logFood(store.foodDefinition(for: initialRecipe), meal: meal, quantity: 1, unit: "servings", confirmed: true, date: "2026-11-07"))
        let historical = try XCTUnwrap(store.state.nutrition.logs.first)

        let revisedIngredient = try XCTUnwrap(store.makeRecipeIngredient(food: oats, quantity: 200, unit: "g"))
        XCTAssertEqual(store.saveRecipe(name: "Oat bowl revised", ingredients: [revisedIngredient], yieldAmount: 1, yieldUnit: "servings", id: recipeID), recipeID)
        let revisedRecipe = try XCTUnwrap(store.state.nutrition.recipes?.first { $0.id == recipeID })
        XCTAssertEqual(store.foodDefinition(for: revisedRecipe).calories, 760, accuracy: 0.001)

        let reopened = LogbookStore(repository: repository)
        let savedLog = try XCTUnwrap(reopened.state.nutrition.logs.first { $0.id == historical.id })
        XCTAssertEqual(savedLog.foodName, "Oat bowl")
        XCTAssertEqual(savedLog.calories, 380, accuracy: 0.001, "Recipe changes affect future food logs; past entries retain nutrient snapshots")
        XCTAssertEqual(savedLog.date, "2026-11-07")
    }

    func testRecentlyDeletedFoodExpiresAndEarlyPermanentDeletePersists() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        let meal = try XCTUnwrap(store.state.nutrition.meals.first)
        let food = FoodDefinition(id: "expiry-test-food", name: "Expiry test food", basisAmount: 100, basisUnit: "g", calories: 10, protein: 1, carbohydrates: 1, fat: 0)
        XCTAssertTrue(store.logFood(food, meal: meal, quantity: 100, unit: "g", confirmed: true))
        let expiredLog = try XCTUnwrap(store.state.nutrition.logs.first)
        let expiredAt = Date.now.addingTimeInterval(-31 * 24 * 60 * 60)
        store.deleteFoodLog(expiredLog.id, at: expiredAt)
        store.addWater(250)
        let expiredWater = try XCTUnwrap(store.state.nutrition.water.first)
        store.removeWater(expiredWater.id, at: expiredAt)
        let ingredient = try XCTUnwrap(store.makeRecipeIngredient(food: food, quantity: 100, unit: "g"))
        let expiredRecipeID = try XCTUnwrap(store.saveRecipe(name: "Expired recipe", ingredients: [ingredient], yieldAmount: 1, yieldUnit: "servings"))
        store.deleteRecipe(expiredRecipeID, at: expiredAt)

        XCTAssertTrue(store.logFood(food, meal: meal, quantity: 50, unit: "g", confirmed: true))
        let permanentLog = try XCTUnwrap(store.state.nutrition.logs.first(where: { $0.id != expiredLog.id }))
        store.deleteFoodLog(permanentLog.id)
        store.permanentlyDeleteFoodLog(permanentLog.id)

        let reopened = LogbookStore(repository: repository)
        XCTAssertFalse(reopened.state.nutrition.logs.contains(where: { $0.id == expiredLog.id }), "Expired food deletion must be purged and saved on repository reopen")
        XCTAssertFalse(reopened.state.nutrition.logs.contains(where: { $0.id == permanentLog.id }), "Explicit permanent deletion must remain deleted after reopen")
        XCTAssertFalse(reopened.state.nutrition.water.contains(where: { $0.id == expiredWater.id }), "Expired water deletion must be purged on repository reopen")
        XCTAssertFalse(reopened.state.nutrition.recipes?.contains(where: { $0.id == expiredRecipeID }) == true, "Expired recipe deletion must be purged on repository reopen")
    }

    func testBarcodeUnknownResponseIsNotConvertedIntoAnAssociatedFood() throws {
        let data = Data(#"{"code":"0000000000000","status":0,"status_verbose":"product not found"}"#.utf8)
        XCTAssertNil(try FoodCatalogService.parseBarcodeResponse(data, requestedCode: "0000000000000"))
    }

    func testBarcodeProductRetainsProviderIdentityAndOnlyVerifiedGramServing() throws {
        let payload = #"{"code":"3017620422003","status":1,"product":{"code":"3017620422003","product_name":"QA hazelnut spread","brands":"Example","serving_size":"30 g","serving_quantity":30,"nutriments":{"energy-kcal_100g":539,"proteins_100g":5.4,"carbohydrates_100g":57.5,"fat_100g":30.9}}}"#
        let food = try XCTUnwrap(FoodCatalogService.parseBarcodeResponse(Data(payload.utf8), requestedCode: "3017620422003"))
        XCTAssertEqual(food.barcode, "3017620422003")
        XCTAssertEqual(food.source, "Open Food Facts · community-contributed")
        XCTAssertEqual(food.multiplier(for: 1, unit: "serving") ?? -1, 0.3, accuracy: 0.0001)
        XCTAssertEqual(food.multiplier(for: 30, unit: "g") ?? -1, 0.3, accuracy: 0.0001)

        let unverifiedServing = #"{"code":"3017620422003","status":1,"product":{"code":"3017620422003","product_name":"QA food","serving_size":"1 cup","serving_quantity":30,"nutriments":{"energy-kcal_100g":100,"proteins_100g":1,"carbohydrates_100g":2,"fat_100g":3}}}"#
        let unverified = try XCTUnwrap(FoodCatalogService.parseBarcodeResponse(Data(unverifiedServing.utf8), requestedCode: "3017620422003"))
        XCTAssertNil(unverified.multiplier(for: 1, unit: "serving"), "A serving quantity without a gram unit cannot authorize a gram conversion")
    }

    func testOpenFoodFactsSearchIgnoresTextMetadataInsideNutrientMap() throws {
        // Real OFF results mix numeric nutrient measures with textual units and
        // modifiers in the same object. Nonnumeric metadata must not discard an
        // otherwise valid food search result.
        let payload = #"{"products":[{"code":"7622210449283","product_name":"Prince","brands":"Example","serving_size":"20g","serving_quantity":20,"nutriments":{"energy-kcal_100g":467,"proteins_100g":6.3,"carbohydrates_100g":69,"fat_100g":17,"energy-kcal_unit":"kcal","sodium_modifier":"~"}}]}"#
        let foods = try FoodCatalogService.parseSearchResponse(Data(payload.utf8))
        let food = try XCTUnwrap(foods.first)
        XCTAssertEqual(food.id, "off-7622210449283")
        XCTAssertEqual(food.calories, 467)
        XCTAssertEqual(food.protein, 6.3, accuracy: 0.001)
        XCTAssertEqual(food.carbohydrates, 69)
        XCTAssertEqual(food.fat, 17)
        XCTAssertEqual(food.verifiedServingGrams, 20)
    }

    func testLegacyNutritionPayloadDecodesWithoutNewFoodFields() throws {
        let encoded = try JSONEncoder.logbook.encode(NutritionState())
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: encoded) as? [String: Any])
        object.removeValue(forKey: "targetHistory")
        object.removeValue(forKey: "favoriteFoodIDs")
        object.removeValue(forKey: "recipes")
        object.removeValue(forKey: "waterGoalMilliliters")
        object.removeValue(forKey: "calorieTolerance")
        let legacyData = try JSONSerialization.data(withJSONObject: object)
        let decoded = try JSONDecoder.logbook.decode(NutritionState.self, from: legacyData)
        XCTAssertNil(decoded.targetHistory)
        XCTAssertNil(decoded.recipes)

        let oldWater = try JSONDecoder.logbook.decode(WaterLog.self, from: Data(#"{"id":"00000000-0000-0000-0000-000000000001","date":"2026-11-08","milliliters":250}"#.utf8))
        let oldRecipe = try JSONDecoder.logbook.decode(FoodRecipe.self, from: Data(#"{"id":"legacy-recipe","name":"Legacy","ingredients":[],"yieldAmount":1,"yieldUnit":"servings"}"#.utf8))
        XCTAssertNil(oldWater.deletedAt)
        XCTAssertNotEqual(oldWater.createdAt, .distantPast, "Legacy water entries without a timestamp receive a usable creation date")
        XCTAssertNil(oldRecipe.deletedAt)
        XCTAssertNotEqual(oldRecipe.updatedAt, .distantPast, "Legacy recipes without an edit timestamp receive a usable update date")
    }

    func testWorkoutSetCanBeLoggedAndFinishedThenReopened() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        let templateID = try XCTUnwrap(store.addTemplate(name: "Upper A"))
        let exercise = ExerciseDefinition(id: "test-bench", name: "Bench Press", group: "Chest", equipment: "Barbell")
        store.appendExercise(exercise, toTemplate: templateID)
        let template = try XCTUnwrap(store.state.training.templates.first)
        store.startWorkout(template)

        let active = try XCTUnwrap(store.state.training.activeSession)
        let row = try XCTUnwrap(active.exercises.first)
        XCTAssertFalse(row.sets.isEmpty)
        for plannedSet in row.sets {
            store.updateSet(exerciseID: row.id, setID: plannedSet.id, weightKg: 60, reps: 8)
            XCTAssertTrue(store.toggleSet(exerciseID: row.id, setID: plannedSet.id))
        }
        XCTAssertEqual(store.finishWorkout(confirmIncomplete: false), -1)

        let reopened = LogbookStore(repository: repository)
        XCTAssertNil(reopened.state.training.activeSession)
        let saved = try XCTUnwrap(reopened.state.training.completedSessions.first)
        XCTAssertEqual(saved.templateName, "Upper A")
        XCTAssertEqual(saved.exercises.first?.sets.first?.weightKg, 60)
        XCTAssertEqual(saved.exercises.first?.sets.first?.reps, 8)
        XCTAssertEqual(saved.exercises.first?.sets.first?.completed, true)
    }

    func testProgramsKeepIndependentFlexibleRotationsAndOutOfOrderCompletion() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        let firstProgram = try XCTUnwrap(store.state.training.activeProgram?.id)

        var firstProgramTemplateIDs: [UUID] = []
        for number in 1...10 {
            firstProgramTemplateIDs.append(try XCTUnwrap(store.addTemplate(name: "A\(number)")))
        }
        XCTAssertEqual(store.state.training.activeProgram?.templateIDs.count, 10, "Programs support flexible rotations longer than eight workouts")
        XCTAssertEqual(store.state.training.scheduledTemplate?.id, firstProgramTemplateIDs[0])

        XCTAssertTrue(store.skipScheduledWorkout())
        XCTAssertTrue(store.skipScheduledWorkout())
        XCTAssertEqual(store.state.training.scheduledTemplate?.id, firstProgramTemplateIDs[2])
        XCTAssertTrue(store.state.training.completedSessions.isEmpty, "Skipping advances without creating workout history")

        let secondProgram = try XCTUnwrap(store.addProgram(name: "Strength B"))
        let b1 = try XCTUnwrap(store.addTemplate(name: "B1"))
        _ = try XCTUnwrap(store.addTemplate(name: "B2"))
        XCTAssertEqual(store.state.training.scheduledTemplate?.id, b1)

        store.setActiveProgram(firstProgram)
        XCTAssertEqual(store.state.training.scheduledTemplate?.id, firstProgramTemplateIDs[2])
        let definition = try XCTUnwrap(store.state.training.exercises.first)
        for id in [firstProgramTemplateIDs[7], firstProgramTemplateIDs[2]] { store.appendExercise(definition, toTemplate: id) }
        let outOfOrder = try XCTUnwrap(store.state.training.templates.first { $0.id == firstProgramTemplateIDs[7] })
        store.startWorkout(outOfOrder)
        try completeEverySet(in: store)
        XCTAssertEqual(store.finishWorkout(confirmIncomplete: false), -1)
        XCTAssertEqual(store.state.training.scheduledTemplate?.id, firstProgramTemplateIDs[2], "Finishing a non-next workout leaves the scheduled item unchanged")

        let scheduled = try XCTUnwrap(store.state.training.templates.first { $0.id == firstProgramTemplateIDs[2] })
        store.startWorkout(scheduled)
        try completeEverySet(in: store)
        XCTAssertEqual(store.finishWorkout(confirmIncomplete: false), -1)
        XCTAssertEqual(store.state.training.scheduledTemplate?.id, firstProgramTemplateIDs[3])

        store.setActiveProgram(secondProgram)
        XCTAssertEqual(store.state.training.scheduledTemplate?.id, b1, "Switching programs restores its own saved rotation")
        let reopened = LogbookStore(repository: repository)
        XCTAssertEqual(reopened.state.training.activeProgram?.id, secondProgram)
        XCTAssertEqual(reopened.state.training.scheduledTemplate?.id, b1)
        XCTAssertEqual(reopened.state.training.programs?.first(where: { $0.id == firstProgram })?.rotationIndex, 3)
    }

    func testScheduledIncompleteWorkoutAdvancesButDiscardDoesNot() throws {
        let store = LogbookStore(repository: temporaryRepository())
        let firstID = try XCTUnwrap(store.addTemplate(name: "Scheduled A"))
        let secondID = try XCTUnwrap(store.addTemplate(name: "Scheduled B"))
        let exercise = ExerciseDefinition(id: "schedule-test", name: "Squat", group: "Legs", equipment: "Barbell")
        store.appendExercise(exercise, toTemplate: firstID)
        let first = try XCTUnwrap(store.state.training.templates.first { $0.id == firstID })

        store.startWorkout(first)
        let active = try XCTUnwrap(store.state.training.activeSession)
        XCTAssertGreaterThan(store.finishWorkout(confirmIncomplete: false), 0)
        XCTAssertEqual(store.finishWorkout(confirmIncomplete: true), -1)
        XCTAssertEqual(store.state.training.scheduledTemplate?.id, secondID, "Confirmed partial save still completes the scheduled slot")

        let programID = try XCTUnwrap(store.state.training.activeProgram?.id)
        store.moveTemplate(secondID, toProgram: programID, at: 0)
        XCTAssertEqual(store.state.training.scheduledTemplate?.id, secondID)
        let second = try XCTUnwrap(store.state.training.templates.first { $0.id == secondID })
        store.startWorkout(second)
        store.discardWorkout()
        XCTAssertEqual(store.state.training.scheduledTemplate?.id, secondID)
        XCTAssertTrue(store.state.training.completedSessions.contains { $0.id == active.id })
    }

    func testSwitchingProgramDuringDraftFinishesAgainstOriginProgram() throws {
        let store = LogbookStore(repository: temporaryRepository())
        let originID = try XCTUnwrap(store.state.training.activeProgram?.id)
        let a1 = try XCTUnwrap(store.addTemplate(name: "Origin A1"))
        _ = try XCTUnwrap(store.addTemplate(name: "Origin A2"))
        store.appendExercise(try XCTUnwrap(store.state.training.exercises.first), toTemplate: a1)
        let a = try XCTUnwrap(store.state.training.templates.first { $0.id == a1 })
        store.startWorkout(a)
        XCTAssertEqual(store.state.training.activeSession?.programID, originID)

        let otherID = try XCTUnwrap(store.addProgram(name: "Other"))
        let otherTemplateID = try XCTUnwrap(store.addTemplate(name: "Other 1"))
        store.setActiveProgram(originID)
        store.setActiveProgram(otherID)
        try completeEverySet(in: store)
        XCTAssertEqual(store.finishWorkout(confirmIncomplete: false), -1)
        XCTAssertEqual(store.state.training.activeProgram?.id, otherID)
        XCTAssertEqual(store.state.training.scheduledTemplate?.id, otherTemplateID)
        XCTAssertEqual(store.state.training.programs?.first(where: { $0.id == originID })?.rotationIndex, 1)
    }

    func testLegacySingleRotationMigratesWithoutResettingItsUpcomingWorkout() throws {
        let repository = temporaryRepository()
        var legacy = LogbookState.empty
        let first = WorkoutTemplate(name: "Legacy A")
        let second = WorkoutTemplate(name: "Legacy B")
        legacy.training.templates = [first, second]
        legacy.training.rotationIndex = 1
        legacy.training.programs = nil
        legacy.training.activeProgramID = nil
        try repository.save(legacy)

        let migrated = LogbookStore(repository: repository)
        XCTAssertEqual(migrated.state.training.availablePrograms.count, 1)
        XCTAssertEqual(migrated.state.training.activeProgram?.name, "Program 1")
        XCTAssertEqual(migrated.state.training.activeProgram?.templateIDs, [first.id, second.id])
        XCTAssertEqual(migrated.state.training.scheduledTemplate?.id, second.id)

        let reopened = LogbookStore(repository: repository)
        XCTAssertEqual(reopened.state.training.activeProgram?.id, migrated.state.training.activeProgram?.id)
        XCTAssertEqual(reopened.state.training.scheduledTemplate?.id, second.id)
    }

    func testEstimatedOneRepMaxUsesFirstWorkoutAsBaselineAndOnlyOneRecordPerExerciseWorkout() throws {
        let repository = temporaryRepository()
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        let baseline = completedSession(at: start, exerciseID: "bench", name: "Bench Press", sets: [(50, 10), (60, 5)])
        let improvement = completedSession(at: start.addingTimeInterval(86_400), exerciseID: "bench", name: "Bench Press", sets: [(63, 5), (65, 5)])
        let noImprovement = completedSession(at: start.addingTimeInterval(172_800), exerciseID: "bench", name: "Bench Press", sets: [(60, 5)])
        var initial = LogbookState.empty
        initial.training.completedSessions = [baseline, improvement, noImprovement]
        try repository.save(initial)

        let store = LogbookStore(repository: repository)
        let records = store.state.training.personalRecordEvents
        XCTAssertEqual(records.count, 1, "The first workout is baseline; multiple better sets in one later workout produce one event")
        XCTAssertEqual(records.first?.sessionID, improvement.id)
        XCTAssertEqual(records.first?.estimatedOneRepMaxKg ?? 0, 65 * (1 + 5.0 / 30), accuracy: 0.001)
        XCTAssertEqual(records.first?.previousBestKg ?? 0, 60 * (1 + 5.0 / 30), accuracy: 0.001)
    }

    func testCompletingLiveWorkoutSurfacesImprovementOverHistoricalBaseline() throws {
        let repository = temporaryRepository()
        let baselineDate = Date.now.addingTimeInterval(-86_400)
        let baseline = completedSession(at: baselineDate, exerciseID: "live-bench", name: "Bench Press", sets: [(60, 8)])
        let exercise = ExerciseDefinition(id: "live-bench", name: "Bench Press", group: "Chest", equipment: "Barbell")
        let template = WorkoutTemplate(name: "Upper Body", exercises: [
            PlannedExercise(exerciseID: exercise.id, name: exercise.name, muscle: exercise.group, equipment: exercise.equipment, sets: [PlannedSet()])
        ])
        var initial = LogbookState.empty
        initial.training.exercises = [exercise]
        initial.training.templates = [template]
        let program = WorkoutProgram(name: "Strength", templateIDs: [template.id])
        initial.training.programs = [program]
        initial.training.activeProgramID = program.id
        initial.training.completedSessions = [baseline]
        try repository.save(initial)

        let store = LogbookStore(repository: repository)
        store.startWorkout(template)
        let active = try XCTUnwrap(store.state.training.activeSession)
        let activeExercise = try XCTUnwrap(active.exercises.first)
        let workingSet = try XCTUnwrap(activeExercise.sets.first)
        store.updateSet(exerciseID: activeExercise.id, setID: workingSet.id, weightKg: 80, reps: 8)
        XCTAssertTrue(store.toggleSet(exerciseID: activeExercise.id, setID: workingSet.id))
        XCTAssertEqual(store.finishWorkout(confirmIncomplete: false), -1)

        let saved = try XCTUnwrap(store.state.training.completedSessions.first { $0.id == active.id })
        let record = try XCTUnwrap(store.state.training.personalRecordEvents.first { $0.sessionID == saved.id })
        XCTAssertEqual(record.exerciseID, "live-bench")
        XCTAssertEqual(record.estimatedOneRepMaxKg, 80 * (1 + 8.0 / 30), accuracy: 0.001)
        XCTAssertEqual(record.previousBestKg, 60 * (1 + 8.0 / 30), accuracy: 0.001)
    }

    func testHistoricalEditsDeletionAndRestoreRecalculatePersonalRecords() throws {
        let repository = temporaryRepository()
        let start = Date(timeIntervalSince1970: 1_800_100_000)
        let baseline = completedSession(at: start, exerciseID: "squat", name: "Squat", sets: [(80, 8)])
        let next = completedSession(at: start.addingTimeInterval(86_400), exerciseID: "squat", name: "Squat", sets: [(90, 8)])
        var initial = LogbookState.empty
        initial.training.completedSessions = [baseline, next]
        try repository.save(initial)
        let store = LogbookStore(repository: repository)
        XCTAssertEqual(store.state.training.personalRecordEvents.count, 1)

        let editableSet = try XCTUnwrap(next.exercises.first?.sets.first)
        let exercise = try XCTUnwrap(next.exercises.first)
        store.updateCompletedWorkoutSet(sessionID: next.id, exerciseID: exercise.id, setID: editableSet.id, weightKg: 70, reps: 8, completed: true)
        XCTAssertTrue(store.state.training.personalRecordEvents.isEmpty, "Editing historical sets recalculates derived records immediately")

        store.updateCompletedWorkoutSet(sessionID: next.id, exerciseID: exercise.id, setID: editableSet.id, weightKg: 95, reps: 8, completed: true)
        XCTAssertEqual(store.state.training.personalRecordEvents.count, 1)
        let deletedAt = Date(timeIntervalSince1970: 1_800_200_000)
        store.deleteCompletedWorkout(next.id, at: deletedAt)
        XCTAssertTrue(store.state.training.visibleCompletedSessions.contains { $0.id == next.id } == false)
        XCTAssertTrue(store.state.training.personalRecordEvents.isEmpty)
        XCTAssertEqual(store.state.training.recentlyDeletedSessions(asOf: deletedAt).map(\.id), [next.id])

        XCTAssertTrue(store.restoreDeletedWorkout(next.id, at: deletedAt.addingTimeInterval(29 * 24 * 60 * 60)))
        XCTAssertEqual(store.state.training.personalRecordEvents.count, 1, "Restoring a workout recomputes its PR")
        store.deleteCompletedWorkout(next.id, at: deletedAt)
        store.permanentlyDeleteWorkout(next.id)
        XCTAssertNil(store.state.training.completedSessions.first { $0.id == next.id })
    }

    func testRecentlyDeletedWorkoutExpiresAfterThirtyDays() throws {
        let repository = temporaryRepository()
        let completed = completedSession(at: Date(timeIntervalSince1970: 1_800_300_000), exerciseID: "deadlift", name: "Deadlift", sets: [(100, 5)])
        var initial = LogbookState.empty
        initial.training.completedSessions = [completed]
        try repository.save(initial)
        let store = LogbookStore(repository: repository)
        let deletionDate = Date(timeIntervalSince1970: 1_800_400_000)
        store.deleteCompletedWorkout(completed.id, at: deletionDate)
        XCTAssertFalse(store.restoreDeletedWorkout(completed.id, at: deletionDate.addingTimeInterval(30 * 24 * 60 * 60)))
        XCTAssertTrue(store.state.training.recentlyDeletedSessions(asOf: deletionDate.addingTimeInterval(30 * 24 * 60 * 60)).isEmpty)
        store.purgeExpiredDeletedWorkouts(asOf: deletionDate.addingTimeInterval(30 * 24 * 60 * 60))
        XCTAssertTrue(store.state.training.completedSessions.isEmpty)
    }

    func testExerciseTrackingModesUseTheirOwnMeasurementsWithoutFalsePRs() throws {
        let store = LogbookStore(repository: temporaryRepository())
        let modes: [(String, ExerciseTrackingMode)] = [
            ("reps-row", .repsOnly),
            ("hold", .duration),
            ("carry", .weightAndDistance)
        ]
        let exercises = modes.map { id, mode in
            PlannedExercise(id: UUID(), exerciseID: id, name: id, muscle: "Test", equipment: "Other", sets: [PlannedSet()], trackingMode: mode)
        }
        store.startWorkout(WorkoutTemplate(name: "Alternate tracking", exercises: exercises))
        let session = try XCTUnwrap(store.state.training.activeSession)
        let reps = try XCTUnwrap(session.exercises.first { $0.trackingMode == .repsOnly })
        let duration = try XCTUnwrap(session.exercises.first { $0.trackingMode == .duration })
        let distance = try XCTUnwrap(session.exercises.first { $0.trackingMode == .weightAndDistance })

        store.updateSet(exerciseID: reps.id, setID: reps.sets[0].id, weightKg: nil, reps: 12)
        XCTAssertTrue(store.toggleSet(exerciseID: reps.id, setID: reps.sets[0].id))

        XCTAssertFalse(store.toggleSet(exerciseID: duration.id, setID: duration.sets[0].id))
        store.updateSetDuration(exerciseID: duration.id, setID: duration.sets[0].id, seconds: 40)
        XCTAssertTrue(store.toggleSet(exerciseID: duration.id, setID: duration.sets[0].id))

        XCTAssertFalse(store.toggleSet(exerciseID: distance.id, setID: distance.sets[0].id))
        store.updateSetDistance(exerciseID: distance.id, setID: distance.sets[0].id, weightKg: 20, distanceMeters: 100)
        XCTAssertTrue(store.toggleSet(exerciseID: distance.id, setID: distance.sets[0].id))
        XCTAssertEqual(store.finishWorkout(confirmIncomplete: true), -1)
        XCTAssertTrue(store.state.training.personalRecordEvents.isEmpty, "Non-weight-and-reps activities do not produce estimated 1RM records")
    }

    func testProgressionSuggestionOnlyChangesSessionAfterExplicitAcceptance() throws {
        let repository = temporaryRepository()
        let exerciseID = "progression-acceptance"
        let previous = completedSession(at: Date(timeIntervalSince1970: 1_800_000_000), exerciseID: exerciseID, name: "Bench Press", sets: [(60, 8)])
        var seededState = LogbookState.empty
        seededState.training.completedSessions = [previous]
        try repository.save(seededState)
        let store = LogbookStore(repository: repository)

        let exercise = PlannedExercise(exerciseID: exerciseID, name: "Bench Press", muscle: "Chest", equipment: "Barbell", sets: [PlannedSet(), PlannedSet()])
        store.startWorkout(WorkoutTemplate(name: "Progression", exercises: [exercise]))
        let active = try XCTUnwrap(store.state.training.activeSession)
        let row = try XCTUnwrap(active.exercises.first)

        XCTAssertTrue(row.sets.allSatisfy { $0.weightKg == nil }, "A suggestion does not silently prefill the user's workout")
        store.declineProgressionSuggestion(exerciseID: row.id)
        XCTAssertTrue(store.state.training.activeSession?.exercises.first?.sets.allSatisfy { $0.weightKg == nil } == true,
                      "Declining a suggestion leaves planned set values unchanged")
        XCTAssertEqual(store.state.training.activeSession?.declinedProgressionExerciseIDs, [row.id])
        store.discardWorkout()
        store.startWorkout(WorkoutTemplate(name: "Progression", exercises: [exercise]))
        let newRow = try XCTUnwrap(store.state.training.activeSession?.exercises.first)
        XCTAssertFalse(store.acceptProgressionSuggestion(exerciseID: newRow.id, weightKg: 0))
        XCTAssertTrue(store.acceptProgressionSuggestion(exerciseID: newRow.id, weightKg: 62.5))
        XCTAssertTrue(store.state.training.activeSession?.exercises.first?.sets.allSatisfy { $0.weightKg == 62.5 } == true)

        store.updateSet(exerciseID: newRow.id, setID: newRow.sets[0].id, weightKg: 65, reps: 8)
        XCTAssertFalse(store.acceptProgressionSuggestion(exerciseID: newRow.id, weightKg: 67.5), "An accepted set cannot be overwritten by a later suggestion")
    }

    func testZeroOrInvalidRepsCannotCompleteASetOrCreateAnEstimatedOneRepMaxRecord() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        let planned = PlannedExercise(exerciseID: "invalid-reps", name: "Press", muscle: "Chest", equipment: "Barbell", sets: [PlannedSet()])
        store.startWorkout(WorkoutTemplate(name: "Invalid entry", exercises: [planned]))
        let active = try XCTUnwrap(store.state.training.activeSession)
        let row = try XCTUnwrap(active.exercises.first)
        let set = try XCTUnwrap(row.sets.first)
        store.updateSet(exerciseID: row.id, setID: set.id, weightKg: 100, reps: 0)
        XCTAssertFalse(store.toggleSet(exerciseID: row.id, setID: set.id))
        XCTAssertEqual(store.state.training.activeSession?.exercises.first?.sets.first?.reps, 0)
        XCTAssertEqual(store.state.training.activeSession?.exercises.first?.sets.first?.completed, false)

        let date = Date(timeIntervalSince1970: 1_800_000_000)
        var historical = LogbookState.empty
        historical.training.completedSessions = [
            completedSession(at: date, exerciseID: "invalid-reps", name: "Press", sets: [(100, 0)]),
            completedSession(at: date.addingTimeInterval(86_400), exerciseID: "invalid-reps", name: "Press", sets: [(90, 10)])
        ]
        try repository.save(historical)
        let history = LogbookStore(repository: repository)
        XCTAssertTrue(history.state.training.personalRecordEvents.isEmpty, "A zero-rep historical set is excluded, and the next valid workout establishes baseline")
    }

    func testRestTimerPauseExtensionResumeAndSkipUseAbsoluteTime() {
        let start = Date(timeIntervalSince1970: 10_000)
        var timer = WorkoutRestTimer()
        XCTAssertEqual(timer.remainingSeconds(at: start), 0)

        timer.start(at: start)
        XCTAssertEqual(timer.remainingSeconds(at: start), 90)
        XCTAssertEqual(timer.remainingSeconds(at: start.addingTimeInterval(20)), 70)
        timer.addFifteenSeconds(at: start.addingTimeInterval(20))
        XCTAssertEqual(timer.remainingSeconds(at: start.addingTimeInterval(20)), 85)
        XCTAssertEqual(timer.currentDurationSeconds, 105)

        timer.pause(at: start.addingTimeInterval(20))
        XCTAssertTrue(timer.isPaused)
        XCTAssertEqual(timer.remainingSeconds(at: start.addingTimeInterval(60)), 85)
        timer.addFifteenSeconds(at: start.addingTimeInterval(60))
        XCTAssertEqual(timer.remainingSeconds(at: start.addingTimeInterval(60)), 100)

        timer.resume(at: start.addingTimeInterval(120))
        XCTAssertFalse(timer.isPaused)
        XCTAssertEqual(timer.remainingSeconds(at: start.addingTimeInterval(120)), 100)
        timer.skip(at: start.addingTimeInterval(121))
        XCTAssertEqual(timer.remainingSeconds(at: start.addingTimeInterval(121)), 0)
        XCTAssertEqual(timer.remainingSeconds(at: start.addingTimeInterval(180)), 0)
    }

    func testSupersetRestBeginsOnlyAfterEveryExerciseCompletesTheRound() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        let group = UUID()
        var first = PlannedExercise(exerciseID: "test-a", name: "Press", muscle: "Chest", equipment: "Barbell", sets: [PlannedSet()])
        first.supersetID = group
        var second = PlannedExercise(exerciseID: "test-b", name: "Row", muscle: "Back", equipment: "Cable", sets: [PlannedSet()])
        second.supersetID = group
        let template = WorkoutTemplate(name: "A/B", exercises: [first, second])
        store.startWorkout(template)
        let active = try XCTUnwrap(store.state.training.activeSession)
        let press = try XCTUnwrap(active.exercises.first)
        let row = try XCTUnwrap(active.exercises.last)

        store.updateSet(exerciseID: press.id, setID: press.sets[0].id, weightKg: 30, reps: 10)
        XCTAssertTrue(store.toggleSet(exerciseID: press.id, setID: press.sets[0].id))
        XCTAssertNil(store.state.training.activeSession?.restTimer?.endsAt, "Do not rest between exercises within a superset round")

        store.updateSet(exerciseID: row.id, setID: row.sets[0].id, weightKg: 30, reps: 10)
        XCTAssertTrue(store.toggleSet(exerciseID: row.id, setID: row.sets[0].id))
        XCTAssertGreaterThan(try XCTUnwrap(store.state.training.activeSession?.restTimer?.endsAt), .now)
    }

    func testRestTimerUsesExerciseOverrideAndSurvivesRepositoryReopen() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        var planned = PlannedExercise(exerciseID: "timer-row", name: "Row", muscle: "Back", equipment: "Cable", sets: [PlannedSet()])
        planned.restSeconds = 45
        store.startWorkout(WorkoutTemplate(name: "Timer test", exercises: [planned]))

        let session = try XCTUnwrap(store.state.training.activeSession)
        let exercise = try XCTUnwrap(session.exercises.first)
        store.updateSet(exerciseID: exercise.id, setID: exercise.sets[0].id, weightKg: 40, reps: 8)
        XCTAssertTrue(store.toggleSet(exerciseID: exercise.id, setID: exercise.sets[0].id))

        let original = try XCTUnwrap(store.state.training.activeSession?.restTimer)
        XCTAssertEqual(original.baseDurationSeconds, 90)
        XCTAssertEqual(original.currentDurationSeconds, 45)
        let originalEnd = try XCTUnwrap(original.endsAt)
        let reopened = LogbookStore(repository: repository)
        let recovered = try XCTUnwrap(reopened.state.training.activeSession?.restTimer)
        let recoveredEnd = try XCTUnwrap(recovered.endsAt)
        XCTAssertLessThan(abs(recoveredEnd.timeIntervalSince(originalEnd)), 0.001)
        XCTAssertEqual(recovered.currentDurationSeconds, 45)
        XCTAssertGreaterThan(recovered.remainingSeconds(), 0)
    }

    func testOldActiveSessionPayloadDecodesWithoutRestTimerFields() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        let templateID = try XCTUnwrap(store.addTemplate(name: "Legacy"))
        let exercise = ExerciseDefinition(id: "legacy-row", name: "Row", group: "Back", equipment: "Cable")
        store.appendExercise(exercise, toTemplate: templateID)
        store.startWorkout(try XCTUnwrap(store.state.training.templates.first))

        let encoded = try JSONEncoder.logbook.encode(store.state)
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: encoded) as? [String: Any])
        var training = try XCTUnwrap(object["training"] as? [String: Any])
        var active = try XCTUnwrap(training["activeSession"] as? [String: Any])
        active.removeValue(forKey: "restTimer")
        if var exercises = active["exercises"] as? [[String: Any]] {
            exercises = exercises.map { row in
                var row = row
                row.removeValue(forKey: "restSeconds")
                return row
            }
            active["exercises"] = exercises
        }
        training["activeSession"] = active
        object["training"] = training
        let legacyPayload = try JSONSerialization.data(withJSONObject: object)

        let reopened = try JSONDecoder.logbook.decode(LogbookState.self, from: legacyPayload)
        XCTAssertNil(reopened.training.activeSession?.restTimer)
        XCTAssertNil(reopened.training.activeSession?.exercises.first?.restSeconds)
    }

    func testDatePersistenceKeepsSubsecondsAndReadsLegacyWholeSecondDates() throws {
        let preciseDate = Date(timeIntervalSince1970: 1_800_000_000.123)
        var state = LogbookState.empty
        state.lastModified = preciseDate

        let encoded = try JSONEncoder.logbook.encode(state)
        let encodedText = try XCTUnwrap(String(data: encoded, encoding: .utf8))
        XCTAssertTrue(encodedText.contains(".123"), "New state files retain fractional seconds for timer recovery")
        let roundTrip = try JSONDecoder.logbook.decode(LogbookState.self, from: encoded)
        XCTAssertLessThan(abs(roundTrip.lastModified.timeIntervalSince(preciseDate)), 0.001)

        var legacyObject = try XCTUnwrap(JSONSerialization.jsonObject(with: encoded) as? [String: Any])
        let legacyDate = Date(timeIntervalSince1970: 1_800_000_000)
        legacyObject["lastModified"] = "2027-01-15T08:00:00Z"
        let legacyData = try JSONSerialization.data(withJSONObject: legacyObject)
        let legacyRoundTrip = try JSONDecoder.logbook.decode(LogbookState.self, from: legacyData)
        XCTAssertLessThan(abs(legacyRoundTrip.lastModified.timeIntervalSince(legacyDate)), 0.001)
    }

    func testApprovedThemeAndWidgetInventoryCounts() {
        XCTAssertEqual(LogbookTheme.allCases.count, 39, "Keep legacy decoding and add exactly fourteen approved themes")
        XCTAssertEqual(LogbookTheme.selectable.count, 35, "Retire exactly four selectable themes; preserve all other selections")
        XCTAssertEqual(WidgetKind.allCases.filter { $0 != .weeklySummary }.count, 38, "Preserve the original widget inventory")
        XCTAssertEqual(WidgetKind.allCases.count, 39, "The user-approved Weekly Summary adds one widget kind")
        XCTAssertEqual(HomeState().theme, .defaultTheme)
        XCTAssertEqual(HomeState().pages.map(\.name), ["Daily", "Training", "Nutrition", "Progress"])
        XCTAssertEqual(LogbookTheme.defaultTheme.tokens.cardOpacity, 0.86, accuracy: 0.001)
        XCTAssertEqual(LogbookTheme.premiumGlass.tokens.cardOpacity, 0.78, accuracy: 0.001)
    }

    func testThemeTypographySurvivesSectionPaletteCaching() {
        XCTAssertEqual(LogbookTheme.cybernetic.palette.typography, .technical)
        XCTAssertEqual(LogbookTheme.imperial.palette.typography, .editorial)
        XCTAssertEqual(LogbookTheme.aurora.palette.typography, .rounded)
        XCTAssertEqual(LogbookTheme.holographic.palette.typography, .modern)
        for theme in LogbookTheme.allCases {
            let base = theme.palette
            for section in LogbookSection.allCases {
                XCTAssertEqual(base.accented(for: section).typography, base.typography)
                XCTAssertEqual(base.accented(for: section).wallpaperText, base.wallpaperText)
                XCTAssertEqual(base.accented(for: section).wallpaperFooterText, base.wallpaperFooterText)
                XCTAssertEqual(base.accented(for: section).materialSurface, base.materialSurface)
                XCTAssertEqual(base.accented(for: section).cardOpacity, base.cardOpacity)
            }
        }
    }

    func testCinematicThemesAreAdditiveAndPersistWithoutChangingRecords() throws {
        let themes: [LogbookTheme] = [.eventHorizon, .imperial, .aurora, .holographic, .glacier, .cybernetic, .apex, .obsidianFlame]
        XCTAssertEqual(Set(themes.map(\.rawValue)), Set(["event-horizon", "imperial", "aurora", "holographic", "glacier", "cybernetic", "apex", "obsidian-flame"]))
        XCTAssertFalse(LogbookTheme.allCases.contains { ["sakura", "monaco"].contains($0.rawValue) })
        var state = LogbookState.empty
        let pages = state.home.pages
        for theme in themes {
            state.home.theme = theme
            let restored = try JSONDecoder.logbook.decode(LogbookState.self, from: JSONEncoder.logbook.encode(state))
            XCTAssertEqual(restored.home.theme, theme)
            XCTAssertEqual(restored.home.pages, pages)
            XCTAssertTrue(restored.nutrition.logs.isEmpty)
            XCTAssertTrue(theme.palette.surfaceTreatment.isCinematic)
            XCTAssertEqual(theme.tokens.backgroundAsset, theme.rawValue)
            let palette = theme.palette
            let macroColours = [LogbookSection.food, .training, .achievements].map { palette.graphicHex($0) }
            XCTAssertEqual(Set(macroColours).count, 3, "The three macro graphics must remain distinct in every cinematic theme")
            for surface in palette.protectedSurfaces {
                for section in LogbookSection.allCases {
                    XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(palette.graphicHex(section), surface), 3, "Readable graphics in \(theme.title)")
                    XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(palette.semanticHex(section), surface), 4.5, "Text contrast is preserved in \(theme.title)")
                }
                XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(palette.completionGraphicHex, surface), 3)
            }
            let green = PaletteContrast.channels(palette.completionGraphicHex)
            XCTAssertGreaterThan(green[1], max(green[0], green[2]), "Completion remains green, not a neutral or another category colour")
        }
        XCTAssertEqual(try JSONDecoder.logbook.decode(LogbookTheme.self, from: Data("\"default\"".utf8)), .defaultTheme)
    }

    func testDailyDefaultUsesApprovedWidgetSizesAndPositions() throws {
        let widgets = try XCTUnwrap(HomeState.defaultPages.first?.widgets.sorted {
            $0.row == $1.row ? $0.column < $1.column : $0.row < $1.row
        })
        XCTAssertEqual(widgets.map(\.kind), [.calories, .nextWorkout, .trainingStreak, .vitals])
        XCTAssertEqual(widgets.map(\.size), [.large, .medium, .small, .small])
        XCTAssertEqual(widgets.map { [$0.row, $0.column] }, [[0, 0], [2, 0], [3, 0], [3, 1]])
        XCTAssertEqual(widgets[0].variant, "Calories & Macros Remaining")
        XCTAssertEqual(widgets[2].variant, "Habits Streak")
        XCTAssertEqual(widgets[3].variant, "Daily Check-in")
    }

    func testMigrationUpdatesOnlyUntouchedPreviousDailyDefault() throws {
        let repository = temporaryRepository()
        var legacy = LogbookState.empty
        legacy.home.pages[0] = previousDailyPage(id: legacy.home.pages[0].id)
        legacy.home.pages[2].name = "My Food Page"
        legacy.home.theme = .oceanBreeze
        try repository.save(legacy)

        let migrated = LogbookStore(repository: repository).state
        let daily = try XCTUnwrap(migrated.home.pages.first)
        XCTAssertEqual(daily.name, "Daily")
        XCTAssertEqual(daily.widgets.map(\.size), [.large, .medium, .small, .small])
        XCTAssertEqual(daily.widgets.map { [$0.row, $0.column] }, [[0, 0], [2, 0], [3, 0], [3, 1]])
        XCTAssertEqual(migrated.home.theme, .oceanBreeze)
        XCTAssertEqual(migrated.home.pages[1], legacy.home.pages[1])
        XCTAssertEqual(migrated.home.pages[2], legacy.home.pages[2])
        XCTAssertEqual(migrated.home.pages[3], legacy.home.pages[3])
        XCTAssertEqual(migrated.home.pages[0].id, legacy.home.pages[0].id)
        XCTAssertEqual(migrated.home.pages[0].widgets.map(\.id), legacy.home.pages[0].widgets.map(\.id))
    }

    func testMigrationDoesNotOverwriteCustomizedDailyLayout() throws {
        let repository = temporaryRepository()
        var legacy = LogbookState.empty
        legacy.home.pages[0] = previousDailyPage(id: legacy.home.pages[0].id)
        legacy.home.pages[0].widgets[3].row = 3
        try repository.save(legacy)

        let loaded = LogbookStore(repository: repository).state
        XCTAssertEqual(loaded.home.pages, legacy.home.pages)
    }

    func testMigrationRelabelsOnlyUntouchedNamedCaloriesWidgetAndKeepsItsIdentity() throws {
        let repository = temporaryRepository()
        var legacy = LogbookState.empty
        legacy.home.pages[0] = previousNamedDailyPage(id: legacy.home.pages[0].id)
        try repository.save(legacy)

        let loaded = LogbookStore(repository: repository).state
        let daily = try XCTUnwrap(loaded.home.pages.first)
        XCTAssertEqual(daily.widgets.first(where: { $0.kind == .calories })?.variant, "Calories & Macros Remaining")
        XCTAssertEqual(daily.widgets.map(\.id), legacy.home.pages[0].widgets.map(\.id))
    }

    func testActivityHeatmapBalancesCategoriesAndExcludesUnscheduledSupplements() throws {
        let day = "2026-11-09"
        let date = try XCTUnwrap(LocalDay.formatter.date(from: day))
        var state = LogbookState.empty
        let supplement = Supplement(name: "Vitamin D")
        state.checkins.supplements = [supplement]
        XCTAssertEqual(ActivityHeatmapMetrics.score(state: state, on: day), 0, accuracy: 0.0001)

        let session = completedSession(at: date.addingTimeInterval(12 * 60 * 60), exerciseID: "bench", name: "Bench", sets: [(80, 8)])
        state.training.completedSessions = [session]
        state.nutrition.logs = [
            FoodLog(foodID: "oats", foodName: "Oats", mealID: UUID(), mealName: "Breakfast",
                    date: day, quantity: 100, unit: "g", calories: 380, protein: 13,
                    carbohydrates: 68, fat: 7, confirmedAt: date)
        ]
        state.checkins.sleep = [SleepLog(wakeDate: day, bedtime: date.addingTimeInterval(-8 * 3600), wakeTime: date)]
        state.checkins.weights = [WeightLog(date: day, kilograms: 80)]
        XCTAssertEqual(ActivityHeatmapMetrics.score(state: state, on: day), 0.8, accuracy: 0.0001)

        state.checkins.doses = [SupplementDose(supplementID: supplement.id, supplementName: supplement.name, date: day, taken: true, explicitlyMarked: true)]
        XCTAssertEqual(ActivityHeatmapMetrics.score(state: state, on: day), 1, accuracy: 0.0001)
        state.checkins.doses[0].deletedAt = .now
        XCTAssertEqual(ActivityHeatmapMetrics.score(state: state, on: day), 0.8, accuracy: 0.0001)

        let weekday = Calendar.current.component(.weekday, from: date)
        state.checkins.supplements[0].schedule = "selected weekdays"
        state.checkins.supplements[0].weekdays = [weekday == 1 ? 2 : 1]
        XCTAssertEqual(ActivityHeatmapMetrics.score(state: state, on: day), 1, accuracy: 0.0001,
                       "A day without a scheduled supplement uses four eligible categories, not a five-category denominator")
    }

    func testDailyHabitDenominatorTreatsNoDueSupplementsAsNeutral() {
        var state = LogbookState.empty
        let today = Calendar.current.startOfDay(for: .now)
        let day = LocalDay.string(today)
        let sleepEnd = today.addingTimeInterval(8 * 60 * 60)
        state.checkins.sleep = [SleepLog(wakeDate: day, bedtime: today, wakeTime: sleepEnd)]
        state.checkins.weights = [WeightLog(date: day, kilograms: 80)]
        let weekday = Calendar.current.component(.weekday, from: today)
        state.checkins.supplements = [Supplement(name: "Weekday-only", schedule: "weekdays", weekdays: [weekday == 1 ? 2 : 1])]

        let metrics = DailyHomeMetrics(state: state, date: today)
        XCTAssertEqual(metrics.eligibleCount, 2)
        XCTAssertEqual(metrics.completedCount, 2)
        XCTAssertTrue(metrics.supplementsComplete)
        XCTAssertTrue(metrics.isPerfectDay)
    }

    func testDailyHabitCompletionRequiresEveryDueSupplementAndKeepsYesterdayStreak() {
        var state = LogbookState.empty
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let supplement = Supplement(name: "Daily", schedule: "daily")
        state.checkins.supplements = [supplement]
        for offset in 1...3 {
            guard let dayDate = calendar.date(byAdding: .day, value: -offset, to: today),
                  let bedtime = calendar.date(byAdding: .hour, value: -8, to: dayDate),
                  let wake = calendar.date(byAdding: .hour, value: 8, to: dayDate) else { continue }
            let key = LocalDay.string(dayDate)
            state.checkins.sleep.append(SleepLog(wakeDate: key, bedtime: bedtime, wakeTime: wake))
            state.checkins.weights.append(WeightLog(date: key, kilograms: 80))
            state.checkins.doses.append(SupplementDose(supplementID: supplement.id, supplementName: supplement.name, date: key, taken: true, explicitlyMarked: true))
        }
        let todayKey = LocalDay.string(today)
        state.checkins.sleep.append(SleepLog(wakeDate: todayKey, bedtime: today, wakeTime: today.addingTimeInterval(8 * 60 * 60)))
        state.checkins.weights.append(WeightLog(date: todayKey, kilograms: 80))

        let metrics = DailyHomeMetrics(state: state, date: today)
        XCTAssertEqual(metrics.eligibleCount, 3)
        XCTAssertEqual(metrics.completedCount, 2)
        XCTAssertFalse(metrics.supplementsComplete)
        XCTAssertFalse(metrics.isPerfectDay)
        XCTAssertEqual(metrics.perfectDayStreak, 3, "An incomplete current day keeps the preceding consecutive perfect-day streak visible")
    }

    func testSleepMainWakeDateNapOverrideQualityAndRecoveryPersist() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        var calendar = Calendar.current
        calendar.timeZone = .current
        let wake = calendar.date(from: DateComponents(year: 2026, month: 11, day: 10, hour: 6, minute: 30))!
        let bedtime = calendar.date(byAdding: .hour, value: -8, to: wake)!
        XCTAssertTrue(store.addSleep(bedtime: bedtime, wakeTime: wake, manualMinutes: 465, qualityRating: 4))
        XCTAssertFalse(store.addSleep(bedtime: bedtime, wakeTime: wake.addingTimeInterval(60), qualityRating: 6), "Quality must be within 1–5 and a day has one main sleep")

        let napStart = calendar.date(from: DateComponents(year: 2026, month: 11, day: 10, hour: 13))!
        let napEnd = napStart.addingTimeInterval(45 * 60)
        XCTAssertTrue(store.addSleep(bedtime: napStart, wakeTime: napEnd, isNap: true, qualityRating: 3), "Naps are separate records and may share a wake date")
        let key = LocalDay.string(wake)
        XCTAssertEqual(store.state.checkins.sleep.filter { $0.wakeDate == key && !$0.isNap }.first?.durationMinutes, 465)
        XCTAssertEqual(store.state.checkins.sleep.filter { $0.wakeDate == key && $0.isNap }.count, 1)

        var state = store.state
        let metrics = DailyHomeMetrics(state: state, date: wake)
        XCTAssertNotNil(metrics.sleep, "A valid main overnight session satisfies the Sleep check-in")
        XCTAssertEqual(state.checkins.sleep.filter { $0.wakeDate == key }.reduce(0) { $0 + $1.durationMinutes }, 510, "Naps add to daily sleep totals separately")

        let main = try XCTUnwrap(state.checkins.sleep.first { $0.wakeDate == key && !$0.isNap })
        store.deleteSleep(main.id)
        XCTAssertNil(DailyHomeMetrics(state: store.state, date: wake).sleep, "Deleted sleep no longer completes Habits")
        XCTAssertTrue(store.restoreDeletedSleep(main.id))
        let reopened = LogbookStore(repository: repository)
        XCTAssertEqual(reopened.state.checkins.sleep.filter { $0.wakeDate == key }.count, 2)
        XCTAssertEqual(reopened.state.checkins.sleep.first { $0.id == main.id }?.qualityRating, 4)
    }

    func testWeightHistoricalUnitsComparisonAndThirtyDayRecovery() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        let day = Calendar.current.date(byAdding: .day, value: -2, to: .now)!
        XCTAssertTrue(store.addWeight(220, unit: "lb", date: day))
        XCTAssertFalse(store.addWeight(100, unit: "kg", date: day), "A date allows one official measurement")
        var record = try XCTUnwrap(store.state.checkins.weights.first)
        XCTAssertEqual(record.kilograms, 220 / 2.2046226218, accuracy: 0.0001)
        XCTAssertTrue(store.updateWeight(record.id, value: 100, unit: "kg", date: day))
        record = try XCTUnwrap(store.state.checkins.weights.first)
        XCTAssertEqual(record.kilograms, 100, accuracy: 0.0001)
        store.deleteWeight(record.id)
        XCTAssertTrue(store.recentlyDeletedCheckIns().weights.contains { $0.id == record.id })
        XCTAssertTrue(store.restoreDeletedWeight(record.id))
        let reopened = LogbookStore(repository: repository)
        XCTAssertEqual(try XCTUnwrap(reopened.state.checkins.weights.first).kilograms, 100, accuracy: 0.0001)
        store.deleteWeight(record.id, at: .now.addingTimeInterval(-31 * 24 * 60 * 60))
        XCTAssertFalse(store.restoreDeletedWeight(record.id), "Expired check-ins cannot be restored")
        store.purgeExpiredCheckIns()
        XCTAssertFalse(store.state.checkins.weights.contains { $0.id == record.id })
    }

    func testSupplementWeekdayEligibilityHistoricalDoseUndoAndNoDueNeutral() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        let day = Calendar.current.startOfDay(for: .now)
        let weekday = Calendar.current.component(.weekday, from: day)
        let otherWeekday = weekday == 7 ? 1 : weekday + 1
        store.addSupplement(name: "Weekday", doseDescription: "1 capsule", schedule: "weekdays", weekdays: [weekday])
        store.addSupplement(name: "Other day", doseDescription: nil, schedule: "weekdays", weekdays: [otherWeekday])
        let eligible = try XCTUnwrap(store.state.checkins.supplements.first { $0.name == "Weekday" })
        let notDue = try XCTUnwrap(store.state.checkins.supplements.first { $0.name == "Other day" })
        XCTAssertEqual(eligible.doseDescription, "1 capsule")
        XCTAssertEqual(DailyHomeMetrics(state: store.state, date: day).dueSupplements.map(\.id), [eligible.id])
        store.markSupplement(notDue, taken: true, on: day)
        XCTAssertEqual(DailyHomeMetrics(state: store.state, date: day).takenSupplementCount, 0, "A dose cannot be marked on a non-scheduled day")
        store.markSupplement(eligible, taken: true, on: day)
        XCTAssertEqual(DailyHomeMetrics(state: store.state, date: day).takenSupplementCount, 1)
        store.markSupplement(eligible, taken: false, on: day)
        XCTAssertEqual(DailyHomeMetrics(state: store.state, date: day).takenSupplementCount, 0)
        store.updateSupplement(Supplement(id: notDue.id, name: notDue.name, schedule: "weekdays", weekdays: [weekday], doseDescription: "2 tablets"))
        XCTAssertEqual(DailyHomeMetrics(state: store.state, date: day).dueSupplements.count, 2)
        let reopened = LogbookStore(repository: repository)
        XCTAssertEqual(reopened.state.checkins.supplements.first { $0.id == notDue.id }?.doseDescription, "2 tablets")
    }

    func testExpiredCheckInsArePurgedOnRepositoryReopen() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        XCTAssertTrue(store.addWeight(80, unit: "kg"))
        let weight = try XCTUnwrap(store.state.checkins.weights.first)
        store.deleteWeight(weight.id, at: .now.addingTimeInterval(-31 * 24 * 60 * 60))

        let reopened = LogbookStore(repository: repository)
        XCTAssertFalse(reopened.state.checkins.weights.contains { $0.id == weight.id }, "Expired deleted check-ins are purged during launch migration")
    }

    func testSupplementDoseHistorySoftDeleteRestoreAndExpiryPersist() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        let day = Calendar.current.startOfDay(for: .now)
        store.addSupplement(name: "QA Dose History", doseDescription: nil, schedule: "daily", weekdays: [])
        let supplement = try XCTUnwrap(store.state.checkins.supplements.first)
        store.markSupplement(supplement, taken: true, on: day)
        let dose = try XCTUnwrap(store.state.checkins.doses.first { $0.supplementID == supplement.id })
        XCTAssertEqual(DailyHomeMetrics(state: store.state, date: day).takenSupplementCount, 1)

        store.deleteSupplementDose(dose.id)
        XCTAssertEqual(DailyHomeMetrics(state: store.state, date: day).takenSupplementCount, 0, "Deleted doses immediately stop counting toward completion")
        XCTAssertEqual(store.recentlyDeletedCheckIns().doses.map(\.id), [dose.id])
        XCTAssertTrue(store.restoreDeletedSupplementDose(dose.id, at: .now.addingTimeInterval(29 * 24 * 60 * 60)))
        XCTAssertEqual(DailyHomeMetrics(state: store.state, date: day).takenSupplementCount, 1, "Restoration recalculates the completion metrics")
        store.deleteSupplementDose(dose.id, at: .now.addingTimeInterval(-31 * 24 * 60 * 60))
        let reopened = LogbookStore(repository: repository)
        XCTAssertFalse(reopened.state.checkins.doses.contains { $0.id == dose.id }, "Expired deleted doses are purged on repository reopen")
    }

    func testPermanentCheckInDeletionOnlyRemovesDeletedRecordsAndTheirSupplementDoses() throws {
        let repository = temporaryRepository()
        let store = LogbookStore(repository: repository)
        let wake = Date.now
        let bedtime = wake.addingTimeInterval(-8 * 60 * 60)
        XCTAssertTrue(store.addSleep(bedtime: bedtime, wakeTime: wake))
        XCTAssertTrue(store.addWeight(80, unit: "kg"))
        store.addSupplement(name: "QA Permanent Delete")
        let sleep = try XCTUnwrap(store.state.checkins.sleep.first)
        let weight = try XCTUnwrap(store.state.checkins.weights.first)
        let supplement = try XCTUnwrap(store.state.checkins.supplements.first { $0.name == "QA Permanent Delete" })
        store.markSupplement(supplement, taken: true, on: wake)
        XCTAssertTrue(store.state.checkins.doses.contains { $0.supplementID == supplement.id && $0.taken })

        store.permanentlyDeleteSleep(sleep.id)
        store.permanentlyDeleteWeight(weight.id)
        store.permanentlyDeleteSupplement(supplement.id)
        XCTAssertTrue(store.state.checkins.sleep.contains { $0.id == sleep.id }, "Permanent deletion cannot bypass the Recently Deleted step")
        XCTAssertTrue(store.state.checkins.weights.contains { $0.id == weight.id })
        XCTAssertTrue(store.state.checkins.supplements.contains { $0.id == supplement.id })

        store.deleteSleep(sleep.id)
        store.deleteWeight(weight.id)
        store.deleteSupplement(supplement.id)
        store.permanentlyDeleteSleep(sleep.id)
        store.permanentlyDeleteWeight(weight.id)
        store.permanentlyDeleteSupplement(supplement.id)

        XCTAssertFalse(store.state.checkins.sleep.contains { $0.id == sleep.id })
        XCTAssertFalse(store.state.checkins.weights.contains { $0.id == weight.id })
        XCTAssertFalse(store.state.checkins.supplements.contains { $0.id == supplement.id })
        XCTAssertFalse(store.state.checkins.doses.contains { $0.supplementID == supplement.id }, "Permanently deleting a supplement also removes its dependent dose history")

        let reopened = LogbookStore(repository: repository)
        XCTAssertFalse(reopened.state.checkins.sleep.contains { $0.id == sleep.id })
        XCTAssertFalse(reopened.state.checkins.weights.contains { $0.id == weight.id })
        XCTAssertFalse(reopened.state.checkins.supplements.contains { $0.id == supplement.id })
    }

    func testLegacySleepAndWeightRecordsDecodeWithNewOptionalFields() throws {
        let legacySleep = Data(#"{"wakeDate":"2026-11-09","bedtime":0,"wakeTime":28800,"manualMinutes":null}"#.utf8)
        let sleep = try JSONDecoder().decode(SleepLog.self, from: legacySleep)
        XCTAssertFalse(sleep.isNap)
        XCTAssertNil(sleep.qualityRating)
        XCTAssertNil(sleep.deletedAt)
        let legacyWeight = Data(#"{"date":"2026-11-09","kilograms":80}"#.utf8)
        let weight = try JSONDecoder().decode(WeightLog.self, from: legacyWeight)
        XCTAssertNil(weight.deletedAt)
        XCTAssertEqual(weight.kilograms, 80)

        let legacySupplement = Data(#"{"name":"Vitamin D"}"#.utf8)
        let supplement = try JSONDecoder().decode(Supplement.self, from: legacySupplement)
        XCTAssertEqual(supplement.schedule, "daily")
        XCTAssertTrue(supplement.weekdays.isEmpty)
        XCTAssertNil(supplement.doseDescription)

        let legacyDose = Data(#"{"supplementID":"00000000-0000-0000-0000-000000000001","supplementName":"Vitamin D","date":"2026-11-09","taken":true}"#.utf8)
        let dose = try JSONDecoder().decode(SupplementDose.self, from: legacyDose)
        XCTAssertTrue(dose.taken)
        XCTAssertTrue(dose.explicitlyMarked, "A legacy taken dose remains a real recorded completion")
        XCTAssertNil(dose.deletedAt)
    }

    /// Rotation tests complete a real configured exercise; an empty plan is no
    /// longer a valid stand-in for a completed workout.
    private func completeEverySet(in store: LogbookStore) throws {
        let session = try XCTUnwrap(store.state.training.activeSession)
        XCTAssertFalse(session.exercises.isEmpty)
        for exercise in session.exercises {
            for set in exercise.sets {
                store.updateSet(exerciseID: exercise.id, setID: set.id, weightKg: 20, reps: 8)
                XCTAssertTrue(store.toggleSet(exerciseID: exercise.id, setID: set.id))
            }
        }
    }

    private func temporaryRepository() -> LogbookRepository {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("LogbookTests-\(UUID().uuidString)", isDirectory: true)
        return LogbookRepository(url: directory.appendingPathComponent("state.json"))
    }

    private func completedSession(at finishedAt: Date, exerciseID: String, name: String, sets performances: [(Double, Int)]) -> WorkoutSession {
        let exercise = WorkoutExercise(
            exerciseID: exerciseID,
            name: name,
            muscle: "Test",
            equipment: "Barbell",
            sets: performances.map { WorkoutSet(weightKg: $0.0, reps: $0.1, completed: true) },
            supersetID: nil
        )
        return WorkoutSession(
            templateName: name,
            templateVersion: 1,
            localDate: LocalDay.string(finishedAt),
            startedAt: finishedAt.addingTimeInterval(-3_600),
            finishedAt: finishedAt,
            exercises: [exercise]
        )
    }

    private func previousDailyPage(id: UUID) -> HomePage {
        HomePage(id: id, name: "Daily", widgets: [
            HomeWidget(kind: .calories, size: .medium, row: 0, column: 0),
            HomeWidget(kind: .nextWorkout, size: .medium, row: 1, column: 0),
            HomeWidget(kind: .trainingStreak, size: .small, row: 2, column: 0, variant: "Habits Streak"),
            HomeWidget(kind: .vitals, size: .small, row: 2, column: 1, variant: "Daily Check-in")
        ])
    }

    private func previousNamedDailyPage(id: UUID) -> HomePage {
        HomePage(id: id, name: "Daily", widgets: [
            HomeWidget(kind: .calories, size: .large, row: 0, column: 0, variant: "Calories & Protein Remaining"),
            HomeWidget(kind: .nextWorkout, size: .medium, row: 2, column: 0),
            HomeWidget(kind: .trainingStreak, size: .small, row: 3, column: 0, variant: "Habits Streak"),
            HomeWidget(kind: .vitals, size: .small, row: 3, column: 1, variant: "Daily Check-in")
        ])
    }
}
