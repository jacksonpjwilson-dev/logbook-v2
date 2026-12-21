import Foundation
import Combine
import WidgetKit

@MainActor
final class LogbookStore: ObservableObject {
    @Published private(set) var state: LogbookState
    @Published private(set) var persistenceError: String?
    @Published private(set) var lastSavedAt: Date?
    @Published private(set) var supplementRepairBackupURL: URL?
    @Published private(set) var focusedCheckInSection: CheckInSection?
    @Published private(set) var activeWorkoutPresentationRequest: UUID?
    @Published private(set) var foodNavigationFocus: FoodNavigationFocus?

    private let repository: LogbookRepository
    /// Isolated QA repositories must not change device notifications, widgets or Watch data.
    private var publishesIntegrations: Bool {
        repository.url.standardizedFileURL == SharedStateFile.fileURL().standardizedFileURL &&
            !ProcessInfo.processInfo.arguments.contains("--ui-testing")
    }
    private(set) var canEdit = true
    private var lastDailyReminderPlan: [PlannedDailyReminder]?
    private var lastTrainingReminderTime: String?
    private var lastReminderPermissionEnabled: Bool?
    private var reminderRefreshTask: Task<Void, Never>?

    private static func bundledJSON(named name: String) -> URL? {
        var bundles = [Bundle.main, Bundle(for: LogbookStore.self)]
        bundles.append(contentsOf: Bundle.allBundles)
        bundles.append(contentsOf: Bundle.allFrameworks)
        var visited = Set<String>()
        for bundle in bundles where visited.insert(bundle.bundleURL.standardizedFileURL.path).inserted {
            if let url = bundle.url(forResource: name, withExtension: "json") { return url }
            if let url = bundle.url(forResource: name, withExtension: "json", subdirectory: "Resources") { return url }
        }
        return nil
    }

    /// Append new stable seed identities once; never overwrite personal definitions,
    /// plans or historical snapshots. A custom definition with the same name wins.
    private static func mergeExerciseCatalog(_ training: inout TrainingState) -> Bool {
        guard (training.exerciseCatalogRevision ?? 0) < 2,
              let url = bundledJSON(named: "exercise-catalog"),
              let data = try? Data(contentsOf: url),
              let catalogue = try? JSONDecoder().decode([ExerciseDefinition].self, from: data) else { return false }
        var ids = Set(training.exercises.map(\.id))
        var names = Set(training.exercises.map { $0.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() })
        for exercise in catalogue where exercise.id.hasPrefix("catalog-v2-") {
            let name = exercise.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            guard !ids.contains(exercise.id), !names.contains(name) else { continue }
            training.exercises.append(exercise); ids.insert(exercise.id); names.insert(name)
        }
        // Supply illustrations only to unchanged seeded definitions. Imported or
        // personally altered names/technique/equipment never receive a mismatched image.
        for index in training.exercises.indices {
            let existing = training.exercises[index]
            guard !existing.isCustom, existing.demonstrationAsset == nil,
                  let seed = catalogue.first(where: { $0.id == existing.id }),
                  seed.name == existing.name, seed.description == existing.description,
                  seed.equipment == existing.equipment, seed.group == existing.group else { continue }
            training.exercises[index].demonstrationAsset = seed.demonstrationAsset
            training.exercises[index].demonstrationAssets = seed.demonstrationAssets
            training.exercises[index].attribution = seed.attribution
        }
        training.exerciseCatalogRevision = 2
        return true
    }

    init(repository: LogbookRepository = .shared) {
        self.repository = repository
        do {
            var loaded = try repository.load()
            let originalState = loaded
            let retiredTheme = loaded.home.theme.isRetired
            loaded.home.theme = loaded.home.theme.availableReplacement
            if loaded.training.exercises.isEmpty,
               let url = Self.bundledJSON(named: "exercise-catalog"),
               let data = try? Data(contentsOf: url),
               let catalogue = try? JSONDecoder().decode([ExerciseDefinition].self, from: data) {
                loaded.training.exercises = catalogue
            }
            if loaded.nutrition.foods.isEmpty,
               let url = Self.bundledJSON(named: "food-catalog"),
               let data = try? Data(contentsOf: url),
               let foods = try? JSONDecoder().decode([FoodDefinition].self, from: data) {
                loaded.nutrition.foods = foods
            }
            let migratedExerciseCatalog = Self.mergeExerciseCatalog(&loaded.training)
            let migratedTargetConfiguration = Self.migrateKnownSplitTargets(&loaded.training)
            let repairedSupplements = BackupImporter.repairImportedSupplementSchedules(in: &loaded)
            let migratedDailyLayout = loaded.home.migrateUntouchedDailyLayout()
            let retiredHeatmaps = loaded.home.removeRetiredActivityHeatmaps()
            let introducedWeeklySummary = loaded.home.introduceWeeklySummary()
            let introducedPageSelector = loaded.home.introducePageSelectorTitles()
            let migratedTrainingPrograms = Self.migrateLegacyPrograms(&loaded.training)
            let purgedWorkoutRecords = Self.purgeExpiredWorkoutRecords(&loaded.training, asOf: .now)
            let purgedFoodRecords = Self.purgeExpiredFoodRecords(&loaded.nutrition, asOf: .now)
            let purgedCheckInRecords = Self.purgeExpiredCheckInRecords(&loaded.checkins, asOf: .now)
            state = loaded
            supplementRepairBackupURL = repository.latestSupplementRepairBackup()
            refreshLocalReminders(for: loaded)
            lastSavedAt = FileManager.default.fileExists(atPath: repository.url.path) ? Date() : nil
            if retiredTheme || migratedExerciseCatalog || migratedTargetConfiguration || repairedSupplements > 0 || retiredHeatmaps || introducedWeeklySummary || introducedPageSelector || migratedDailyLayout || migratedTrainingPrograms || purgedWorkoutRecords || purgedFoodRecords || purgedCheckInRecords {
                do {
                    if repairedSupplements > 0 { supplementRepairBackupURL = try repository.makeSafetyBackup() }
                    try repository.save(loaded)
                    lastSavedAt = .now
                    if repairedSupplements > 0 && publishesIntegrations {
                        WidgetCenter.shared.reloadAllTimelines()
                        WatchBridge.shared.send(state: loaded)
                    }
                } catch {
                    if repairedSupplements > 0 {
                        state = originalState
                        refreshLocalReminders(for: originalState)
                        persistenceError = "Imported supplement schedules could not be repaired safely. Existing records were preserved. \(error.localizedDescription)"
                        canEdit = false
                        return
                    }
                    // Preserve the loaded data and disable edits until the layout migration can be saved.
                    persistenceError = "The Daily Home Screen update could not be saved. Your existing data is still loaded. \(error.localizedDescription)"
                    canEdit = false
                }
            }
        } catch {
            // Do not turn an unreadable or newer data file into a blank database.
            state = .empty
            persistenceError = error.localizedDescription
            canEdit = false
            lastSavedAt = nil
        }
        if canEdit { consumeWidgetWaterActions(); publishDailyCheckInSnapshot() }
    }

    func saveSetupProgress(_ progress: SetupProgress) {
        guard state.setup != progress else { return }
        // Draft fields are durable immediately, but do not change workout,
        // reminder or widget data until setup is completed.
        transact(updateIntegrations: false) { $0.setup = progress }
    }

    func updateProfileName(_ name: String) {
        var progress = state.setup ?? SetupProgress.existing(state)
        progress.name = name
        saveSetupProgress(progress)
    }

    func completeSetup(_ progress: SetupProgress) {
        guard progress.validationMessage == nil else { return }
        let targets = NutritionTargets(calories: Double(progress.calories), protein: Double(progress.protein),
                                       carbohydrates: Double(progress.carbohydrates), fat: Double(progress.fat))
        transact { state in
            if state.nutrition.targets != targets {
                if state.nutrition.targetHistory == nil {
                    state.nutrition.targetHistory = [NutritionTargetSnapshot(effectiveDate: "0001-01-01", targets: state.nutrition.targets)]
                }
                let date = LocalDay.string()
                state.nutrition.targetHistory?.removeAll { $0.effectiveDate == date }
                state.nutrition.targetHistory?.append(NutritionTargetSnapshot(effectiveDate: date, targets: targets))
                state.nutrition.targetHistory?.sort { $0.effectiveDate < $1.effectiveDate }
                state.nutrition.targets = targets
                state.home.dailyCalorieGoal = targets.calories
                state.home.dailyProteinGoal = targets.protein
            }
            state.home.preferredWeightUnit = progress.weightUnit
            state.nutrition.waterGoalMilliliters = Int(progress.waterMilliliters)
            state.checkins.sleepGoalMinutes = Int((Double(progress.sleepHours) ?? 8) * 60)
            let workout = progress.workoutName.trimmingCharacters(in: .whitespacesAndNewlines)
            if !workout.isEmpty && !state.training.templates.contains(where: { $0.name == workout }) {
                Self.migrateLegacyPrograms(&state.training)
                let template = WorkoutTemplate(name: workout)
                state.training.templates.append(template)
                if let index = state.training.programs?.firstIndex(where: { $0.id == state.training.activeProgramID }) {
                    state.training.programs?[index].templateIDs.append(template.id)
                }
            }
            let supplement = progress.supplementName.trimmingCharacters(in: .whitespacesAndNewlines)
            if !supplement.isEmpty && !state.checkins.supplements.contains(where: { $0.deletedAt == nil && $0.name == supplement }) {
                state.checkins.supplements.append(Supplement(name: supplement))
            }
            if let templateID = progress.nextWorkoutID,
               let programID = progress.nextWorkoutProgramID,
               programID == state.training.activeProgramID,
               let index = state.training.programs?.firstIndex(where: { $0.id == programID }),
               state.training.templates.contains(where: { $0.id == templateID }),
               let position = state.training.programs?[index].templateIDs.firstIndex(of: templateID) {
                state.training.programs?[index].rotationIndex = position
                state.training.rotationIndex = position
            }
            var completed = progress
            completed.completed = true
            completed.workoutName = ""
            completed.supplementName = ""
            completed.nextWorkoutID = nil
            completed.nextWorkoutProgramID = nil
            completed.step = 0
            state.setup = completed
        }
    }

    func setTheme(_ theme: LogbookTheme) {
        transact { $0.home.theme = theme.availableReplacement }
    }

    func focusCheckIn(_ section: CheckInSection) {
        focusedCheckInSection = section
    }

    func requestActiveWorkoutPresentation() {
        activeWorkoutPresentationRequest = UUID()
    }

    func consumeActiveWorkoutPresentationRequest() {
        activeWorkoutPresentationRequest = nil
    }

    func clearCheckInFocus() {
        focusedCheckInSection = nil
    }

    func focusFood(_ destination: FoodNavigationFocus) {
        foodNavigationFocus = destination
    }

    func consumeFoodNavigationFocus() -> FoodNavigationFocus? {
        defer { foodNavigationFocus = nil }
        return foodNavigationFocus
    }

    #if DEBUG
    func installEmptyTargetQAFixture() {
        guard ProcessInfo.processInfo.arguments.contains("--ui-testing"),
              let id = UUID(uuidString: "354BFF6E-4BD2-4ED5-8644-610DAEF1C098"),
              !state.training.templates.contains(where: { $0.id == id }) else { return }
        let template = WorkoutTemplate(targetMuscleIDs: ["Chest", "Shoulders"], id: id, name: "Chest and Shoulders")
        let program = WorkoutProgram(name: "QA explicit targets", templateIDs: [id])
        transact(updateIntegrations: false) { candidate in
            candidate.training.templates = [template]
            candidate.training.programs = [program]
            candidate.training.activeProgramID = program.id
            candidate.training.rotationIndex = 0
            candidate.training.activeSession = nil
        }
    }

    func installUsabilityQAFixture() {
        guard ProcessInfo.processInfo.arguments.contains("--ui-testing") else { return }
        let today = Calendar.current.startOfDay(for: .now)
        guard let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today), let meal = state.nutrition.meals.first else { return }
        transact(updateIntegrations: false) { state in
            state.checkins.weights = [(-28, 85.0), (-14, 84.5), (-7, 83.2), (-1, 82.4), (0, 82.0)].compactMap { offset, value in
                Calendar.current.date(byAdding: .day, value: offset, to: today).map { WeightLog(date: LocalDay.string($0), kilograms: value) }
            }
            state.nutrition.logs = [(yesterday, 250.0), (today, 750.0)].map { date, calories in
                FoodLog(foodID: "qa-usability-food", foodName: "Synthetic meal", mealID: meal.id, mealName: meal.name, date: LocalDay.string(date), quantity: 1, unit: "each", calories: calories, protein: calories / 20, carbohydrates: calories / 10, fat: calories / 40, confirmedAt: date)
            }
            state.nutrition.water = [WaterLog(date: LocalDay.string(today), milliliters: 1000, createdAt: today)]
            state.nutrition.waterGoalMilliliters = 3000
        }
    }

    /// Synthetic, isolated UI-test data. It is only installed in the temporary
    /// repository created for --ui-testing and never touches the App Group store.
    func installDashboardStateQAFixture(_ status: DashboardWorkoutStatus) {
        guard ProcessInfo.processInfo.arguments.contains("--ui-testing") else { return }
        if status == .rest { setTrainingIntention(.rest) }
        else if status == .planned { setTrainingIntention(.training) }
        else if status == .active, let template = state.training.scheduledTemplate { startWorkout(template) }
        else if status == .unconfigured { transact { $0.training.templates = []; $0.training.programs = nil; $0.training.activeProgramID = nil } }
        else if status == .completed {
            transact { state in
                guard var session = state.training.completedSessions.first else { return }
                session.id = UUID(); session.localDate = LocalDay.string(); session.startedAt = Date().addingTimeInterval(-1800); session.finishedAt = .now
                state.training.completedSessions.append(session)
            }
        }
    }

    func installDefaultDailyQAFixture() {
        guard ProcessInfo.processInfo.arguments.contains("--ui-testing") else { return }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let exerciseData: [(String, String, String)] = [
            ("qa-bench", "Bench Press", "Chest"),
            ("qa-row", "Seated Row", "Back"),
            ("qa-press", "Shoulder Press", "Shoulders"),
            ("qa-curl", "Dumbbell Curl", "Arms")
        ]
        let exercises = exerciseData.map { id, name, muscle in
            PlannedExercise(exerciseID: id, name: name, muscle: muscle, equipment: "Dumbbell")
        }
        let templateID = UUID(uuidString: "F0D8D0A0-33A2-4E7F-8B0A-318BE1F79F51")!
        // The compact history UI test opts into one planned exercise so its
        // notes and deletion controls remain reachable on iPhone SE.
        let templateExercises = ProcessInfo.processInfo.arguments.contains("--qa-single-exercise")
            ? Array(exercises.prefix(1))
            : exercises
        let template = WorkoutTemplate(id: templateID, name: "Upper Body", exercises: templateExercises)
        let fullSplitNames = ["Upper Body", "Lower Body", "Push", "Pull", "Legs", "Upper Accessory", "Lower Accessory", "Full Body"]
        let fullSplitFixture = ProcessInfo.processInfo.arguments.contains("--qa-training-split-eight")
        let programRotationFixture = ProcessInfo.processInfo.arguments.contains("--qa-training-programs")
        let qaTemplates = fullSplitFixture
            ? [template] + fullSplitNames.dropFirst().map { WorkoutTemplate(name: $0, exercises: exercises) }
            : [template]
        let rotationTemplates: [WorkoutTemplate] = programRotationFixture
            ? [
                template,
                WorkoutTemplate(id: UUID(uuidString: "A2D8A513-9023-42AE-94A5-222E210F3C12")!, name: "Program A Workout 2", exercises: exercises),
                WorkoutTemplate(id: UUID(uuidString: "B1D8A513-9023-42AE-94A5-222E210F3C12")!, name: "Program B Workout 1", exercises: exercises),
                WorkoutTemplate(id: UUID(uuidString: "B2D8A513-9023-42AE-94A5-222E210F3C12")!, name: "Program B Workout 2", exercises: exercises)
            ]
            : qaTemplates
        let supplementID = UUID(uuidString: "D1B2B4F8-9B2A-493C-B60E-41E3587799A8")!
        let supplement = Supplement(id: supplementID, name: "Creatine", schedule: "daily")
        var sleepLogs: [SleepLog] = []
        var weightLogs: [WeightLog] = []
        var doses: [SupplementDose] = []
        for offset in 0..<5 {
            guard let wake = calendar.date(byAdding: .day, value: -offset, to: today),
                  let bedtimeDay = calendar.date(byAdding: .day, value: -1, to: wake),
                  let bedtime = calendar.date(bySettingHour: 22, minute: 30, second: 0, of: bedtimeDay),
                  let wakeTime = calendar.date(bySettingHour: 6, minute: 30, second: 0, of: wake) else { continue }
            let key = LocalDay.string(wake)
            sleepLogs.append(SleepLog(wakeDate: key, bedtime: bedtime, wakeTime: wakeTime))
            weightLogs.append(WeightLog(date: key, kilograms: 78.4 - Double(offset) * 0.1))
            doses.append(SupplementDose(supplementID: supplementID, supplementName: supplement.name, date: key, taken: true, explicitlyMarked: true))
        }
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: today) else { return }
        let finished = calendar.date(bySettingHour: 16, minute: 20, second: 0, of: yesterday) ?? yesterday
        var fixture = state
        fixture.training.templates = rotationTemplates
        fixture.training.rotationIndex = 0
        if programRotationFixture {
            let firstProgram = WorkoutProgram(name: "Program A", templateIDs: Array(rotationTemplates.prefix(2)).map(\.id), rotationIndex: 0)
            let secondProgram = WorkoutProgram(name: "Program B", templateIDs: Array(rotationTemplates.suffix(2)).map(\.id), rotationIndex: 1)
            fixture.training.programs = [firstProgram, secondProgram]
            fixture.training.activeProgramID = firstProgram.id
        } else {
            let qaProgram = WorkoutProgram(name: "QA Program", templateIDs: qaTemplates.map(\.id), rotationIndex: 0)
            fixture.training.programs = [qaProgram]
            fixture.training.activeProgramID = qaProgram.id
        }
        let progressionSets = [WorkoutSet(weightKg: 60, reps: 8, completed: true)]
        let progressionExercise = WorkoutExercise(
            exerciseID: "qa-bench",
            name: "Bench Press",
            muscle: "Chest",
            equipment: "Dumbbell",
            sets: progressionSets
        )
        let progressionHistoryEnabled = ProcessInfo.processInfo.arguments.contains("--qa-progression-history")
        let strengthHistoryEnabled = ProcessInfo.processInfo.arguments.contains("--qa-strength-history")
        fixture.training.completedSessions = programRotationFixture ? [] : [WorkoutSession(
                templateID: templateID,
                templateName: template.name,
                templateVersion: template.version,
                localDate: LocalDay.string(yesterday),
                startedAt: finished.addingTimeInterval(-2_700),
                finishedAt: finished,
                exercises: (progressionHistoryEnabled || strengthHistoryEnabled) ? [progressionExercise] : []
            )]
        if strengthHistoryEnabled {
            let row = WorkoutExercise(
                exerciseID: "qa-row", name: "Seated Row", muscle: "Back", equipment: "Cable",
                sets: [WorkoutSet(weightKg: 45, reps: 10, completed: true)]
            )
            fixture.training.completedSessions.append(WorkoutSession(
                templateID: templateID,
                templateName: "QA Seated Row",
                templateVersion: template.version,
                localDate: LocalDay.string(yesterday),
                startedAt: finished.addingTimeInterval(-5_400),
                finishedAt: finished.addingTimeInterval(-3_600),
                exercises: [row]
            ))
        }
        fixture.checkins.sleep = sleepLogs
        fixture.checkins.weights = weightLogs
        fixture.checkins.supplements = [supplement]
        fixture.checkins.doses = doses
        fixture.lastModified = .now
        do {
            try repository.save(fixture)
            state = fixture
            lastSavedAt = .now
        } catch {
            persistenceError = "Could not prepare isolated Daily Home test data. \(error.localizedDescription)"
        }
    }
    #endif

    func setNutritionTargets(calories: Double?, protein: Double?, carbohydrates: Double?, fat: Double?, effectiveDate: String = LocalDay.string()) {
        let values = [calories, protein, carbohydrates, fat]
        guard values.allSatisfy({ $0 == nil || ($0!.isFinite && $0! >= 0) }) else { return }
        let next = NutritionTargets(calories: calories, protein: protein, carbohydrates: carbohydrates, fat: fat)
        transact { state in
            if state.nutrition.targetHistory == nil {
                // Preserve the old global goal for earlier dates before recording
                // the first dated override.
                state.nutrition.targetHistory = [NutritionTargetSnapshot(effectiveDate: "0001-01-01", targets: state.nutrition.targets)]
            }
            state.nutrition.targetHistory?.removeAll { $0.effectiveDate == effectiveDate }
            state.nutrition.targetHistory?.append(NutritionTargetSnapshot(effectiveDate: effectiveDate, targets: next))
            state.nutrition.targetHistory?.sort { $0.effectiveDate < $1.effectiveDate }
            state.nutrition.targets = next
            state.home.dailyCalorieGoal = calories
            state.home.dailyProteinGoal = protein
        }
    }

    func setNotificationsEnabled(_ enabled: Bool) {
        transact { $0.notificationsEnabled = enabled }
    }

    func addTemplate(name: String) -> UUID? {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return nil }
        let template = WorkoutTemplate(name: clean)
        transact { state in
            Self.migrateLegacyPrograms(&state.training)
            state.training.templates.append(template)
            guard let programIndex = state.training.programs?.firstIndex(where: { $0.id == state.training.activeProgramID }) else { return }
            state.training.programs?[programIndex].templateIDs.append(template.id)
        }
        return template.id
    }

    @discardableResult
    func addProgram(name: String, activate: Bool = true) -> UUID? {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return nil }
        let program = WorkoutProgram(name: clean)
        transact { state in
            Self.migrateLegacyPrograms(&state.training)
            state.training.programs?.append(program)
            if activate {
                state.training.activeProgramID = program.id
                state.training.rotationIndex = 0
            }
        }
        return state.training.programs?.contains(where: { $0.id == program.id }) == true ? program.id : nil
    }

    func setActiveProgram(_ id: UUID) {
        transact { state in
            Self.migrateLegacyPrograms(&state.training)
            guard state.training.programs?.contains(where: { $0.id == id }) == true else { return }
            state.training.activeProgramID = id
            state.training.rotationIndex = state.training.programs?.first(where: { $0.id == id })?.rotationIndex ?? 0
        }
    }

    func renameProgram(_ id: UUID, name: String) {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        transact { state in
            Self.migrateLegacyPrograms(&state.training)
            guard let index = state.training.programs?.firstIndex(where: { $0.id == id }) else { return }
            state.training.programs?[index].name = clean
        }
    }

    func moveTemplate(_ templateID: UUID, toProgram programID: UUID, at requestedIndex: Int) {
        transact { state in
            Self.migrateLegacyPrograms(&state.training)
            guard var programs = state.training.programs,
                  let targetIndex = programs.firstIndex(where: { $0.id == programID }),
                  let sourceIndex = programs.firstIndex(where: { $0.templateIDs.contains(templateID) }) else { return }
            let oldScheduled = programs.map { ($0.id, $0.scheduledTemplate(in: state.training.templates)?.id) }
            programs[sourceIndex].templateIDs.removeAll { $0 == templateID }
            let sourceScheduledID = oldScheduled.first(where: { $0.0 == programs[sourceIndex].id })?.1
            if let sourceScheduledID, let preservedIndex = programs[sourceIndex].templateIDs.firstIndex(of: sourceScheduledID) {
                programs[sourceIndex].rotationIndex = preservedIndex
            } else {
                // The scheduled item itself was moved; the item that followed it
                // now occupies the removed item's old index.
                programs[sourceIndex].rotationIndex = min(programs[sourceIndex].rotationIndex, max(0, programs[sourceIndex].templateIDs.count - 1))
            }
            guard let refreshedTargetIndex = programs.firstIndex(where: { $0.id == programID }) else { return }
            let insertionIndex = min(max(0, requestedIndex), programs[refreshedTargetIndex].templateIDs.count)
            programs[refreshedTargetIndex].templateIDs.insert(templateID, at: insertionIndex)
            if let old = oldScheduled.first(where: { $0.0 == programID })?.1,
               let newIndex = programs[refreshedTargetIndex].templateIDs.firstIndex(of: old) {
                programs[refreshedTargetIndex].rotationIndex = newIndex
            } else if sourceIndex == refreshedTargetIndex {
                programs[refreshedTargetIndex].rotationIndex = insertionIndex
            }
            state.training.programs = programs
            state.training.rotationIndex = programs.first(where: { $0.id == state.training.activeProgramID })?.rotationIndex ?? 0
        }
    }

    @discardableResult
    func skipScheduledWorkout() -> Bool {
        guard state.training.activeSession == nil,
              let activeID = state.training.activeProgramID,
              let program = state.training.programs?.first(where: { $0.id == activeID }),
              program.scheduledTemplate(in: state.training.templates) != nil else { return false }
        transact { state in
            guard var programs = state.training.programs,
                  let index = programs.firstIndex(where: { $0.id == activeID }),
                  !programs[index].templateIDs.isEmpty else { return }
            programs[index].rotationIndex = (programs[index].rotationIndex + 1) % programs[index].templateIDs.count
            state.training.programs = programs
            state.training.rotationIndex = programs[index].rotationIndex
        }
        return true
    }

    /// Changes only the active program's future cursor, never session/history data.
    @discardableResult
    func setNextWorkout(_ templateID: UUID, programID requestedProgramID: UUID? = nil) -> Bool {
        guard canEdit, let program = state.training.activeProgram,
              requestedProgramID == nil || requestedProgramID == program.id,
              let position = program.templateIDs.firstIndex(of: templateID),
              state.training.templates.contains(where: { $0.id == templateID }) else { return false }
        transact { state in
            Self.migrateLegacyPrograms(&state.training)
            guard let index = state.training.programs?.firstIndex(where: { $0.id == program.id }) else { return }
            state.training.programs?[index].rotationIndex = position
            state.training.rotationIndex = position
            let key = LocalDay.string()
            if state.dailyJournal?.plans[key]?.intention == .training { state.dailyJournal?.plans[key]?.templateID = templateID }
        }
        return state.training.scheduledTemplate?.id == templateID
    }

    private static func migrateKnownSplitTargets(_ training: inout TrainingState) -> Bool {
        guard training.targetConfigurationVersion == nil else { return false }
        for index in training.templates.indices where training.templates[index].exercises.isEmpty && training.templates[index].targetMuscleIDs == nil {
            let targets = MuscleRegion.knownLegacySplitTargets(name: training.templates[index].name)
            if !targets.isEmpty { training.templates[index].targetMuscleIDs = targets.map(\.rawValue).sorted() }
        }
        training.targetConfigurationVersion = 1
        return true
    }

    func setTemplateTargetMuscles(_ id: UUID, regions: [String]?) {
        let valid = regions.map { $0.reduce(into: Set<MuscleRegion>()) { $0.formUnion(MuscleRegion.matching($1)) }.map(\.rawValue).sorted() }
        transact { state in
            guard let index = state.training.templates.firstIndex(where: { $0.id == id }) else { return }
            state.training.templates[index].targetMuscleIDs = valid
            state.training.templates[index].version += 1
        }
    }

    func renameTemplate(_ id: UUID, name: String) {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        transact { state in
            guard let index = state.training.templates.firstIndex(where: { $0.id == id }) else { return }
            state.training.templates[index].name = clean
            state.training.templates[index].version += 1
        }
    }

    func reorderProgramTemplates(programID: UUID, orderedIDs: [UUID]) {
        transact { state in
            Self.migrateLegacyPrograms(&state.training)
            guard var programs = state.training.programs,
                  let index = programs.firstIndex(where: { $0.id == programID }) else { return }
            let original = programs[index].templateIDs
            let valid = Set(original)
            let scheduledID = programs[index].scheduledTemplate(in: state.training.templates)?.id
            var reordered = orderedIDs.filter { valid.contains($0) }
            for id in original where !reordered.contains(id) { reordered.append(id) }
            programs[index].templateIDs = reordered
            if let scheduledID, let position = reordered.firstIndex(of: scheduledID) { programs[index].rotationIndex = position }
            else { programs[index].rotationIndex = min(programs[index].rotationIndex, max(0, reordered.count - 1)) }
            state.training.programs = programs
            if state.training.activeProgramID == programID { state.training.rotationIndex = programs[index].rotationIndex }
        }
    }

    func deleteTemplate(_ id: UUID) {
        transact { state in
            Self.migrateLegacyPrograms(&state.training)
            state.training.templates.removeAll { $0.id == id }
            guard var programs = state.training.programs else { return }
            for index in programs.indices {
                let removedIndex = programs[index].templateIDs.firstIndex(of: id)
                programs[index].templateIDs.removeAll { $0 == id }
                if let removedIndex, removedIndex < programs[index].rotationIndex { programs[index].rotationIndex -= 1 }
                if !programs[index].templateIDs.isEmpty { programs[index].rotationIndex %= programs[index].templateIDs.count }
                else { programs[index].rotationIndex = 0 }
            }
            state.training.programs = programs
            state.training.rotationIndex = programs.first(where: { $0.id == state.training.activeProgramID })?.rotationIndex ?? 0
        }
    }

    func removeExercise(_ exerciseID: UUID, fromTemplate templateID: UUID) {
        transact { state in
            guard let index = state.training.templates.firstIndex(where: { $0.id == templateID }) else { return }
            state.training.templates[index].exercises.removeAll { $0.id == exerciseID }
            state.training.templates[index].version += 1
        }
    }

    @discardableResult
    func replacePlannedExercise(_ exerciseID: UUID, inTemplate templateID: UUID, with replacement: ExerciseDefinition) -> Bool {
        guard state.training.exercises.contains(where: { $0.id == replacement.id }) else { return false }
        transact { candidate in
            guard let templateIndex = candidate.training.templates.firstIndex(where: { $0.id == templateID }),
                  let rowIndex = candidate.training.templates[templateIndex].exercises.firstIndex(where: { $0.id == exerciseID }) else { return }
            // Keep the planned row identity, sets, repetitions, rest and grouping.
            // Completed and active sessions are independent snapshots.
            candidate.training.templates[templateIndex].exercises[rowIndex].exerciseID = replacement.id
            candidate.training.templates[templateIndex].exercises[rowIndex].name = replacement.name
            candidate.training.templates[templateIndex].exercises[rowIndex].muscle = replacement.group
            candidate.training.templates[templateIndex].exercises[rowIndex].equipment = replacement.equipment
            candidate.training.templates[templateIndex].exercises[rowIndex].trackingMode = replacement.trackingMode
            candidate.training.templates[templateIndex].exercises[rowIndex].primaryMuscles = replacement.primaryMuscleLabels
            candidate.training.templates[templateIndex].exercises[rowIndex].secondaryMuscles = replacement.secondary
            candidate.training.templates[templateIndex].version += 1
        }
        return state.training.templates.first(where: { $0.id == templateID })?.exercises.contains(where: { $0.id == exerciseID && $0.exerciseID == replacement.id }) == true
    }

    func reorderTemplateExercises(templateID: UUID, orderedIDs: [UUID]) {
        transact { state in
            guard let templateIndex = state.training.templates.firstIndex(where: { $0.id == templateID }) else { return }
            let original = state.training.templates[templateIndex].exercises
            let byID = Dictionary(uniqueKeysWithValues: original.map { ($0.id, $0) })
            var seen = Set<UUID>()
            var reordered = orderedIDs.filter { seen.insert($0).inserted }.compactMap { byID[$0] }
            for exercise in original where !reordered.contains(where: { $0.id == exercise.id }) { reordered.append(exercise) }
            state.training.templates[templateIndex].exercises = reordered
            state.training.templates[templateIndex].version += 1
        }
    }

    func configurePlannedExercise(templateID: UUID, exerciseID: UUID, setCount: Int, reps: Int, restSeconds: Int?, trackingMode: ExerciseTrackingMode? = nil) {
        transact { state in
            guard let templateIndex = state.training.templates.firstIndex(where: { $0.id == templateID }),
                  let exerciseIndex = state.training.templates[templateIndex].exercises.firstIndex(where: { $0.id == exerciseID }) else { return }
            var exercise = state.training.templates[templateIndex].exercises[exerciseIndex]
            let targetSetCount = min(30, max(1, setCount))
            if exercise.sets.count > targetSetCount { exercise.sets = Array(exercise.sets.prefix(targetSetCount)) }
            while exercise.sets.count < targetSetCount { exercise.sets.append(PlannedSet(reps: max(1, reps))) }
            for index in exercise.sets.indices { exercise.sets[index].reps = max(1, reps) }
            exercise.restSeconds = restSeconds.map { min(600, max(15, $0)) }
            if let trackingMode { exercise.trackingMode = trackingMode }
            state.training.templates[templateIndex].exercises[exerciseIndex] = exercise
            state.training.templates[templateIndex].version += 1
        }
    }

    func setSuperset(templateID: UUID, exerciseIDs: [UUID], groupID: UUID? = nil) {
        let unique = Array(Set(exerciseIDs))
        guard unique.count >= 2 else { return }
        transact { state in
            guard let templateIndex = state.training.templates.firstIndex(where: { $0.id == templateID }) else { return }
            let selected = state.training.templates[templateIndex].exercises.filter { unique.contains($0.id) }
            let mergedGroups = Set(selected.compactMap(\.supersetID) + (groupID.map { [$0] } ?? []))
            let resolvedGroup = groupID ?? mergedGroups.first ?? UUID()
            for index in state.training.templates[templateIndex].exercises.indices {
                let exercise = state.training.templates[templateIndex].exercises[index]
                if unique.contains(exercise.id) || exercise.supersetID.map(mergedGroups.contains) == true {
                    state.training.templates[templateIndex].exercises[index].supersetID = resolvedGroup
                }
            }
            state.training.templates[templateIndex].version += 1
        }
    }

    func ungroupExercise(templateID: UUID, exerciseID: UUID) {
        transact { state in
            guard let templateIndex = state.training.templates.firstIndex(where: { $0.id == templateID }),
                  let exerciseIndex = state.training.templates[templateIndex].exercises.firstIndex(where: { $0.id == exerciseID }) else { return }
            state.training.templates[templateIndex].exercises[exerciseIndex].supersetID = nil
            state.training.templates[templateIndex].version += 1
        }
    }

    func appendExercise(_ exercise: ExerciseDefinition, toTemplate id: UUID) {
        transact { state in
            guard let index = state.training.templates.firstIndex(where: { $0.id == id }) else { return }
            state.training.templates[index].exercises.append(PlannedExercise(
                exerciseID: exercise.id,
                name: exercise.name,
                muscle: exercise.group,
                equipment: exercise.equipment,
                trackingMode: exercise.trackingMode,
                primaryMuscles: exercise.primaryMuscleLabels,
                secondaryMuscles: exercise.secondary
            ))
            state.training.templates[index].version += 1
        }
    }

    func addCustomExercise(name: String, muscle: String, equipment: String, instructions: String = "", trackingMode: ExerciseTrackingMode = .weightAndReps) -> ExerciseDefinition? {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty else { return nil }
        let item = ExerciseDefinition(id: "custom-\(UUID().uuidString)", name: cleanName, group: muscle, equipment: equipment, description: instructions.trimmingCharacters(in: .whitespacesAndNewlines), isCustom: true, trackingMode: trackingMode)
        transact { $0.training.exercises.append(item) }
        return item
    }

    func startWorkout(_ template: WorkoutTemplate) {
        guard state.training.activeSession == nil, !template.exercises.isEmpty else { return }
        let now = Date()
        let originProgram = state.training.activeProgram
        let scheduledTemplateID = originProgram?.scheduledTemplate(in: state.training.templates)?.id
        let isScheduled = scheduledTemplateID == template.id
        let exerciseRows = template.exercises.map { planned in
            WorkoutExercise(
                exerciseID: planned.exerciseID,
                name: planned.name,
                muscle: planned.muscle,
                equipment: planned.equipment,
                sets: planned.sets.map { WorkoutSet(reps: $0.reps, kind: $0.kind) },
                supersetID: planned.supersetID,
                restSeconds: planned.restSeconds,
                trackingMode: planned.trackingMode ?? state.training.exercises.first(where: { $0.id == planned.exerciseID })?.trackingMode,
                primaryMuscles: planned.primaryMuscles,
                secondaryMuscles: planned.secondaryMuscles
            )
        }
        let session = WorkoutSession(
            templateID: template.id,
            templateName: template.name,
            templateVersion: template.version,
            localDate: LocalDay.string(now),
            startedAt: now,
            exercises: exerciseRows,
            restTimer: WorkoutRestTimer(),
            programID: originProgram?.id,
            scheduledTemplateID: scheduledTemplateID,
            wasScheduledWorkout: isScheduled,
            targetMuscleIDs: template.targetMuscleIDs
        )
        transact { state in
            state.training.activeSession = session
            var journal = state.dailyJournal ?? DailyJournal()
            journal.plans[LocalDay.string(now)] = DailyPlan(intention: .training, templateID: template.id)
            state.dailyJournal = journal
        }
        guard state.training.activeSession?.id == session.id else { return }
        if publishesIntegrations { WorkoutActivityController.shared.start(session: session) }
        if publishesIntegrations { WatchBridge.shared.send(state: state) }
    }

    func startQuickWorkout() {
        guard state.training.activeSession == nil else { return }
        let session = WorkoutSession(templateName: "Workout", templateVersion: 1, localDate: LocalDay.string(), startedAt: .now, exercises: [], restTimer: WorkoutRestTimer())
        transact { $0.training.activeSession = session }
        guard state.training.activeSession?.id == session.id else { return }
        if publishesIntegrations { WorkoutActivityController.shared.start(session: session) }
    }

    func addExerciseToActive(_ exercise: ExerciseDefinition) {
        guard state.training.activeSession != nil else { return }
        transact { state in
            state.training.activeSession?.exercises.append(WorkoutExercise(
                exerciseID: exercise.id,
                name: exercise.name,
                muscle: exercise.group,
                equipment: exercise.equipment,
                sets: (0..<3).map { _ in WorkoutSet() },
                restSeconds: nil,
                trackingMode: exercise.trackingMode,
                primaryMuscles: exercise.primaryMuscleLabels,
                secondaryMuscles: exercise.secondary
            ))
        }
    }

    @discardableResult
    func replaceUnstartedActiveExercise(_ exerciseID: UUID, with exercise: ExerciseDefinition) -> Bool {
        guard let session = state.training.activeSession,
              let row = session.exercises.first(where: { $0.id == exerciseID }),
              row.hasStarted != true,
              row.sets.allSatisfy({ !$0.completed && $0.weightKg == nil && $0.durationSeconds == nil && $0.distanceMeters == nil }) else { return false }
        transact { state in
            guard let sessionIndex = state.training.activeSession?.exercises.firstIndex(where: { $0.id == exerciseID }) else { return }
            state.training.activeSession?.exercises[sessionIndex].exerciseID = exercise.id
            state.training.activeSession?.exercises[sessionIndex].name = exercise.name
            state.training.activeSession?.exercises[sessionIndex].muscle = exercise.group
            state.training.activeSession?.exercises[sessionIndex].equipment = exercise.equipment
            state.training.activeSession?.exercises[sessionIndex].trackingMode = exercise.trackingMode
            state.training.activeSession?.exercises[sessionIndex].primaryMuscles = exercise.primaryMuscleLabels
            state.training.activeSession?.exercises[sessionIndex].secondaryMuscles = exercise.secondary
        }
        return state.training.activeSession?.exercises.contains(where: { $0.id == exerciseID && $0.exerciseID == exercise.id }) == true
    }

    func addSet(toExercise exerciseID: UUID) {
        transact { state in
            guard let index = state.training.activeSession?.exercises.firstIndex(where: { $0.id == exerciseID }) else { return }
            let previous = state.training.activeSession?.exercises[index].sets.last
            state.training.activeSession?.exercises[index].sets.append(WorkoutSet(weightKg: previous?.weightKg, reps: previous?.reps ?? 8, durationSeconds: previous?.durationSeconds, distanceMeters: previous?.distanceMeters))
        }
    }

    func updateSet(exerciseID: UUID, setID: UUID, weightKg: Double?, reps: Int) {
        transact { state in
            guard let exerciseIndex = state.training.activeSession?.exercises.firstIndex(where: { $0.id == exerciseID }),
                  let setIndex = state.training.activeSession?.exercises[exerciseIndex].sets.firstIndex(where: { $0.id == setID }) else { return }
            state.training.activeSession?.exercises[exerciseIndex].sets[setIndex].weightKg = weightKg
            state.training.activeSession?.exercises[exerciseIndex].sets[setIndex].reps = max(0, reps)
            state.training.activeSession?.exercises[exerciseIndex].hasStarted = true
        }
    }

    func updateSetDuration(exerciseID: UUID, setID: UUID, seconds: Int?) {
        transact { state in
            guard let exerciseIndex = state.training.activeSession?.exercises.firstIndex(where: { $0.id == exerciseID }),
                  let setIndex = state.training.activeSession?.exercises[exerciseIndex].sets.firstIndex(where: { $0.id == setID }) else { return }
            state.training.activeSession?.exercises[exerciseIndex].sets[setIndex].durationSeconds = seconds.map { max(1, $0) }
            state.training.activeSession?.exercises[exerciseIndex].hasStarted = true
        }
    }

    func updateSetDistance(exerciseID: UUID, setID: UUID, weightKg: Double?, distanceMeters: Double?) {
        transact { state in
            guard let exerciseIndex = state.training.activeSession?.exercises.firstIndex(where: { $0.id == exerciseID }),
                  let setIndex = state.training.activeSession?.exercises[exerciseIndex].sets.firstIndex(where: { $0.id == setID }) else { return }
            state.training.activeSession?.exercises[exerciseIndex].sets[setIndex].weightKg = weightKg.flatMap { $0 > 0 ? $0 : nil }
            state.training.activeSession?.exercises[exerciseIndex].sets[setIndex].distanceMeters = distanceMeters.flatMap { $0 > 0 ? $0 : nil }
            state.training.activeSession?.exercises[exerciseIndex].hasStarted = true
        }
    }

    @discardableResult
    func acceptProgressionSuggestion(exerciseID: UUID, weightKg: Double) -> Bool {
        guard weightKg > 0,
              let exercise = state.training.activeSession?.exercises.first(where: { $0.id == exerciseID }),
              (exercise.trackingMode ?? .weightAndReps) == .weightAndReps,
              exercise.sets.allSatisfy({ !$0.completed && $0.weightKg == nil }) else { return false }
        transact { state in
            guard let index = state.training.activeSession?.exercises.firstIndex(where: { $0.id == exerciseID }),
                  var exercises = state.training.activeSession?.exercises else { return }
            for setIndex in exercises[index].sets.indices { exercises[index].sets[setIndex].weightKg = weightKg }
            state.training.activeSession?.exercises = exercises
        }
        return state.training.activeSession?.exercises.first(where: { $0.id == exerciseID })?.sets.allSatisfy { $0.weightKg == weightKg } == true
    }

    func declineProgressionSuggestion(exerciseID: UUID) {
        transact { state in
            guard var session = state.training.activeSession else { return }
            var dismissed = session.declinedProgressionExerciseIDs ?? []
            guard !dismissed.contains(exerciseID) else { return }
            dismissed.append(exerciseID)
            session.declinedProgressionExerciseIDs = dismissed
            state.training.activeSession = session
        }
    }

    func toggleSet(exerciseID: UUID, setID: UUID) -> Bool {
        guard let exercise = state.training.activeSession?.exercises.first(where: { $0.id == exerciseID }),
              let set = exercise.sets.first(where: { $0.id == setID }) else { return false }
        let hasValidMeasurement: Bool
        switch exercise.trackingMode ?? .weightAndReps {
        case .weightAndReps: hasValidMeasurement = (set.weightKg ?? 0) > 0 && set.reps > 0
        case .repsOnly: hasValidMeasurement = set.reps > 0
        case .duration: hasValidMeasurement = (set.durationSeconds ?? 0) > 0
        case .weightAndDistance: hasValidMeasurement = (set.weightKg ?? 0) > 0 && (set.distanceMeters ?? 0) > 0
        }
        guard set.completed || hasValidMeasurement else { return false }
        let isCompleting = !set.completed
        let setIndex = exercise.sets.firstIndex(where: { $0.id == setID })
        transact { state in
            guard let exerciseIndex = state.training.activeSession?.exercises.firstIndex(where: { $0.id == exerciseID }),
                  let setIndex = state.training.activeSession?.exercises[exerciseIndex].sets.firstIndex(where: { $0.id == setID }) else { return }
            state.training.activeSession?.exercises[exerciseIndex].sets[setIndex].completed.toggle()
            state.training.activeSession?.exercises[exerciseIndex].hasStarted = true
        }
        guard state.training.activeSession?.exercises.first(where: { $0.id == exerciseID })?.sets.first(where: { $0.id == setID })?.completed == !set.completed else { return false }
        if isCompleting, let setIndex, shouldStartRestTimer(after: exerciseID, setIndex: setIndex),
           let changedExercise = state.training.activeSession?.exercises.first(where: { $0.id == exerciseID }) {
            transact { state in
                var timer = state.training.activeSession?.restTimer ?? WorkoutRestTimer()
                timer.start(seconds: changedExercise.restSeconds)
                state.training.activeSession?.restTimer = timer
            }
        }
        if publishesIntegrations { if let active = state.training.activeSession { WorkoutActivityController.shared.update(session: active) } }
        if publishesIntegrations { WatchBridge.shared.send(state: state) }
        return true
    }

    func pauseRestTimer() {
        transact { state in
            var timer = state.training.activeSession?.restTimer ?? WorkoutRestTimer()
            timer.pause()
            state.training.activeSession?.restTimer = timer
        }
    }

    func resumeRestTimer() {
        guard state.training.activeSession?.pausedAt == nil else { return }
        transact { state in
            guard state.training.activeSession?.pausedAt == nil else { return }
            var timer = state.training.activeSession?.restTimer ?? WorkoutRestTimer()
            timer.resume()
            state.training.activeSession?.restTimer = timer
        }
    }

    func updateWorkoutNotes(_ notes: String) {
        transact { $0.training.activeSession?.notes = notes }
    }

    func updateExerciseNotes(_ notes: String, exerciseID: UUID) {
        transact { state in
            guard let index = state.training.activeSession?.exercises.firstIndex(where: { $0.id == exerciseID }) else { return }
            state.training.activeSession?.exercises[index].notes = notes
        }
    }

    func addFifteenSecondsToRestTimer() {
        transact { state in
            var timer = state.training.activeSession?.restTimer ?? WorkoutRestTimer()
            timer.addFifteenSeconds()
            state.training.activeSession?.restTimer = timer
        }
    }

    func subtractFifteenSecondsFromRestTimer() {
        guard state.training.activeSession != nil else { return }
        transact { state in
            var timer = state.training.activeSession?.restTimer ?? WorkoutRestTimer()
            timer.subtractFifteenSeconds()
            state.training.activeSession?.restTimer = timer
        }
    }

    func skipRestTimer() {
        transact { state in
            var timer = state.training.activeSession?.restTimer ?? WorkoutRestTimer()
            timer.skip()
            state.training.activeSession?.restTimer = timer
        }
    }

    func setWorkoutRestDuration(_ seconds: Int) {
        transact { state in
            var timer = state.training.activeSession?.restTimer ?? WorkoutRestTimer()
            timer.setBaseDuration(seconds)
            state.training.activeSession?.restTimer = timer
        }
    }

    func finishWorkout(confirmIncomplete: Bool) -> Int {
        guard var session = state.training.activeSession, !session.exercises.isEmpty else { return 0 }
        let incomplete = session.exercises.flatMap(\.sets).filter { !$0.completed }.count
        guard incomplete == 0 || confirmIncomplete else { return incomplete }
        let finishedAt = Date.now
        if let pausedAt = session.pausedAt { session.pausedSeconds += finishedAt.timeIntervalSince(pausedAt) }
        session.finishedAt = finishedAt
        session.pausedAt = nil
        transact { state in
            state.training.completedSessions.append(session)
            state.training.activeSession = nil
            if let programID = session.programID,
               session.wasScheduledWorkout == true,
               let programIndex = state.training.programs?.firstIndex(where: { $0.id == programID }),
               let expectedID = session.scheduledTemplateID,
               state.training.programs?[programIndex].scheduledTemplate(in: state.training.templates)?.id == expectedID,
               let count = state.training.programs?[programIndex].templateIDs.count,
               count > 0 {
                let nextRotation = ((state.training.programs?[programIndex].rotationIndex ?? 0) + 1) % count
                state.training.programs?[programIndex].rotationIndex = nextRotation
                if state.training.activeProgramID == programID { state.training.rotationIndex = nextRotation }
            } else if session.programID == nil,
                      session.wasScheduledWorkout == nil,
                      let templateID = session.templateID,
                      let programIndex = state.training.programs?.firstIndex(where: { $0.templateIDs.contains(templateID) }),
                      state.training.programs?[programIndex].scheduledTemplate(in: state.training.templates)?.id == templateID,
                      let count = state.training.programs?[programIndex].templateIDs.count,
                      count > 0 {
                let nextRotation = ((state.training.programs?[programIndex].rotationIndex ?? 0) + 1) % count
                state.training.programs?[programIndex].rotationIndex = nextRotation
                if state.training.activeProgramID == state.training.programs?[programIndex].id { state.training.rotationIndex = nextRotation }
            }
        }
        guard state.training.activeSession == nil else { return -2 }
        if publishesIntegrations { WorkoutActivityController.shared.finish(session: session) }
        if publishesIntegrations { WatchBridge.shared.send(state: state) }
        return -1
    }

    func updateCompletedWorkoutSet(sessionID: UUID, exerciseID: UUID, setID: UUID, weightKg: Double?, reps: Int, completed: Bool, durationSeconds: Int? = nil, distanceMeters: Double? = nil) {
        transact { state in
            guard let sessionIndex = state.training.completedSessions.firstIndex(where: { $0.id == sessionID && $0.deletedAt == nil }),
                  let exerciseIndex = state.training.completedSessions[sessionIndex].exercises.firstIndex(where: { $0.id == exerciseID }),
                  let setIndex = state.training.completedSessions[sessionIndex].exercises[exerciseIndex].sets.firstIndex(where: { $0.id == setID }) else { return }
            state.training.completedSessions[sessionIndex].exercises[exerciseIndex].sets[setIndex].weightKg = weightKg.flatMap { $0 > 0 ? $0 : nil }
            state.training.completedSessions[sessionIndex].exercises[exerciseIndex].sets[setIndex].reps = max(0, reps)
            state.training.completedSessions[sessionIndex].exercises[exerciseIndex].sets[setIndex].completed = completed
            state.training.completedSessions[sessionIndex].exercises[exerciseIndex].sets[setIndex].durationSeconds = durationSeconds
            state.training.completedSessions[sessionIndex].exercises[exerciseIndex].sets[setIndex].distanceMeters = distanceMeters
        }
    }

    func updateCompletedWorkoutNotes(sessionID: UUID, notes: String) {
        transact { state in
            guard let index = state.training.completedSessions.firstIndex(where: { $0.id == sessionID && $0.deletedAt == nil }) else { return }
            state.training.completedSessions[index].notes = notes
        }
    }

    func updateCompletedExerciseNotes(sessionID: UUID, exerciseID: UUID, notes: String) {
        transact { state in
            guard let sessionIndex = state.training.completedSessions.firstIndex(where: { $0.id == sessionID && $0.deletedAt == nil }),
                  let exerciseIndex = state.training.completedSessions[sessionIndex].exercises.firstIndex(where: { $0.id == exerciseID }) else { return }
            state.training.completedSessions[sessionIndex].exercises[exerciseIndex].notes = notes
        }
    }

    func deleteCompletedWorkout(_ id: UUID, at date: Date = .now) {
        transact { state in
            guard let index = state.training.completedSessions.firstIndex(where: { $0.id == id && $0.deletedAt == nil }) else { return }
            state.training.completedSessions[index].deletedAt = date
        }
    }

    @discardableResult
    func restoreDeletedWorkout(_ id: UUID, at date: Date = .now) -> Bool {
        guard let session = state.training.completedSessions.first(where: { $0.id == id }),
              let deletedAt = session.deletedAt,
              date.timeIntervalSince(deletedAt) >= 0,
              date.timeIntervalSince(deletedAt) < 30 * 24 * 60 * 60 else { return false }
        transact { state in
            guard let index = state.training.completedSessions.firstIndex(where: { $0.id == id }) else { return }
            state.training.completedSessions[index].deletedAt = nil
        }
        return state.training.completedSessions.first(where: { $0.id == id })?.deletedAt == nil
    }

    func permanentlyDeleteWorkout(_ id: UUID) {
        transact { $0.training.completedSessions.removeAll { $0.id == id && $0.deletedAt != nil } }
    }

    func purgeExpiredDeletedWorkouts(asOf date: Date = .now) {
        transact { state in _ = Self.purgeExpiredWorkoutRecords(&state.training, asOf: date) }
    }

    func discardWorkout() {
        guard state.training.activeSession != nil else { return }
        transact { $0.training.activeSession = nil }
        if publishesIntegrations { WorkoutActivityController.shared.cancel() }
        if publishesIntegrations { WatchBridge.shared.send(state: state) }
    }

    func pauseWorkout() {
        transact { state in
            guard state.training.activeSession?.pausedAt == nil else { return }
            state.training.activeSession?.pausedAt = .now
            var timer = state.training.activeSession?.restTimer ?? WorkoutRestTimer()
            timer.pause()
            state.training.activeSession?.restTimer = timer
        }
        if publishesIntegrations { if let session = state.training.activeSession { WorkoutActivityController.shared.update(session: session) } }
    }

    func resumeWorkout() {
        transact { state in
            guard let pausedAt = state.training.activeSession?.pausedAt else { return }
            state.training.activeSession?.pausedSeconds += Date.now.timeIntervalSince(pausedAt)
            state.training.activeSession?.pausedAt = nil
            var timer = state.training.activeSession?.restTimer ?? WorkoutRestTimer()
            timer.resume()
            state.training.activeSession?.restTimer = timer
        }
        if publishesIntegrations { if let session = state.training.activeSession { WorkoutActivityController.shared.update(session: session) } }
    }

    func addFoodDefinition(_ food: FoodDefinition) {
        guard !food.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              [food.calories, food.protein, food.carbohydrates, food.fat].allSatisfy({ $0.isFinite && $0 >= 0 }),
              food.basisAmount.isFinite, food.basisAmount > 0 else { return }
        transact { state in
            if let index = state.nutrition.foods.firstIndex(where: { $0.id == food.id }) { state.nutrition.foods[index] = food }
            else { state.nutrition.foods.append(food) }
        }
    }

    func cacheFoodDefinitions(_ foods: [FoodDefinition]) {
        let valid = foods.filter {
            !$0.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
            $0.basisAmount.isFinite && $0.basisAmount > 0 &&
            [$0.calories, $0.protein, $0.carbohydrates, $0.fat].allSatisfy { $0.isFinite && $0 >= 0 }
        }
        guard !valid.isEmpty else { return }
        transact { state in
            for food in valid {
                if let index = state.nutrition.foods.firstIndex(where: { $0.id == food.id }) {
                    // Provider refreshes cannot undo a deliberate archive or a personal edit.
                    guard state.nutrition.foods[index].archivedAt == nil, state.nutrition.foods[index].isPersonal != true else { continue }
                    state.nutrition.foods[index] = food
                }
                else { state.nutrition.foods.append(food) }
            }
        }
    }

    func setFoodFavorite(_ foodID: String, isFavorite: Bool) {
        transact { state in
            var ids = state.nutrition.favoriteFoodIDs ?? []
            ids.removeAll { $0 == foodID }
            if isFavorite { ids.append(foodID) }
            state.nutrition.favoriteFoodIDs = ids
        }
    }

    func logFood(_ food: FoodDefinition, meal: MealSlot, quantity: Double, unit: String, confirmed: Bool, date: String = LocalDay.string()) -> Bool {
        guard confirmed, let factor = food.multiplier(for: quantity, unit: unit),
              factor.isFinite, [food.calories, food.protein, food.carbohydrates, food.fat].allSatisfy({ $0.isFinite && $0 >= 0 && ($0 * factor).isFinite && $0 * factor < Double(Int.max) }) else { return false }
        let log = FoodLog(
            foodID: food.id,
            foodName: food.name,
            mealID: meal.id,
            mealName: meal.name,
            date: date,
            quantity: quantity,
            unit: unit,
            calories: food.calories * factor,
            protein: food.protein * factor,
            carbohydrates: food.carbohydrates * factor,
            fat: food.fat * factor,
            confirmedAt: .now
        )
        transact { state in
            if !state.nutrition.meals.contains(where: { $0.id == meal.id }) && !(state.nutrition.archivedMeals ?? []).contains(where: { $0.id == meal.id }) {
                state.nutrition.meals.append(meal)
            }
            state.nutrition.logs.append(log)
            if !state.nutrition.foods.contains(where: { $0.id == food.id }) { state.nutrition.foods.append(food) }
        }
        return state.nutrition.logs.contains { $0.id == log.id && $0.deletedAt == nil }
    }

    func updateFoodLog(_ id: UUID, foodName: String, mealID: UUID, mealName: String, quantity: Double, unit: String, calories: Double, protein: Double, carbohydrates: Double, fat: Double, date: String) -> Bool {
        let name = foodName.trimmingCharacters(in: .whitespacesAndNewlines)
        let values = [quantity, calories, protein, carbohydrates, fat]
        guard !name.isEmpty, quantity.isFinite, quantity > 0,
              values.dropFirst().allSatisfy({ $0.isFinite && $0 >= 0 }) else { return false }
        transact { state in
            guard let index = state.nutrition.logs.firstIndex(where: { $0.id == id && $0.deletedAt == nil }) else { return }
            state.nutrition.logs[index].foodName = name
            state.nutrition.logs[index].mealID = mealID
            state.nutrition.logs[index].mealName = mealName
            state.nutrition.logs[index].quantity = quantity
            state.nutrition.logs[index].unit = unit
            state.nutrition.logs[index].calories = calories
            state.nutrition.logs[index].protein = protein
            state.nutrition.logs[index].carbohydrates = carbohydrates
            state.nutrition.logs[index].fat = fat
            state.nutrition.logs[index].date = date
        }
        return state.nutrition.logs.first(where: { $0.id == id })?.foodName == name
    }

    func addMeal(name: String) {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        transact { $0.nutrition.meals.append(MealSlot(name: clean)) }
    }

    var nextMealName: String {
        let names = Set((state.nutrition.meals + (state.nutrition.archivedMeals ?? [])).map { $0.name.lowercased() })
        var number = 1
        while names.contains("meal \(number)") { number += 1 }
        return "Meal \(number)"
    }

    func removeMeal(_ id: UUID) {
        transact { state in
            guard let meal = state.nutrition.meals.first(where: { $0.id == id }) else { return }
            state.nutrition.meals.removeAll { $0.id == id }
            if !(state.nutrition.archivedMeals ?? []).contains(where: { $0.id == id }) {
                state.nutrition.archivedMeals = (state.nutrition.archivedMeals ?? []) + [meal]
            }
        }
    }

    func restoreMeal(_ id: UUID) {
        transact { state in
            guard let meal = state.nutrition.archivedMeals?.first(where: { $0.id == id }), !state.nutrition.meals.contains(where: { $0.id == id }) else { return }
            state.nutrition.meals.append(meal)
            state.nutrition.archivedMeals?.removeAll { $0.id == id }
        }
    }

    func renameMeal(_ id: UUID, name: String) {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        transact { state in
            guard let index = state.nutrition.meals.firstIndex(where: { $0.id == id }) else { return }
            state.nutrition.meals[index].name = clean
        }
    }

    func makeRecipeIngredient(food: FoodDefinition, quantity: Double, unit: String) -> FoodRecipeIngredient? {
        guard let factor = food.multiplier(for: quantity, unit: unit) else { return nil }
        return FoodRecipeIngredient(foodID: food.id, foodName: food.name, amount: quantity, unit: unit,
            calories: food.calories * factor, protein: food.protein * factor,
            carbohydrates: food.carbohydrates * factor, fat: food.fat * factor)
    }

    @discardableResult
    func saveRecipe(name: String, ingredients: [FoodRecipeIngredient], yieldAmount: Double, yieldUnit: String, id: String? = nil) -> String? {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty, !ingredients.isEmpty, yieldAmount.isFinite, yieldAmount > 0,
              ["servings", "g"].contains(yieldUnit) else { return nil }
        let recipeID = id ?? "recipe-\(UUID().uuidString)"
        let recipe = FoodRecipe(id: recipeID, name: clean, ingredients: ingredients, yieldAmount: yieldAmount, yieldUnit: yieldUnit)
        transact { state in
            var recipes = state.nutrition.recipes ?? []
            if let index = recipes.firstIndex(where: { $0.id == recipeID }) { recipes[index] = recipe }
            else { recipes.append(recipe) }
            state.nutrition.recipes = recipes
        }
        return state.nutrition.recipes?.first(where: { $0.id == recipeID })?.id
    }

    func foodDefinition(for recipe: FoodRecipe) -> FoodDefinition {
        let total = recipe.total
        return FoodDefinition(id: recipe.id, name: recipe.name, basisAmount: 1, basisUnit: recipe.yieldUnit,
            calories: (total.calories ?? 0) / recipe.yieldAmount,
            protein: (total.protein ?? 0) / recipe.yieldAmount,
            carbohydrates: (total.carbohydrates ?? 0) / recipe.yieldAmount,
            fat: (total.fat ?? 0) / recipe.yieldAmount,
            source: "Saved Logbook recipe", isPersonal: true)
    }

    func deleteRecipe(_ id: String, at date: Date = .now) {
        transact { state in
            guard let index = state.nutrition.recipes?.firstIndex(where: { $0.id == id && $0.deletedAt == nil }) else { return }
            state.nutrition.recipes?[index].deletedAt = date
        }
    }

    func recentlyDeletedRecipes(asOf date: Date = .now) -> [FoodRecipe] {
        (state.nutrition.recipes ?? []).filter { recipe in
            guard let deletedAt = recipe.deletedAt else { return false }
            let age = date.timeIntervalSince(deletedAt)
            return age >= 0 && age < 30 * 24 * 60 * 60
        }.sorted { ($0.deletedAt ?? .distantPast) > ($1.deletedAt ?? .distantPast) }
    }

    @discardableResult
    func restoreDeletedRecipe(_ id: String, at date: Date = .now) -> Bool {
        guard let recipe = state.nutrition.recipes?.first(where: { $0.id == id }), let deletedAt = recipe.deletedAt,
              date.timeIntervalSince(deletedAt) >= 0, date.timeIntervalSince(deletedAt) < 30 * 24 * 60 * 60 else { return false }
        transact { state in
            guard let index = state.nutrition.recipes?.firstIndex(where: { $0.id == id }) else { return }
            state.nutrition.recipes?[index].deletedAt = nil
        }
        return state.nutrition.recipes?.first(where: { $0.id == id })?.deletedAt == nil
    }

    func permanentlyDeleteRecipe(_ id: String) {
        transact { $0.nutrition.recipes?.removeAll { $0.id == id && $0.deletedAt != nil } }
    }

    func copyMeals(from sourceDate: String, to destinationDate: String, mealName: String? = nil, replaceMatchingMeals: Bool) -> Int {
        guard sourceDate != destinationDate else { return 0 }
        let sourceLogs = state.nutrition.logs.filter { $0.date == sourceDate && $0.deletedAt == nil && (mealName == nil || $0.mealName == mealName) }
        guard !sourceLogs.isEmpty else { return 0 }
        transact { state in
            let matchingNames = Set(sourceLogs.map(\.mealName))
            if replaceMatchingMeals {
                for index in state.nutrition.logs.indices where state.nutrition.logs[index].date == destinationDate &&
                    state.nutrition.logs[index].deletedAt == nil && matchingNames.contains(state.nutrition.logs[index].mealName) {
                    state.nutrition.logs[index].deletedAt = .now
                }
            }
            for source in sourceLogs {
                var copy = source
                copy.id = UUID()
                copy.date = destinationDate
                copy.confirmedAt = .now
                copy.deletedAt = nil
                state.nutrition.logs.append(copy)
            }
        }
        return sourceLogs.count
    }

    func publishDailyCheckInSnapshot() {
        guard publishesIntegrations else { return }
        do {
            try DailyCheckInSnapshot.save(.make(state: state), directory: repository.url.deletingLastPathComponent())
            for kind in ["LogbookDailyCheckInWidget"] + LockScreenCheckInMetric.allCases.map(\.widgetKind) { WidgetCenter.shared.reloadTimelines(ofKind: kind) }
        } catch {
            // The authoritative records were already saved; never roll them back
            // or expose health details in a log because a derived snapshot failed.
            persistenceError = "Daily Check-In widget could not refresh. Your records remain saved. Open Logbook to retry."
        }
    }

    func consumeWidgetWaterActions() {
        guard canEdit else { return }
        let inbox = WidgetWaterInbox(directory: repository.url.deletingLastPathComponent().appendingPathComponent("WidgetWaterActions", isDirectory: true))
        do {
            let pending = try inbox.pending()
            guard !pending.isEmpty else { return }
            transact { state in state = WidgetWaterInbox.project(pending, onto: state) }
            // A failed save never publishes candidate state, so its events remain recoverable.
            for item in pending where state.nutrition.water.contains(where: { $0.id == item.log.id }) {
                try inbox.acknowledge(item)
            }
            if publishesIntegrations { WidgetCenter.shared.reloadAllTimelines() }
        } catch {
            persistenceError = "Queued widget water could not be applied. Your existing records and unprocessed actions were preserved. \(error.localizedDescription)"
        }
    }

    func addWater(_ milliliters: Int, date: String = LocalDay.string()) {
        guard (1...5000).contains(milliliters) else { return }
        transact { $0.nutrition.water.append(WaterLog(date: date, milliliters: milliliters)) }
    }

    func setWaterGoal(_ milliliters: Int?) {
        guard milliliters == nil || (1...10000).contains(milliliters!) else { return }
        transact { $0.nutrition.waterGoalMilliliters = milliliters }
    }

    func updateWaterLog(_ id: UUID, milliliters: Int, date: String) -> Bool {
        guard (1...5000).contains(milliliters) else { return false }
        transact { state in
            guard let index = state.nutrition.water.firstIndex(where: { $0.id == id && $0.deletedAt == nil }) else { return }
            state.nutrition.water[index].milliliters = milliliters
            state.nutrition.water[index].date = date
        }
        return state.nutrition.water.first(where: { $0.id == id && $0.deletedAt == nil })?.milliliters == milliliters
    }

    /// A receipt identifies a persisted deletion operation, so Undo cannot restore a
    /// subsequently edited, moved, restored or deleted entry by accident.
    struct FoodDeletionReceipt: Equatable {
        let logs: [FoodLog]
        let operationID: UUID
    }

    @discardableResult
    func deleteFoodEntries(_ ids: Set<UUID>, on day: String, at timestamp: Date = .now) -> FoodDeletionReceipt? {
        let selected = state.nutrition.logs.filter { ids.contains($0.id) && $0.date == day && $0.deletedAt == nil }
        guard !selected.isEmpty else { return nil }
        let operationID = UUID()
        let selectedIDs = Set(selected.map(\.id))
        transact { candidate in
            for index in candidate.nutrition.logs.indices where selectedIDs.contains(candidate.nutrition.logs[index].id) {
                candidate.nutrition.logs[index].deletedAt = timestamp
                candidate.nutrition.logs[index].deletionOperationID = operationID
            }
        }
        let tombstones = selected.map { original in
            var deleted = original
            deleted.deletedAt = timestamp
            deleted.deletionOperationID = operationID
            return deleted
        }
        guard tombstones.allSatisfy({ state.nutrition.logs.contains($0) }) else { return nil }
        return FoodDeletionReceipt(logs: tombstones, operationID: operationID)
    }

    @discardableResult
    func deleteLoggedMeal(_ mealID: UUID, on day: String, at timestamp: Date = .now) -> FoodDeletionReceipt? {
        let ids = Set(state.nutrition.logs.filter { $0.mealID == mealID && $0.date == day && $0.deletedAt == nil }.map(\.id))
        return deleteFoodEntries(ids, on: day, at: timestamp)
    }

    @discardableResult
    func undoFoodDeletion(_ receipt: FoodDeletionReceipt) -> Bool {
        guard !receipt.logs.isEmpty, receipt.logs.allSatisfy({ deleted in
            state.nutrition.logs.contains { $0.id == deleted.id && $0.date == deleted.date && $0.deletedAt != nil && $0.deletionOperationID == receipt.operationID }
        }) else { return false }
        let ids = Set(receipt.logs.map(\.id))
        transact { candidate in
            for index in candidate.nutrition.logs.indices where ids.contains(candidate.nutrition.logs[index].id) {
                candidate.nutrition.logs[index].deletedAt = nil
                candidate.nutrition.logs[index].deletionOperationID = nil
            }
        }
        return receipt.logs.allSatisfy { deleted in
            state.nutrition.logs.contains { $0.id == deleted.id && $0.date == deleted.date && $0.deletedAt == nil && $0.deletionOperationID == nil }
        }
    }

    @discardableResult
    func moveFoodEntry(_ id: UUID, on day: String, to mealID: UUID) -> Bool {
        guard let meal = state.nutrition.meals.first(where: { $0.id == mealID }),
              state.nutrition.logs.contains(where: { $0.id == id && $0.date == day && $0.deletedAt == nil }) else { return false }
        transact { candidate in
            guard let index = candidate.nutrition.logs.firstIndex(where: { $0.id == id && $0.date == day && $0.deletedAt == nil }) else { return }
            candidate.nutrition.logs[index].mealID = meal.id
            candidate.nutrition.logs[index].mealName = meal.name
        }
        return state.nutrition.logs.contains { $0.id == id && $0.date == day && $0.deletedAt == nil && $0.mealID == mealID }
    }

    func deleteFoodLog(_ id: UUID, at date: Date = .now) {
        transact { state in
            guard let index = state.nutrition.logs.firstIndex(where: { $0.id == id && $0.deletedAt == nil }) else { return }
            state.nutrition.logs[index].deletedAt = date
            state.nutrition.logs[index].deletionOperationID = UUID()
        }
    }

    func recentlyDeletedFoodLogs(asOf date: Date = .now) -> [FoodLog] {
        state.nutrition.logs.filter { log in
            guard let deletedAt = log.deletedAt else { return false }
            let age = date.timeIntervalSince(deletedAt)
            return age >= 0 && age < 30 * 24 * 60 * 60
        }.sorted { ($0.deletedAt ?? .distantPast) > ($1.deletedAt ?? .distantPast) }
    }

    @discardableResult
    func restoreDeletedFoodLog(_ id: UUID, at date: Date = .now) -> Bool {
        guard let log = state.nutrition.logs.first(where: { $0.id == id }),
              let deletedAt = log.deletedAt,
              date.timeIntervalSince(deletedAt) >= 0,
              date.timeIntervalSince(deletedAt) < 30 * 24 * 60 * 60 else { return false }
        transact { state in
            guard let index = state.nutrition.logs.firstIndex(where: { $0.id == id }) else { return }
            state.nutrition.logs[index].deletedAt = nil
            state.nutrition.logs[index].deletionOperationID = nil
        }
        return state.nutrition.logs.first(where: { $0.id == id })?.deletedAt == nil
    }

    func permanentlyDeleteFoodLog(_ id: UUID) {
        transact { $0.nutrition.logs.removeAll { $0.id == id && $0.deletedAt != nil } }
    }

    func purgeExpiredFoodLogs(asOf date: Date = .now) {
        transact { state in _ = Self.purgeExpiredFoodRecords(&state.nutrition, asOf: date) }
    }

    func removeWater(_ id: UUID, at date: Date = .now) {
        transact { state in
            guard let index = state.nutrition.water.firstIndex(where: { $0.id == id && $0.deletedAt == nil }) else { return }
            state.nutrition.water[index].deletedAt = date
        }
    }

    func recentlyDeletedWaterLogs(asOf date: Date = .now) -> [WaterLog] {
        state.nutrition.water.filter { log in
            guard let deletedAt = log.deletedAt else { return false }
            let age = date.timeIntervalSince(deletedAt)
            return age >= 0 && age < 30 * 24 * 60 * 60
        }.sorted { ($0.deletedAt ?? .distantPast) > ($1.deletedAt ?? .distantPast) }
    }

    @discardableResult
    func restoreDeletedWaterLog(_ id: UUID, at date: Date = .now) -> Bool {
        guard let log = state.nutrition.water.first(where: { $0.id == id }), let deletedAt = log.deletedAt,
              date.timeIntervalSince(deletedAt) >= 0, date.timeIntervalSince(deletedAt) < 30 * 24 * 60 * 60 else { return false }
        transact { state in
            guard let index = state.nutrition.water.firstIndex(where: { $0.id == id }) else { return }
            state.nutrition.water[index].deletedAt = nil
        }
        return state.nutrition.water.first(where: { $0.id == id })?.deletedAt == nil
    }

    func permanentlyDeleteWaterLog(_ id: UUID) {
        transact { $0.nutrition.water.removeAll { $0.id == id && $0.deletedAt != nil } }
    }

    @discardableResult
    func addSleep(
        bedtime: Date,
        wakeTime: Date,
        manualMinutes: Int? = nil,
        isNap: Bool = false,
        qualityRating: Int? = nil,
        confirmedReplace: Bool = false,
        durationOnly: Bool = false
    ) -> Bool {
        guard wakeTime > bedtime,
              !durationOnly || manualMinutes != nil,
              manualMinutes == nil || manualMinutes! > 0,
              qualityRating == nil || (1...5).contains(qualityRating!) else { return false }
        let key = LocalDay.string(wakeTime)
        var log = SleepLog(wakeDate: key, bedtime: bedtime, wakeTime: wakeTime, manualMinutes: manualMinutes, isNap: isNap, qualityRating: qualityRating)
        if durationOnly { log.durationOnly = true }
        let existingMain = state.checkins.sleep.first { $0.deletedAt == nil && !$0.isNap && $0.wakeDate == key }
        guard isNap || confirmedReplace || existingMain == nil else { return false }
        transact { state in
            if !isNap, confirmedReplace {
                for index in state.checkins.sleep.indices where state.checkins.sleep[index].deletedAt == nil && !state.checkins.sleep[index].isNap && state.checkins.sleep[index].wakeDate == key {
                    state.checkins.sleep[index].deletedAt = .now
                }
            }
            state.checkins.sleep.append(log)
        }
        return state.checkins.sleep.contains(where: { $0.id == log.id })
    }

    @discardableResult
    func updateSleep(
        _ id: UUID,
        bedtime: Date,
        wakeTime: Date,
        manualMinutes: Int? = nil,
        isNap: Bool = false,
        qualityRating: Int? = nil
    ) -> Bool {
        guard wakeTime > bedtime,
              manualMinutes == nil || manualMinutes! > 0,
              qualityRating == nil || (1...5).contains(qualityRating!),
              let original = state.checkins.sleep.first(where: { $0.id == id && $0.deletedAt == nil }) else { return false }
        let wakeDate = LocalDay.string(wakeTime)
        if !isNap, state.checkins.sleep.contains(where: { $0.id != id && $0.deletedAt == nil && !$0.isNap && $0.wakeDate == wakeDate }) { return false }
        transact { state in
            guard let index = state.checkins.sleep.firstIndex(where: { $0.id == id }) else { return }
            state.checkins.sleep[index] = SleepLog(id: original.id, wakeDate: wakeDate, bedtime: bedtime, wakeTime: wakeTime, manualMinutes: manualMinutes, isNap: isNap, qualityRating: qualityRating)
        }
        return state.checkins.sleep.contains(where: { $0.id == id && $0.deletedAt == nil })
    }

    func deleteSleep(_ id: UUID, at date: Date = .now) {
        transact { state in
            guard let index = state.checkins.sleep.firstIndex(where: { $0.id == id && $0.deletedAt == nil }) else { return }
            state.checkins.sleep[index].deletedAt = date
        }
    }

    func permanentlyDeleteSleep(_ id: UUID) {
        transact { state in state.checkins.sleep.removeAll { $0.id == id && $0.deletedAt != nil } }
    }

    @discardableResult
    func restoreDeletedSleep(_ id: UUID, at date: Date = .now) -> Bool {
        guard let record = state.checkins.sleep.first(where: { $0.id == id }),
              let deletedAt = record.deletedAt,
              date.timeIntervalSince(deletedAt) >= 0,
              date.timeIntervalSince(deletedAt) < 30 * 24 * 60 * 60 else { return false }
        if !record.isNap && state.checkins.sleep.contains(where: { $0.id != id && $0.deletedAt == nil && !$0.isNap && $0.wakeDate == record.wakeDate }) { return false }
        transact { state in
            guard let index = state.checkins.sleep.firstIndex(where: { $0.id == id }) else { return }
            state.checkins.sleep[index].deletedAt = nil
        }
        return state.checkins.sleep.first(where: { $0.id == id })?.deletedAt == nil
    }

    @discardableResult
    func addWeight(_ value: Double, unit: String = "kg", date: Date = .now, confirmedReplace: Bool = false) -> Bool {
        guard value.isFinite, value > 0, unit == "kg" || unit == "lb" else { return false }
        let key = LocalDay.string(date)
        let kg = unit == "lb" ? value / 2.2046226218 : value
        let log = WeightLog(date: key, kilograms: kg)
        let existing = state.checkins.weights.first { $0.deletedAt == nil && $0.date == key }
        guard confirmedReplace || existing == nil else { return false }
        transact { state in
            if confirmedReplace {
                for index in state.checkins.weights.indices where state.checkins.weights[index].deletedAt == nil && state.checkins.weights[index].date == key {
                    state.checkins.weights[index].deletedAt = .now
                }
            }
            state.checkins.weights.append(log)
        }
        return state.checkins.weights.contains(where: { $0.id == log.id })
    }

    @discardableResult
    func updateWeight(_ id: UUID, value: Double, unit: String = "kg", date: Date) -> Bool {
        guard value.isFinite, value > 0, unit == "kg" || unit == "lb",
              let existing = state.checkins.weights.first(where: { $0.id == id && $0.deletedAt == nil }) else { return false }
        let key = LocalDay.string(date)
        if state.checkins.weights.contains(where: { $0.id != id && $0.deletedAt == nil && $0.date == key }) { return false }
        let kg = unit == "lb" ? value / 2.2046226218 : value
        transact { state in
            guard let index = state.checkins.weights.firstIndex(where: { $0.id == id }) else { return }
            state.checkins.weights[index] = WeightLog(id: existing.id, date: key, kilograms: kg)
        }
        return state.checkins.weights.contains(where: { $0.id == id && $0.deletedAt == nil })
    }

    func deleteWeight(_ id: UUID, at date: Date = .now) {
        transact { state in
            guard let index = state.checkins.weights.firstIndex(where: { $0.id == id && $0.deletedAt == nil }) else { return }
            state.checkins.weights[index].deletedAt = date
        }
    }

    func permanentlyDeleteWeight(_ id: UUID) {
        transact { state in state.checkins.weights.removeAll { $0.id == id && $0.deletedAt != nil } }
    }

    @discardableResult
    func restoreDeletedWeight(_ id: UUID, at date: Date = .now) -> Bool {
        guard let record = state.checkins.weights.first(where: { $0.id == id }),
              let deletedAt = record.deletedAt,
              date.timeIntervalSince(deletedAt) >= 0,
              date.timeIntervalSince(deletedAt) < 30 * 24 * 60 * 60,
              !state.checkins.weights.contains(where: { $0.id != id && $0.deletedAt == nil && $0.date == record.date }) else { return false }
        transact { state in
            guard let index = state.checkins.weights.firstIndex(where: { $0.id == id }) else { return }
            state.checkins.weights[index].deletedAt = nil
        }
        return state.checkins.weights.first(where: { $0.id == id })?.deletedAt == nil
    }

    func addSupplement(name: String) {
        addSupplement(name: name, doseDescription: nil, schedule: "daily", weekdays: [])
    }

    func addSupplement(name: String, doseDescription: String?, schedule: String, weekdays: [Int]) {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let dose = doseDescription?.trimmingCharacters(in: .whitespacesAndNewlines)
        let validWeekdays = Array(Set(weekdays.filter { (1...7).contains($0) })).sorted()
        guard !clean.isEmpty, schedule == "daily" || !validWeekdays.isEmpty else { return }
        transact { $0.checkins.supplements.append(Supplement(name: clean, schedule: schedule == "daily" ? "daily" : "weekdays", weekdays: schedule == "daily" ? [] : validWeekdays, doseDescription: dose?.isEmpty == true ? nil : dose)) }
    }

    func updateSupplement(_ supplement: Supplement) {
        let name = supplement.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let dose = supplement.doseDescription?.trimmingCharacters(in: .whitespacesAndNewlines)
        let weekdays = Array(Set(supplement.weekdays.filter { (1...7).contains($0) })).sorted()
        guard !name.isEmpty, supplement.schedule == "daily" || !weekdays.isEmpty else { return }
        transact { state in
            guard let index = state.checkins.supplements.firstIndex(where: { $0.id == supplement.id && $0.deletedAt == nil }) else { return }
            state.checkins.supplements[index].name = name
            state.checkins.supplements[index].doseDescription = dose?.isEmpty == true ? nil : dose
            state.checkins.supplements[index].schedule = supplement.schedule == "daily" ? "daily" : "weekdays"
            state.checkins.supplements[index].weekdays = supplement.schedule == "daily" ? [] : weekdays
        }
    }

    func deleteSupplement(_ id: UUID, at date: Date = .now) {
        transact { state in
            guard let index = state.checkins.supplements.firstIndex(where: { $0.id == id && $0.deletedAt == nil }) else { return }
            state.checkins.supplements[index].deletedAt = date
        }
    }

    func permanentlyDeleteSupplement(_ id: UUID) {
        transact { state in
            guard state.checkins.supplements.contains(where: { $0.id == id && $0.deletedAt != nil }) else { return }
            state.checkins.supplements.removeAll { $0.id == id && $0.deletedAt != nil }
            state.checkins.doses.removeAll { $0.supplementID == id }
        }
    }

    func markSupplement(_ supplement: Supplement, taken: Bool, on date: Date = .now) {
        markSupplements([supplement.id], taken: taken, on: date)
    }

    /// One durable transaction and integration update for the explicitly selected scheduled doses.
    func markSupplements(_ ids: Set<UUID>, taken: Bool, on date: Date = .now) {
        let weekday = Calendar.current.component(.weekday, from: date)
        let scheduled = state.checkins.supplements.filter {
            ids.contains($0.id) && $0.deletedAt == nil && ($0.schedule.lowercased() == "daily" || $0.weekdays.contains(weekday))
        }
        guard !scheduled.isEmpty else { return }
        let key = LocalDay.string(date)
        transact { state in
            for supplement in scheduled {
                if let index = state.checkins.doses.firstIndex(where: { $0.supplementID == supplement.id && $0.date == key && $0.deletedAt == nil }) {
                    state.checkins.doses[index].taken = taken
                    state.checkins.doses[index].explicitlyMarked = true
                } else {
                    state.checkins.doses.append(SupplementDose(supplementID: supplement.id, supplementName: supplement.name, date: key, taken: taken, explicitlyMarked: true))
                }
            }
        }
    }

    func recentlyDeletedCheckIns(asOf date: Date = .now) -> (sleep: [SleepLog], weights: [WeightLog], supplements: [Supplement], doses: [SupplementDose]) {
        func unexpired(_ deletedAt: Date?) -> Bool {
            guard let deletedAt else { return false }
            return date.timeIntervalSince(deletedAt) >= 0 && date.timeIntervalSince(deletedAt) < 30 * 24 * 60 * 60
        }
        return (
            state.checkins.sleep.filter { unexpired($0.deletedAt) },
            state.checkins.weights.filter { unexpired($0.deletedAt) },
            state.checkins.supplements.filter { unexpired($0.deletedAt) },
            state.checkins.doses.filter { unexpired($0.deletedAt) }
        )
    }

    func restoreDeletedSupplement(_ id: UUID, at date: Date = .now) -> Bool {
        guard let supplement = state.checkins.supplements.first(where: { $0.id == id }),
              let deletedAt = supplement.deletedAt,
              date.timeIntervalSince(deletedAt) >= 0,
              date.timeIntervalSince(deletedAt) < 30 * 24 * 60 * 60 else { return false }
        transact { state in
            guard let index = state.checkins.supplements.firstIndex(where: { $0.id == id }) else { return }
            state.checkins.supplements[index].deletedAt = nil
        }
        return state.checkins.supplements.first(where: { $0.id == id })?.deletedAt == nil
    }

    func deleteSupplementDose(_ id: UUID, at date: Date = .now) {
        transact { state in
            guard let index = state.checkins.doses.firstIndex(where: { $0.id == id && $0.deletedAt == nil }) else { return }
            state.checkins.doses[index].deletedAt = date
        }
    }

    @discardableResult
    func restoreDeletedSupplementDose(_ id: UUID, at date: Date = .now) -> Bool {
        guard let dose = state.checkins.doses.first(where: { $0.id == id }),
              let deletedAt = dose.deletedAt,
              date.timeIntervalSince(deletedAt) >= 0,
              date.timeIntervalSince(deletedAt) < 30 * 24 * 60 * 60,
              state.checkins.supplements.contains(where: { $0.id == dose.supplementID && $0.deletedAt == nil }),
              !state.checkins.doses.contains(where: { $0.id != id && $0.deletedAt == nil && $0.supplementID == dose.supplementID && $0.date == dose.date }) else { return false }
        transact { state in
            guard let index = state.checkins.doses.firstIndex(where: { $0.id == id }) else { return }
            state.checkins.doses[index].deletedAt = nil
        }
        return state.checkins.doses.first(where: { $0.id == id })?.deletedAt == nil
    }

    func permanentlyDeleteSupplementDose(_ id: UUID) {
        transact { $0.checkins.doses.removeAll { $0.id == id && $0.deletedAt != nil } }
    }

    func purgeExpiredCheckIns(asOf date: Date = .now) {
        var preview = state.checkins
        guard Self.purgeExpiredCheckInRecords(&preview, asOf: date) else { return }
        transact { $0.checkins = preview }
    }
    func setHomePages(_ pages: [HomePage]) {
        transact { $0.home.pages = pages }
    }

    func undoHomeLayout() {
        guard let previous = state.home.undoPages else { return }
        transact { $0.home.pages = previous }
    }

    func addHomePage(name: String = "New Page") {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty, state.home.pages.count < 40 else { return }
        transact { $0.home.pages.append(HomePage(name: clean, widgets: [])) }
    }

    func renameHomePage(_ id: UUID, name: String) {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        transact { state in
            guard let index = state.home.pages.firstIndex(where: { $0.id == id }) else { return }
            state.home.pages[index].name = clean
        }
    }

    func deleteHomePage(_ id: UUID) {
        guard state.home.pages.count > 1 else { return }
        transact { $0.home.pages.removeAll { $0.id == id } }
    }

    func addHomeWidget(_ kind: WidgetKind, size: WidgetSize, pageID: UUID, variant: String? = nil, nutritionVisualization: NutritionVisualization? = nil) -> Bool {
        guard kind != .calendarHeatmap || variant == "Workout Calendar" else { return false }
        guard let pageIndex = state.home.pages.firstIndex(where: { $0.id == pageID }) else { return false }
        var page = state.home.pages[pageIndex]
        let columns = size == .small ? 1 : 2
        let rows = size == .large ? 2 : 1
        var used = Set<String>()
        for widget in page.widgets {
            let widgetColumns = widget.size == .small ? 1 : 2
            let widgetRows = widget.size == .large ? 2 : 1
            for r in widget.row..<(widget.row + widgetRows) {
                for c in widget.column..<(widget.column + widgetColumns) { used.insert("\(r):\(c)") }
            }
        }
        var slot: (Int, Int)?
        for row in 0...max(0, 4 - rows) where slot == nil {
            for column in 0...max(0, 2 - columns) {
                let cells = (row..<(row + rows)).flatMap { r in (column..<(column + columns)).map { "\(r):\($0)" } }
                if cells.allSatisfy({ !used.contains($0) }) { slot = (row, column); break }
            }
        }
        guard let (row, column) = slot else { return false }
        page.widgets.append(HomeWidget(kind: kind, size: size, row: row, column: column, variant: variant, nutritionVisualization: kind == .calories ? nutritionVisualization : nil))
        transact { $0.home.pages[pageIndex] = page }
        return true
    }

    func setNutritionVisualization(_ style: NutritionVisualization, widgetID: UUID, pageID: UUID) {
        transact { state in
            guard let page = state.home.pages.firstIndex(where: { $0.id == pageID }),
                  let widget = state.home.pages[page].widgets.firstIndex(where: { $0.id == widgetID }),
                  state.home.pages[page].widgets[widget].kind == .calories else { return }
            state.home.pages[page].widgets[widget].nutritionVisualization = style
        }
    }

    func removeHomeWidget(_ widgetID: UUID, pageID: UUID) {
        transact { state in
            guard let index = state.home.pages.firstIndex(where: { $0.id == pageID }) else { return }
            state.home.pages[index].widgets.removeAll { $0.id == widgetID }
        }
    }

    func moveHomeWidget(_ widgetID: UUID, fromPageID: UUID, toPageID: UUID, row: Int, column: Int) -> Bool {
        var pages = state.home.pages
        guard let sourceIndex = pages.firstIndex(where: { $0.id == fromPageID }),
              let widgetIndex = pages[sourceIndex].widgets.firstIndex(where: { $0.id == widgetID }),
              let targetIndex = pages.firstIndex(where: { $0.id == toPageID }) else { return false }
        var widget = pages[sourceIndex].widgets.remove(at: widgetIndex)
        widget.row = row
        widget.column = column
        guard let packed = Self.reflowHomeWidgets(pages[targetIndex].widgets, fixing: widget) else {
            persistenceError = "There is not enough room for that move. The saved layout was kept."
            return false
        }
        pages[targetIndex].widgets = packed
        guard Self.isValidHomePages(pages) else {
            persistenceError = "That position is occupied or outside this page. The saved layout was kept."
            return false
        }
        transact { $0.home.pages = pages }
        return true
    }

    func resizeHomeWidget(_ widgetID: UUID, pageID: UUID, size: WidgetSize) {
        guard let pageIndex = state.home.pages.firstIndex(where: { $0.id == pageID }),
              var widget = state.home.pages[pageIndex].widgets.first(where: { $0.id == widgetID }) else { return }
        widget.size = size
        widget.column = min(widget.column, size == .small ? 1 : 0)
        widget.row = min(widget.row, size == .large ? 2 : 3)
        guard let packed = Self.reflowHomeWidgets(state.home.pages[pageIndex].widgets.filter { $0.id != widgetID }, fixing: widget) else {
            persistenceError = "There is not enough room for this size. The saved layout was kept."
            return
        }
        transact { $0.home.pages[pageIndex].widgets = packed }
    }

    // Eight cells bound the search. Try each saved position first, then row-major
    // positions; commit the entire arrangement only after every widget fits.
    static func reflowHomeWidgets(_ others: [HomeWidget], fixing fixed: HomeWidget) -> [HomeWidget]? {
        func cells(_ item: HomeWidget) -> Set<Int>? {
            let width = item.size == .small ? 1 : 2, height = item.size == .large ? 2 : 1
            guard item.row >= 0, item.column >= 0, item.row + height <= 4, item.column + width <= 2 else { return nil }
            return Set((item.row..<(item.row + height)).flatMap { r in (item.column..<(item.column + width)).map { r * 2 + $0 } })
        }
        guard let fixedCells = cells(fixed), others.reduce(fixedCells.count, { $0 + ($1.size == .large ? 4 : $1.size == .medium ? 2 : 1) }) <= 8 else { return nil }
        func place(_ index: Int, _ used: Set<Int>, _ result: [HomeWidget]) -> [HomeWidget]? {
            guard index < others.count else { return result }
            let original = others[index]
            let slots = [(original.row, original.column)] + (0..<4).flatMap { r in (0..<2).map { (r, $0) } }
            for (row, column) in slots {
                var candidate = original; candidate.row = row; candidate.column = column
                guard let area = cells(candidate), area.isDisjoint(with: used) else { continue }
                if let packed = place(index + 1, used.union(area), result + [candidate]) { return packed }
            }
            return nil
        }
        return place(0, fixedCells, [fixed])
    }

    func setHaptics(_ enabled: Bool) {
        transact { $0.home.hapticsEnabled = enabled }
    }

    func setWeightUnit(_ unit: String) {
        guard unit == "kg" || unit == "lb" else { return }
        transact { $0.home.preferredWeightUnit = unit }
    }

    func setReminder(kind: ReminderKind, time: String?) {
        transact { state in
            switch kind {
            case .food: state.nutritionReminderTime = time
            case .training: state.trainingReminderTime = time
            case .sleep: state.sleepReminderTime = time
            case .weight: state.weightReminderTime = time
            case .supplements: state.supplementReminderTime = time
            }
        }
    }

    func clearPersistenceError() { persistenceError = nil }

    /// A stale preview is rejected; the durable safety copy precedes the atomic state write.
    @discardableResult
    func applyBackupImport(_ preview: BackupImportPreview) throws -> URL {
        guard canEdit, !preview.alreadyImported else { throw BackupImportError.invalid("This backup was already imported, or storage is not editable.") }
        guard try JSONEncoder.logbook.encode(state) == preview.baseline else {
            throw BackupImportError.invalid("Your data changed after this preview. Preview the file again before importing.")
        }
        guard Self.isValid(preview.candidate) else { throw BackupImportError.invalid("The imported data failed validation.") }
        let directory = repository.url.deletingLastPathComponent().appendingPathComponent("ImportSafetyBackups", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let safety = directory.appendingPathComponent("Before-Import-\(UUID().uuidString).json")
        try preview.baseline.write(to: safety, options: [.atomic, .completeFileProtectionUnlessOpen])
        guard try Data(contentsOf: safety) == preview.baseline else { throw BackupImportError.invalid("The safety backup could not be verified. Nothing was imported.") }
        if let config = preview.inactiveConfiguration { try LegacyConfigurationVault.retain(config, fingerprint: preview.sourceFingerprint) }
        var candidate = preview.candidate
        candidate.home.theme = candidate.home.theme.availableReplacement
        candidate.lastModified = .now
        try repository.save(candidate)
        state = candidate
        lastSavedAt = candidate.lastModified
        persistenceError = nil
        if publishesIntegrations {
            publishDailyCheckInSnapshot()
            refreshLocalReminders(for: candidate)
            WidgetCenter.shared.reloadAllTimelines()
            WatchBridge.shared.send(state: candidate)
        }
        return safety
    }

    func exportBackup() throws -> URL {
        let data = try JSONEncoder.logbook.encode(state)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Logbook-Backup-\(LocalDay.string()).json")
        try data.write(to: url, options: [.atomic, .completeFileProtectionUnlessOpen])
        return url
    }

    private func refreshLocalReminders(for snapshot: LogbookState) {
        guard publishesIntegrations else { return }
        let plan = ReminderService.planDailyReminders(state: snapshot, now: .now)
        let trainingTime = snapshot.notificationsEnabled ? snapshot.trainingReminderTime : nil
        let enabled = snapshot.notificationsEnabled
        guard plan != lastDailyReminderPlan ||
              trainingTime != lastTrainingReminderTime ||
              enabled != lastReminderPermissionEnabled else { return }

        lastDailyReminderPlan = plan
        lastTrainingReminderTime = trainingTime
        lastReminderPermissionEnabled = enabled
        reminderRefreshTask?.cancel()
        ReminderService.scheduleTraining(at: trainingTime)
        reminderRefreshTask = Task { await ReminderService.refreshDailyReminders(for: snapshot) }
    }

    func shouldPresentDailyCheckIn(at date: Date = .now) -> Bool {
        let journal = state.dailyJournal ?? DailyJournal()
        return journal.enabled && !journal.presentedDays.contains(LocalDay.string(date))
    }
    func beginDailyCheckIn(at date: Date = .now) {
        transact { state in
            var journal = state.dailyJournal ?? DailyJournal()
            journal.presentedDays.insert(LocalDay.string(date))
            state.dailyJournal = journal
        }
    }
    func setDailyCheckInEnabled(_ enabled: Bool) {
        transact { state in
            var journal = state.dailyJournal ?? DailyJournal(); journal.enabled = enabled; state.dailyJournal = journal
        }
    }
    func dailyPlan(on date: Date = .now) -> DailyPlan {
        state.dailyJournal?.plans[LocalDay.string(date)] ?? DailyPlan(intention: .undecided)
    }
    func setTrainingIntention(_ intention: TrainingIntention, on date: Date = .now) {
        transact { state in
            var journal = state.dailyJournal ?? DailyJournal()
            journal.plans[LocalDay.string(date)] = DailyPlan(intention: intention, templateID: intention == .training ? state.training.scheduledTemplate?.id : nil)
            state.dailyJournal = journal
        }
    }
    func setSleepGoal(_ minutes: Int) {
        guard (60...1440).contains(minutes) else { return }
        transact { $0.checkins.sleepGoalMinutes = minutes }
    }

    private func transact(updateIntegrations: Bool = true, _ mutation: (inout LogbookState) -> Void) {
        guard canEdit else { return }
        var candidate = state
        mutation(&candidate)
        candidate.home.theme = candidate.home.theme.availableReplacement
        if candidate.home.pages != state.home.pages && candidate.home.undoPages == state.home.undoPages {
            candidate.home.undoPages = state.home.pages
        }
        candidate.lastModified = .now
        do {
            guard Self.isValid(candidate) else {
                persistenceError = "That change would create an invalid Home Screen layout. The saved layout was kept."
                return
            }
            try repository.save(candidate)
            state = candidate
            persistenceError = nil
            lastSavedAt = .now
            if updateIntegrations && publishesIntegrations {
                publishDailyCheckInSnapshot()
                refreshLocalReminders(for: candidate)
                WidgetCenter.shared.reloadAllTimelines()
                WatchBridge.shared.send(state: candidate)
                if publishesIntegrations { if let active = candidate.training.activeSession { WorkoutActivityController.shared.update(session: active) } }
            }
        } catch {
            persistenceError = "Could not save this change. Your earlier saved data is still on this device. \(error.localizedDescription)"
        }
    }

    private func shouldStartRestTimer(after exerciseID: UUID, setIndex: Int) -> Bool {
        guard let session = state.training.activeSession,
              let exercise = session.exercises.first(where: { $0.id == exerciseID }) else { return false }
        guard let supersetID = exercise.supersetID else { return true }
        return session.exercises
            .filter { $0.supersetID == supersetID }
            .allSatisfy { member in
                guard member.sets.indices.contains(setIndex) else { return true }
                return member.sets[setIndex].completed
            }
    }

    @discardableResult
    private static func migrateLegacyPrograms(_ training: inout TrainingState) -> Bool {
        guard training.programs == nil || training.programs?.isEmpty == true else {
            if training.activeProgramID == nil || training.programs?.contains(where: { $0.id == training.activeProgramID }) != true {
                training.activeProgramID = training.programs?.first?.id
                return true
            }
            return false
        }
        let id = UUID(uuidString: "A989A0DF-8E57-4DEB-BB52-66B9BD039999") ?? UUID()
        let index = training.templates.isEmpty ? 0 : training.rotationIndex % training.templates.count
        training.programs = [WorkoutProgram(id: id, name: "Program 1", templateIDs: training.templates.map(\.id), rotationIndex: index)]
        training.activeProgramID = id
        training.rotationIndex = index
        return true
    }

    @discardableResult
    private static func purgeExpiredWorkoutRecords(_ training: inout TrainingState, asOf date: Date) -> Bool {
        let originalCount = training.completedSessions.count
        training.completedSessions.removeAll { session in
            guard let deletedAt = session.deletedAt else { return false }
            return date.timeIntervalSince(deletedAt) >= 30 * 24 * 60 * 60
        }
        return training.completedSessions.count != originalCount
    }

    @discardableResult
    private static func purgeExpiredFoodRecords(_ nutrition: inout NutritionState, asOf date: Date) -> Bool {
        let originalCount = nutrition.logs.count + nutrition.water.count + (nutrition.recipes?.count ?? 0)
        nutrition.logs.removeAll { log in
            guard let deletedAt = log.deletedAt else { return false }
            return date.timeIntervalSince(deletedAt) >= 30 * 24 * 60 * 60
        }
        nutrition.water.removeAll { log in
            guard let deletedAt = log.deletedAt else { return false }
            return date.timeIntervalSince(deletedAt) >= 30 * 24 * 60 * 60
        }
        nutrition.recipes?.removeAll { recipe in
            guard let deletedAt = recipe.deletedAt else { return false }
            return date.timeIntervalSince(deletedAt) >= 30 * 24 * 60 * 60
        }
        return nutrition.logs.count + nutrition.water.count + (nutrition.recipes?.count ?? 0) != originalCount
    }

    private static func purgeExpiredCheckInRecords(_ checkins: inout CheckInState, asOf date: Date) -> Bool {
        let originalCount = checkins.sleep.count + checkins.weights.count + checkins.supplements.count + checkins.doses.count
        let expiration: TimeInterval = 30 * 24 * 60 * 60
        checkins.sleep.removeAll { record in
            guard let deletedAt = record.deletedAt else { return false }
            return date.timeIntervalSince(deletedAt) >= expiration
        }
        checkins.weights.removeAll { record in
            guard let deletedAt = record.deletedAt else { return false }
            return date.timeIntervalSince(deletedAt) >= expiration
        }
        checkins.supplements.removeAll { record in
            guard let deletedAt = record.deletedAt else { return false }
            return date.timeIntervalSince(deletedAt) >= expiration
        }
        checkins.doses.removeAll { dose in
            if let deletedAt = dose.deletedAt, date.timeIntervalSince(deletedAt) >= expiration { return true }
            return !checkins.supplements.contains { $0.id == dose.supplementID }
        }
        return checkins.sleep.count + checkins.weights.count + checkins.supplements.count + checkins.doses.count != originalCount
    }

    private static func isValid(_ state: LogbookState) -> Bool {
        state.schemaVersion == 1 && isValidHomePages(state.home.pages)
    }

    private static func isValidHomePages(_ pages: [HomePage]) -> Bool {
        guard !pages.isEmpty, pages.count <= 40 else { return false }
        for page in pages {
            var occupied = Set<String>()
            for widget in page.widgets {
                let columns = widget.size == .small ? 1 : 2
                let rows = widget.size == .large ? 2 : 1
                guard widget.row >= 0, widget.column >= 0, widget.row + rows <= 4, widget.column + columns <= 2 else { return false }
                for row in widget.row..<(widget.row + rows) {
                    for column in widget.column..<(widget.column + columns) {
                        let cell = "\(row):\(column)"
                        guard occupied.insert(cell).inserted else { return false }
                    }
                }
            }
        }
        return true
    }
}
