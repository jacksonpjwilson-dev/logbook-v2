import XCTest
@testable import Logbook

@MainActor
final class PersonalizationAndCycleTests: XCTestCase {
    func testSelectingNextWorkoutPersistsWithoutStartingOrReordering() throws {
        try withStore { store, repository in
            let ids = try ["Synthetic A", "Synthetic B", "Synthetic C"].map { try XCTUnwrap(store.addTemplate(name: $0)) }
            let order = store.state.training.activeProgram?.templateIDs
            XCTAssertTrue(store.setNextWorkout(ids[1]))
            XCTAssertEqual(store.state.training.scheduledTemplate?.id, ids[1])
            XCTAssertEqual(store.state.training.activeProgram?.templateIDs, order)
            XCTAssertNil(store.state.training.activeSession)
            XCTAssertTrue(store.state.training.completedSessions.isEmpty)
            XCTAssertTrue(store.state.training.personalRecordEvents.isEmpty)
            XCTAssertEqual(LogbookStore(repository: repository).state.training.scheduledTemplate?.id, ids[1])
            let readyID = try XCTUnwrap(store.state.training.scheduledTemplate?.id)
            store.appendExercise(try XCTUnwrap(store.state.training.exercises.first), toTemplate: readyID)
            store.startWorkout(try XCTUnwrap(store.state.training.scheduledTemplate))
            XCTAssertEqual(store.finishWorkout(confirmIncomplete: true), -1)
            XCTAssertEqual(store.state.training.scheduledTemplate?.id, ids[2])
        }
    }

    func testManualFutureSelectionSurvivesFinishingAnExistingSession() throws {
        try withStore { store, _ in
            let ids = try ["Synthetic A", "Synthetic B", "Synthetic C"].map { try XCTUnwrap(store.addTemplate(name: $0)) }
            let readyID = try XCTUnwrap(store.state.training.scheduledTemplate?.id)
            store.appendExercise(try XCTUnwrap(store.state.training.exercises.first), toTemplate: readyID)
            store.startWorkout(try XCTUnwrap(store.state.training.scheduledTemplate))
            let sessionID = store.state.training.activeSession?.id
            XCTAssertTrue(store.setNextWorkout(ids[2]))
            XCTAssertEqual(store.state.training.activeSession?.id, sessionID)
            XCTAssertEqual(store.finishWorkout(confirmIncomplete: true), -1)
            XCTAssertEqual(store.state.training.scheduledTemplate?.id, ids[2], "Completion must not overwrite a later explicit selection")
            XCTAssertFalse(store.setNextWorkout(UUID()))
            store.deleteTemplate(ids[2])
            XCTAssertFalse(store.setNextWorkout(ids[2]))
            XCTAssertNotNil(store.state.training.scheduledTemplate)
        }
    }

    func testSelectionsAreScopedToTheActiveProgram() throws {
        try withStore { store, _ in
            let firstProgram = try XCTUnwrap(store.state.training.activeProgram?.id)
            let first = try XCTUnwrap(store.addTemplate(name: "Synthetic first"))
            let secondProgram = try XCTUnwrap(store.addProgram(name: "Synthetic second"))
            let second = try XCTUnwrap(store.addTemplate(name: "Synthetic second workout"))
            XCTAssertFalse(store.setNextWorkout(first, programID: firstProgram))
            XCTAssertEqual(store.state.training.scheduledTemplate?.id, second)
            store.setActiveProgram(firstProgram)
            XCTAssertFalse(store.setNextWorkout(second, programID: secondProgram))
            XCTAssertEqual(store.state.training.scheduledTemplate?.id, first)
        }
    }

    func testPersonalizedTitleHandlesNamesAndPreservesCompletion() throws {
        try withStore { store, repository in
            var progress = SetupProgress.existing(store.state)
            progress.completed = true
            store.saveSetupProgress(progress)
            for (name, expected) in [("  Ada   Lovelace ", "Ada's Logbook"), ("Alexandrianna-Verylongname", "Alexandrianna-Verylongname's Logbook"), ("", "Logbook"), ("   ", "Logbook"), ("123", "Logbook")] {
                store.updateProfileName(name)
                XCTAssertEqual(store.state.dashboardTitle, expected)
                XCTAssertTrue(store.state.setup?.completed == true)
                XCTAssertEqual(LogbookStore(repository: repository).state.dashboardTitle, expected)
            }
        }
    }

    func testRevisitingSetupUsesCurrentPreferencesAndDoesNotReplayCreation() throws {
        try withStore { store, _ in
            var progress = SetupProgress()
            progress.name = "Synthetic athlete"
            progress.workoutName = "Synthetic old name"
            store.completeSetup(progress)
            let workout = try XCTUnwrap(store.state.training.templates.first)
            store.renameTemplate(workout.id, name: "Synthetic renamed")
            store.setNutritionTargets(calories: 2300, protein: 160, carbohydrates: 260, fat: 75)
            let revisiting = SetupProgress.revisiting(store.state)
            XCTAssertTrue(revisiting.completed)
            XCTAssertEqual(Double(revisiting.calories), 2300)
            XCTAssertEqual(revisiting.name, "Synthetic athlete")
            XCTAssertTrue(revisiting.workoutName.isEmpty)
            XCTAssertNil(revisiting.nextWorkoutID)
            store.completeSetup(revisiting)
            XCTAssertEqual(store.state.training.templates.map(\.id), [workout.id])
        }
    }

    func testOlderSavedSetupDecodesWithoutCycleSelectionFields() throws {
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(SetupProgress())) as? [String: Any])
        object.removeValue(forKey: "nextWorkoutID")
        object.removeValue(forKey: "nextWorkoutProgramID")
        let decoded = try JSONDecoder().decode(SetupProgress.self, from: JSONSerialization.data(withJSONObject: object))
        XCTAssertNil(decoded.nextWorkoutID)
        XCTAssertNil(decoded.nextWorkoutProgramID)
    }

    func testSetupCycleSelectionIsAppliedOnceAndRejectsStaleProgram() throws {
        try withStore { store, _ in
            let a = try XCTUnwrap(store.addTemplate(name: "Synthetic A"))
            let b = try XCTUnwrap(store.addTemplate(name: "Synthetic B"))
            var draft = SetupProgress.existing(store.state)
            draft.nextWorkoutID = b; draft.nextWorkoutProgramID = store.state.training.activeProgram?.id
            store.completeSetup(draft)
            XCTAssertEqual(store.state.training.scheduledTemplate?.id, b)
            XCTAssertNil(store.state.setup?.nextWorkoutID)
            XCTAssertTrue(store.state.training.completedSessions.isEmpty)
            XCTAssertTrue(store.setNextWorkout(a))
            store.completeSetup(SetupProgress.revisiting(store.state))
            XCTAssertEqual(store.state.training.scheduledTemplate?.id, a)
            draft.nextWorkoutProgramID = UUID()
            store.completeSetup(draft)
            XCTAssertEqual(store.state.training.scheduledTemplate?.id, a)
        }
    }

    func testReflowPreservesEveryWidgetAndRejectsImpossibleResize() throws {
        let a = HomeWidget(kind: .water, size: .small, row: 0, column: 0)
        let b = HomeWidget(kind: .weight, size: .small, row: 0, column: 1)
        let c = HomeWidget(kind: .nextWorkout, size: .medium, row: 1, column: 0)
        var moved = a; moved.row = 1
        let packed = try XCTUnwrap(LogbookStore.reflowHomeWidgets([b, c], fixing: moved))
        XCTAssertEqual(Set(packed.map(\.id)), Set([a.id, b.id, c.id]))
        XCTAssertEqual(packed.first?.row, 1)
        var occupied = Set<String>()
        for item in packed {
            for row in item.row..<(item.row + item.size.rows) {
                for column in item.column..<(item.column + (item.size == .small ? 1 : 2)) {
                    XCTAssertTrue(occupied.insert("\(row):\(column)").inserted)
                }
            }
        }
        var large = a; large.size = .large
        let full = [HomeWidget(kind: .graph, size: .large, row: 2, column: 0), b, c]
        XCTAssertNil(LogbookStore.reflowHomeWidgets(full, fixing: large))
    }

    func testGalleryPlacementPreservesVariantsAndUndoNeverChangesRecords() throws {
        try withStore { store, repository in
            let page = try XCTUnwrap(store.state.home.pages.first)
            let before = page.widgets
            XCTAssertFalse(store.addHomeWidget(.water, size: .small, pageID: page.id))
            XCTAssertEqual(store.state.home.pages.first?.widgets, before)
            let large = try XCTUnwrap(page.widgets.first)
            store.removeHomeWidget(large.id, pageID: page.id)
            XCTAssertTrue(store.addHomeWidget(.calories, size: .large, pageID: page.id, variant: "Nutrition Today"))
            let inserted = try XCTUnwrap(store.state.home.pages.first?.widgets.last)
            XCTAssertEqual(inserted.variant, "Nutrition Today")
            XCTAssertEqual(inserted.row, 0)
            XCTAssertEqual(inserted.column, 0)
            XCTAssertEqual(LogbookStore(repository: repository).state.home.pages.first?.widgets.last?.variant, "Nutrition Today")
            store.undoHomeLayout()
            XCTAssertEqual(store.state.home.pages.first?.widgets.count, before.count - 1)
            XCTAssertTrue(store.state.nutrition.logs.isEmpty)
            XCTAssertTrue(store.state.training.completedSessions.isEmpty)
        }
    }

    func testInterruptedSettingsSetupResumesPendingTargetsWithoutApplyingThem() throws {
        try withStore { store, repository in
            store.completeSetup(SetupProgress())
            store.setNutritionTargets(calories: 2300, protein: 160, carbohydrates: 260, fat: 75)
            var draft = SetupProgress.revisiting(store.state)
            draft.step = 3
            draft.calories = "2100"
            draft.workoutName = "Synthetic new draft"
            store.saveSetupProgress(draft)
            let reopened = LogbookStore(repository: repository)
            let resumed = SetupProgress.revisiting(reopened.state)
            XCTAssertEqual(resumed.step, 3)
            XCTAssertEqual(resumed.calories, "2100")
            XCTAssertEqual(resumed.workoutName, "Synthetic new draft")
            XCTAssertTrue(resumed.completed, "Existing users retain their completed onboarding status")
            XCTAssertEqual(reopened.state.nutritionTargets(on: LocalDay.string()).calories, 2300)
            XCTAssertFalse(reopened.state.training.templates.contains { $0.name == "Synthetic new draft" })
        }
    }

    private func withStore(_ body: (LogbookStore, LogbookRepository) throws -> Void) throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let repository = LogbookRepository(url: directory.appendingPathComponent("state.json"))
        try body(LogbookStore(repository: repository), repository)
    }
}
