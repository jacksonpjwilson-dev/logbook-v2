import XCTest
@testable import Logbook

final class DashboardPolishTests: XCTestCase {
    func testVisualizationDecodesLegacyWidgetsAndPreservesCustomization() throws {
        // Optional presentation preferences must decode old backups unchanged.
        let widget = HomeWidget(kind: .calories, size: .large, row: 0, column: 0)
        let bytes = try JSONEncoder().encode(widget)
        var object = try XCTUnwrap(JSONSerialization.jsonObject(with: bytes) as? [String: Any]); object.removeValue(forKey: "nutritionVisualization")
        var decoded = try JSONDecoder().decode(HomeWidget.self, from: JSONSerialization.data(withJSONObject: object))
        XCTAssertNil(decoded.nutritionVisualization)
        decoded.nutritionVisualization = .macroRings
        let restored = try JSONDecoder().decode(HomeWidget.self, from: JSONEncoder().encode(decoded))
        XCTAssertEqual(restored.id, widget.id); XCTAssertEqual(restored.size, .large)
        XCTAssertEqual(restored.nutritionVisualization, .macroRings)
    }
    func testPageTitleIntroductionKeepsIDsOrderAndCustomNames() {
        var home = HomeState(); home.pages[2].name = "Food"; home.pages[3].name = "Progress & History"
        let ids = home.pages.map(\.id); let widgets = home.pages.flatMap(\.widgets)
        XCTAssertTrue(home.introducePageSelectorTitles())
        XCTAssertEqual(home.pages.map(\.name), ["Daily", "Training", "Nutrition", "Progress"])
        XCTAssertEqual(home.pages.map(\.id), ids); XCTAssertEqual(home.pages.flatMap(\.widgets), widgets)
        home.pages[2].name = "My recipes"; home.pages.swapAt(0, 2)
        XCTAssertFalse(home.introducePageSelectorTitles()); XCTAssertEqual(home.pages[0].name, "My recipes")
    }
    func testRestAndSchedulingAreIntentionsAndNeverCompletion() {
        var state = configured()
        let next = state.training.scheduledTemplate?.id; let rotation = state.training.rotationIndex
        XCTAssertEqual(DashboardWorkoutSnapshot(state: state).status, .undecided)
        state.dailyJournal = DailyJournal(plans: [LocalDay.string(): DailyPlan(intention: .rest)])
        XCTAssertEqual(DashboardWorkoutSnapshot(state: state).status, .rest)
        state.dailyJournal?.plans[LocalDay.string()] = DailyPlan(intention: .training, templateID: next)
        XCTAssertEqual(DashboardWorkoutSnapshot(state: state).status, .planned)
        XCTAssertTrue(state.training.completedSessions.isEmpty)
        XCTAssertEqual(state.training.rotationIndex, rotation); XCTAssertEqual(state.training.scheduledTemplate?.id, next)
    }
    func testCapturedDailyPlanAndActiveProgramStayConsistent() {
        var state = configured(); let planned = state.training.templates[0]
        let upcoming = WorkoutTemplate(name: "Next in rotation")
        state.training.templates.append(upcoming); state.training.rotationIndex = 1
        state.dailyJournal = DailyJournal(plans: [LocalDay.string(): DailyPlan(intention: .training, templateID: planned.id)])
        let value = DashboardWorkoutSnapshot(state: state)
        XCTAssertEqual(value.template?.id, planned.id)
        XCTAssertEqual(value.next?.id, upcoming.id)
        let snapshot = DailyCheckInSnapshot.make(state: state)
        XCTAssertEqual(LockScreenCheckInMetric.workout.presentation(snapshot: snapshot, date: .now).value, planned.name)
        let other = WorkoutProgram(name: "Other", templateIDs: [upcoming.id])
        state.training.programs = [other]; state.training.activeProgramID = other.id
        XCTAssertEqual(DashboardWorkoutSnapshot(state: state).template?.id, upcoming.id, "Switching programs cannot start a plan from an inactive program")
    }

    func testActivePausedAndCompletedUseRealSetsDurationAndDate() {
        var state = configured(); let now = Date()
        let exercise = WorkoutExercise(exerciseID: "qa", name: "Press", muscle: "Chest", equipment: "Barbell", sets: [WorkoutSet(weightKg: 50, reps: 8, completed: true), WorkoutSet(weightKg: 50, reps: 8)])
        var session = WorkoutSession(templateName: "Actual draft", templateVersion: 1, localDate: LocalDay.string(now), startedAt: now.addingTimeInterval(-600), pausedAt: now.addingTimeInterval(-30), pausedSeconds: 60, exercises: [exercise])
        state.training.activeSession = session
        var value = DashboardWorkoutSnapshot(state: state, now: now)
        XCTAssertEqual(value.status, .active); XCTAssertEqual(value.completedSets, 1); XCTAssertEqual(value.plannedSets, 2)
        XCTAssertEqual(value.elapsedSeconds, 510); XCTAssertEqual(value.personalRecordCount, 0)
        state.training.activeSession = nil; session.finishedAt = now; session.pausedAt = nil
        state.training.completedSessions = [session]
        value = DashboardWorkoutSnapshot(state: state, now: now)
        XCTAssertEqual(value.status, .completed); XCTAssertEqual(value.elapsedSeconds, 540)
        XCTAssertEqual(value.personalRecordCount, 0, "A first baseline is not an invented PR")
        state.training.completedSessions[0].localDate = LocalDay.string(now.addingTimeInterval(-86400))
        XCTAssertEqual(DashboardWorkoutSnapshot(state: state, now: now).status, .undecided)
    }
    func testAllThemeTreatmentsKeepNeutralCategorySurfacesAndContrast() {
        for theme in LogbookTheme.allCases {
            let base = theme.palette
            for section in LogbookSection.allCases {
                let palette = base.accented(for: section)
                XCTAssertEqual(palette.surface, base.surface); XCTAssertEqual(palette.text, base.text)
                XCTAssertEqual(palette.surfaceTreatment, base.surfaceTreatment)
                XCTAssertEqual(palette.cardOpacity, base.cardOpacity)
                for surface in palette.protectedSurfaces { XCTAssertGreaterThanOrEqual(PaletteContrast.ratio(palette.readable(palette.accent), surface), 4.5) }
            }
        }
        XCTAssertEqual(LogbookTheme.monochrome.palette.surfaceTreatment, .solid)
        XCTAssertEqual(LogbookTheme.midnightLuxe.palette.surfaceTreatment, .satin)
        XCTAssertEqual(LogbookTheme.premiumGlass.palette.surfaceTreatment, .frosted)
    }
    private func configured() -> LogbookState {
        var state = LogbookState.empty
        state.training.templates = [WorkoutTemplate(name: "Synthetic plan", exercises: [PlannedExercise(exerciseID: "qa", name: "Press", muscle: "Chest", equipment: "Barbell")])]
        return state
    }
}
