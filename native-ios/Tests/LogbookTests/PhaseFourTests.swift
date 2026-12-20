import XCTest
import AVFoundation
@testable import Logbook

final class PhaseFourTests: XCTestCase {
    private var calendar: Calendar { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "America/Toronto")!; return c }
    private var today: Date { ISO8601DateFormatter().date(from: "2026-12-14T17:00:00Z")! }
    private var yesterday: Date { today.addingTimeInterval(-86400) }
    private func food(_ date: String) -> FoodLog { FoodLog(foodID: "synthetic", foodName: "Synthetic", mealID: UUID(), mealName: "Meal", date: date, quantity: 1, unit: "each", calories: 0, protein: 0, carbohydrates: 0, fat: 0, confirmedAt: today) }

    func testRetireOnlyHeatmapsPreserveCalendarGeometryIDsAndUndo() throws {
        var state = LogbookState.empty
        let primary = state.home.pages[1].widgets[1]
        let removed = HomeWidget(kind: .calendarHeatmap, size: .medium, row: 2, column: 0)
        state.home.pages[3].widgets.append(removed); state.home.undoPages = state.home.pages
        let old = state.home.pages[3].widgets.filter { $0.id != removed.id }
        state.nutrition.logs = [food("2026-12-14")]
        let originalLogs = try JSONEncoder.logbook.encode(state.nutrition.logs)
        XCTAssertTrue(state.home.removeRetiredActivityHeatmaps())
        XCTAssertFalse(state.home.removeRetiredActivityHeatmaps(), "Migration must be idempotent")
        XCTAssertEqual(state.home.pages[1].widgets[1], primary)
        XCTAssertEqual(state.home.pages[3].widgets, old, "Leave the original space empty; do not reflow")
        XCTAssertFalse((state.home.undoPages ?? []).flatMap(\.widgets).contains { $0.id == removed.id })
        XCTAssertEqual(try JSONEncoder.logbook.encode(state.nutrition.logs), originalLogs)
        XCTAssertFalse(HomeState.defaultPages.flatMap(\.widgets).contains { $0.kind == .calendarHeatmap && $0.variant != "Workout Calendar" })
    }
    func testFixedIndicatorsAndWorkoutFillUseActualRecords() {
        var state = LogbookState.empty; let key = DayTracking.key(today, calendar: calendar)
        state.nutrition.logs = [food(key)] // Zero recorded intentionally still means logged.
        state.checkins.weights = [WeightLog(date: key, kilograms: 83)]
        var status = DayTracking(state: state, date: today, now: today, calendar: calendar)
        XCTAssertEqual(status.indicators, [true, false, true, false]); XCTAssertEqual(status.workoutCount, 0)
        let template = WorkoutTemplate(name: "Scheduled, not completed", exercises: [])
        state.training.templates = [template]
        XCTAssertEqual(DayTracking(state: state, date: today, now: today, calendar: calendar).workoutCount, 0)
        state.training.completedSessions = [WorkoutSession(templateName: template.name, templateVersion: 1, localDate: key, startedAt: yesterday, finishedAt: today, exercises: [])]
        status = DayTracking(state: state, date: today, now: today, calendar: calendar)
        XCTAssertEqual(status.workoutCount, 1)
        state.training.completedSessions.append(WorkoutSession(templateName: "Unfinished", templateVersion: 1, localDate: key, startedAt: today, exercises: []))
        XCTAssertEqual(DayTracking(state: state, date: today, now: today, calendar: calendar).workoutCount, 1)
        state.training.completedSessions[0].deletedAt = today
        state.nutrition.logs[0].deletedAt = today
        state.checkins.weights[0].deletedAt = today
        XCTAssertEqual(DayTracking(state: state, date: today, now: today, calendar: calendar).indicators, [false, false, false, false])
        XCTAssertEqual(DayTracking(state: state, date: today, now: today, calendar: calendar).workoutCount, 0)
    }
    func testSupplementRoutineRequiresEveryDueDoseAndIgnoresDuplicates() {
        var state = LogbookState.empty; let key = DayTracking.key(today, calendar: calendar)
        let a = Supplement(name: "A"), b = Supplement(name: "B"), off = Supplement(name: "Not due", schedule: "weekdays", weekdays: [1])
        state.checkins.supplements = [a, b, off]
        state.checkins.doses = [SupplementDose(supplementID: a.id, supplementName: "A", date: key, taken: true, explicitlyMarked: true)]
        state.checkins.doses.append(state.checkins.doses[0])
        var status = DayTracking(state: state, date: today, now: today, calendar: calendar)
        XCTAssertEqual(status.dueCount, 2); XCTAssertEqual(status.takenCount, 1); XCTAssertFalse(status.indicators[1])
        state.checkins.doses.append(SupplementDose(supplementID: b.id, supplementName: "B", date: key, taken: true, explicitlyMarked: true))
        status = DayTracking(state: state, date: today, now: today, calendar: calendar)
        XCTAssertTrue(status.indicators[1])
        state.checkins.doses[2].deletedAt = today
        XCTAssertFalse(DayTracking(state: state, date: today, now: today, calendar: calendar).indicators[1])
    }
    func testFutureDatesStayNeutralAndYesterdayNeverCompletesToday() {
        var state = LogbookState.empty
        let old = DayTracking.key(yesterday, calendar: calendar)
        state.checkins.weights = [WeightLog(date: old, kilograms: 83)]
        state.checkins.sleep = [SleepLog(wakeDate: old, bedtime: yesterday.addingTimeInterval(-8*3600), wakeTime: yesterday)]
        state.nutrition.logs = [food(DayTracking.key(today, calendar: calendar))]
        let todayStatus = DayTracking(state: state, date: today, now: today, calendar: calendar)
        XCTAssertNil(todayStatus.weightKilograms); XCTAssertNil(todayStatus.sleepMinutes)
        let future = DayTracking(state: state, date: today, now: yesterday, calendar: calendar)
        XCTAssertTrue(future.isFuture); XCTAssertEqual(future.indicators, [false, false, false, false]); XCTAssertEqual(future.workoutCount, 0)
    }
    func testMinimalWidgetSnapshotUnitsRolloverTimezoneAndPersistence() throws {
        var state = LogbookState.empty; state.home.preferredWeightUnit = "lb"
        let key = DayTracking.key(today, calendar: calendar)
        state.checkins.weights = [WeightLog(date: key, kilograms: 83.1)]
        state.checkins.sleep = [SleepLog(wakeDate: key, bedtime: today.addingTimeInterval(-495*60), wakeTime: today)]
        let snapshot = DailyCheckInSnapshot.make(state: state, now: today, calendar: calendar)
        XCTAssertEqual(snapshot.day(at: today, calendar: calendar).sleepMinutes, 495)
        XCTAssertEqual(try XCTUnwrap(snapshot.day(at: today, calendar: calendar).weight), 83.1 * 2.2046226218, accuracy: 0.00001)
        XCTAssertNil(snapshot.day(at: today.addingTimeInterval(86400), calendar: calendar).weight)
        var other = calendar; other.timeZone = TimeZone(identifier: "Asia/Tokyo")!
        XCTAssertNil(snapshot.day(at: today, calendar: other).weight)
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try DailyCheckInSnapshot.save(snapshot, directory: directory)
        let loaded = try DailyCheckInSnapshot.load(directory: directory)
        XCTAssertEqual(loaded.day(at: today, calendar: calendar).sleepMinutes, 495)
        let bytes = try Data(contentsOf: directory.appendingPathComponent(DailyCheckInSnapshot.fileName))
        let json = try XCTUnwrap(JSONSerialization.jsonObject(with: bytes) as? [String: Any])
        XCTAssertEqual(Set(json.keys), Set(["timeZoneIdentifier", "days"]))
        XCTAssertFalse(String(decoding: bytes, as: UTF8.self).contains("foodID"))
    }
    func testSeparateMetricsUseCurrentDayUnitsAndDistinctRoutes() throws {
        var state = LogbookState.empty; let key = DayTracking.key(today, calendar: calendar)
        state.home.preferredWeightUnit = "lb"
        state.checkins.weights = [WeightLog(date: key, kilograms: 82)]
        state.checkins.sleep = [SleepLog(wakeDate: key, bedtime: today.addingTimeInterval(-495*60), wakeTime: today)]
        let snapshot = DailyCheckInSnapshot.make(state: state, now: today, calendar: calendar)
        XCTAssertEqual(LockScreenCheckInMetric.sleep.presentation(snapshot: snapshot, date: today, calendar: calendar).value, "8h15m")
        let weight = LockScreenCheckInMetric.weight.presentation(snapshot: snapshot, date: today, calendar: calendar)
        XCTAssertEqual(weight.value, "180.8"); XCTAssertEqual(weight.detail, "lb")
        XCTAssertTrue(weight.complete)
        XCTAssertFalse(LockScreenCheckInMetric.weight.presentation(snapshot: snapshot, date: today.addingTimeInterval(86400), calendar: calendar).complete)
        XCTAssertEqual(Set(LockScreenCheckInMetric.allCases.map(\.widgetKind)).count, 4)
        for metric in LockScreenCheckInMetric.allCases {
            XCTAssertEqual(metric.deepLink.host, metric == .workout ? "training" : "checkins")
            if metric != .workout { XCTAssertNotNil(CheckInSection(rawValue: metric.deepLink.lastPathComponent)) }
        }
    }

    @MainActor
    func testMinimalWidgetSnapshotKeepsAfterFirstUnlockProtection() throws {
        #if targetEnvironment(simulator)
        throw XCTSkip("Simulator does not enforce hardware Data Protection or expose protectionKey; verify this assertion on a physical iPhone. Snapshot round-trip remains covered separately.")
        #else
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try DailyCheckInSnapshot.save(.make(state: .empty), directory: directory)
        let attributes = try FileManager.default.attributesOfItem(atPath: directory.appendingPathComponent(DailyCheckInSnapshot.fileName).path)
        XCTAssertEqual(attributes[.protectionKey] as? String, FileProtectionType.completeUntilFirstUserAuthentication.rawValue)
        #endif
    }

    @MainActor
    func testWidgetNextWorkoutFollowsManualSelectionAndCompletion() throws {
        let repo = LogbookRepository(url: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("state.json"))
        let store = LogbookStore(repository: repo)
        _ = store.addTemplate(name: "First"); _ = store.addTemplate(name: "Second")
        let secondID = try XCTUnwrap(store.state.training.templates.first { $0.name == "Second" }?.id)
        store.appendExercise(try XCTUnwrap(store.state.training.exercises.first), toTemplate: secondID)
        let second = try XCTUnwrap(store.state.training.templates.first { $0.id == secondID })
        store.setNextWorkout(second.id)
        XCTAssertEqual(DailyCheckInSnapshot.make(state: store.state).nextWorkout, "Second")
        store.startWorkout(second)
        _ = store.finishWorkout(confirmIncomplete: true)
        XCTAssertEqual(DailyCheckInSnapshot.make(state: store.state).nextWorkout, "First")
    }
    @MainActor
    func testLaunchVideoHasNoAudioAndSessionDoesNotDuckOrInterrupt() async throws {
        try LaunchAudioPolicy.configure()
        let session = AVAudioSession.sharedInstance()
        XCTAssertEqual(session.category, .ambient)
        #if targetEnvironment(simulator)
        // CI's simulator omits the implicit mixing option. Ambient itself is
        // the documented mixing category; never change it to playback just
        // to make an option bit appear. Physical assertion stays strict.
        XCTAssertEqual(session.mode, .default)
        #else
        XCTAssertTrue(session.categoryOptions.contains(.mixWithOthers))
        #endif
        XCTAssertFalse(session.categoryOptions.contains(.duckOthers))
        XCTAssertFalse(session.categoryOptions.contains(.interruptSpokenAudioAndMixWithOthers))
        let url = try XCTUnwrap(Bundle.main.url(forResource: "LogbookLaunch", withExtension: "mp4"))
        let asset = AVURLAsset(url: url)
        let audio = try await asset.loadTracks(withMediaType: .audio)
        let video = try await asset.loadTracks(withMediaType: .video)
        XCTAssertTrue(audio.isEmpty); XCTAssertEqual(video.count, 1)
        let duration = try await asset.load(.duration)
        XCTAssertEqual(duration.seconds, 6.041666666666667, accuracy: 0.01)
    }
}
