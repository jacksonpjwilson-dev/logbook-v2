import XCTest
@testable import Logbook

final class BackupImportTests: XCTestCase {
    private let options = BackupImportOptions(weightUnit: .kg, nutrientBasis: .per100)
    private func fixture() -> [String: Any] {
        ["weekTemplate": ["0":"rest"], "overrides": ["2026-01-01":"rest"],
         "logs": ["2026-01-01": ["notes":"Keep this note", "programDay":"Day A", "exercises": ["lift":[["r":"8","w":"50"],["r":"","w":""],["r":"","w":"25"]]]]],
         "bodyweight": ["2026-01-01":80],
         "foods": [["id":"oats","name":"Oats","cal":400,"p":10,"c":60,"f":8,"unit":"g","serving":"50 g"]],
         "foodLogs": ["2026-01-01":[["id":"oats","meal":"breakfast","qty":50],["id":"missing","meal":"breakfast","qty":1]]],
         "supplements": ["2026-01-01":["creatine":true,"vitd":false]],
         "sleep": ["2026-01-01":["hours":7.5,"quality":"good"]],
         "meals": [["id":"breakfast","label":"Breakfast"]], "barcodes": ["synthetic":"oats"], "pantry":["oats"],
         "split": [["id":"a","name":"Day A","exerciseIds":["lift"]]],
         "exerciseLib": [["id":"lift","name":"Synthetic lift","group":"Back","photo":"https://example.invalid/photo"]],
         "dayPlan": ["2026-01-01":"a"], "targets":["cal":2400,"protein":150,"carbs":250,"fat":80],
         "firebaseConfig":["apiKey":"SYNTHETIC-NOT-A-CREDENTIAL"], "stamps":["lift":0]]
    }
    private func data(_ root: [String: Any]) throws -> Data { try JSONSerialization.data(withJSONObject: root) }
    private func repository() -> LogbookRepository {
        LogbookRepository(url: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).appendingPathComponent("state.json"))
    }
    func testMealNameReconciliationAndRemovedMealStaysRemoved() throws {
        var source = fixture(); source["meals"] = [["id": "breakfast", "label": "Meal 1"]]
        let nativeMeal = LogbookState.empty.nutrition.meals[0]
        var initial = LogbookState.empty; initial.nutrition.meals[0] = nativeMeal
        let first = try BackupImporter.preview(data: data(source), current: initial, options: options).candidate
        XCTAssertEqual(first.nutrition.meals.count, 3)
        XCTAssertEqual(first.nutrition.logs.first?.mealID, nativeMeal.id)
        var removedNative = first
        removedNative.nutrition.meals.removeAll { $0.id == nativeMeal.id }
        removedNative.nutrition.archivedMeals = [nativeMeal]
        source["bodyweight"] = ["2026-01-01": 82]
        let repeatedNative = try BackupImporter.preview(data: data(source), current: removedNative, options: options).candidate
        XCTAssertEqual(repeatedNative.nutrition.meals.count, 2)
        XCTAssertEqual(repeatedNative.nutrition.logs.first?.mealID, nativeMeal.id)
        XCTAssertEqual(repeatedNative.nutrition.archivedMeals?.first?.id, nativeMeal.id)
        // Import an independently named slot, remove it, then import a newer export.
        source["meals"] = [["id": "breakfast", "label": "Breakfast"]]
        var removed = try BackupImporter.preview(data: data(source), current: .empty, options: options).candidate
        let imported = try XCTUnwrap(removed.nutrition.meals.first { $0.name == "Breakfast" })
        removed.nutrition.meals.removeAll { $0.id == imported.id }; removed.nutrition.archivedMeals = [imported]
        source["bodyweight"] = ["2026-01-01": 81]
        let newer = try BackupImporter.preview(data: data(source), current: removed, options: options).candidate
        XCTAssertFalse(newer.nutrition.meals.contains { $0.id == imported.id })
        XCTAssertEqual(newer.nutrition.archivedMeals?.first?.id, imported.id)
        XCTAssertEqual(newer.nutrition.logs.first?.mealID, imported.id)
    }

    func testAllSectionsPreservedAndFaithfulNativeConversion() throws {
        let source = fixture()
        let preview = try BackupImporter.preview(data: data(source), current: .empty, options: options)
        let state = preview.candidate
        XCTAssertEqual(state.nutrition.logs.count, 1)
        XCTAssertEqual(state.nutrition.logs.first?.calories, 200)
        XCTAssertEqual(state.nutrition.logs.first?.protein, 5)
        XCTAssertEqual(state.checkins.weights.first?.kilograms, 80)
        XCTAssertEqual(state.checkins.sleep.first?.durationMinutes, 450)
        XCTAssertEqual(state.checkins.sleep.first?.legacyQuality, "good")
        XCTAssertTrue(state.checkins.sleep.first?.importedDurationOnly == true)
        XCTAssertEqual(state.training.completedSessions.first?.exercises.first?.sets.count, 1)
        XCTAssertTrue(state.training.completedSessions.first?.importedDateOnly == true)
        XCTAssertEqual(state.training.templates.first?.exercises.first?.sets.count, 0)
        XCTAssertEqual(state.training.programs?.last?.templateIDs, state.training.templates.map(\.id))
        XCTAssertEqual(state.checkins.doses.filter(\.taken).count, 1)
        let archived = try XCTUnwrap(state.legacyImports?.first?.data)
        let original = try XCTUnwrap(JSONSerialization.jsonObject(with: archived) as? NSDictionary)
        var expected = source; expected.removeValue(forKey: "firebaseConfig")
        XCTAssertEqual(original, expected as NSDictionary)
        XCTAssertNotNil(preview.inactiveConfiguration)
        XCTAssertFalse(String(decoding: try JSONEncoder.logbook.encode(state), as: UTF8.self).contains("SYNTHETIC-NOT-A-CREDENTIAL"))
        let roundtrip = try JSONDecoder.logbook.decode(LogbookState.self, from: JSONEncoder.logbook.encode(state))
        XCTAssertEqual(roundtrip.legacyImports?.first?.data, archived)
        XCTAssertEqual(roundtrip.checkins.sleep.first?.legacyQuality, "good")
    }
    func testExplicitPoundsAndServingChoices() throws {
        let preview = try BackupImporter.preview(data: data(fixture()), current: .empty, options: .init(weightUnit: .lb, nutrientBasis: .serving))
        XCTAssertEqual(try XCTUnwrap(preview.candidate.checkins.weights.first?.kilograms), 80 * 0.45359237, accuracy: 0.000001)
        XCTAssertEqual(preview.candidate.nutrition.logs.first?.calories, 400)
        XCTAssertEqual(try XCTUnwrap(preview.candidate.training.completedSessions.first?.exercises.first?.sets.first?.weightKg), 50 * 0.45359237, accuracy: 0.000001)
    }
    func testRepeatedBackupDoesNotResurrectDeletedRecords() throws {
        let bytes = try data(fixture())
        var state = try BackupImporter.preview(data: bytes, current: .empty, options: options).candidate
        state.nutrition.logs[0].deletedAt = .now
        let repeated = try BackupImporter.preview(data: bytes, current: state, options: options, useIncomingConflicts: true)
        XCTAssertTrue(repeated.alreadyImported)
        XCTAssertNotNil(repeated.candidate.nutrition.logs[0].deletedAt)
        XCTAssertEqual(repeated.candidate.nutrition.logs.count, 1)
    }
    func testIncrementalConflictChoiceAndTombstones() throws {
        var source = fixture()
        var state = try BackupImporter.preview(data: data(source), current: .empty, options: options).candidate
        state.nutrition.logs[0].calories = 123
        source["foodLogs"] = ["2026-01-01":[["id":"oats","meal":"breakfast","qty":100]]]
        let kept = try BackupImporter.preview(data: data(source), current: state, options: options)
        XCTAssertGreaterThan(kept.conflicts, 0)
        XCTAssertEqual(kept.candidate.nutrition.logs[0].calories, 123)
        let replaced = try BackupImporter.preview(data: data(source), current: state, options: options, useIncomingConflicts: true)
        XCTAssertEqual(replaced.candidate.nutrition.logs[0].calories, 400)
        state.nutrition.logs[0].deletedAt = .now
        let deleted = try BackupImporter.preview(data: data(source), current: state, options: options, useIncomingConflicts: true)
        XCTAssertNotNil(deleted.candidate.nutrition.logs[0].deletedAt)
    }
    func testInvalidDateAndNegativeValuesRejectWithoutPartialImport() throws {
        var source = fixture(); source["bodyweight"] = ["2026-02-30":80]
        XCTAssertThrowsError(try BackupImporter.preview(data: data(source), current: .empty, options: options))
        source = fixture(); source["sleep"] = ["2026-01-01":["hours":-1]]
        XCTAssertThrowsError(try BackupImporter.preview(data: data(source), current: .empty, options: options))
        XCTAssertThrowsError(try BackupImporter.preview(data: Data("{}".utf8), current: .empty, options: options))
    }
    func testCorrectedUnitChoiceCanBePreviewedAndExistingTargetHistoryIsPreserved() throws {
        let bytes = try data(fixture())
        var state = try BackupImporter.preview(data: bytes, current: .empty, options: options).candidate
        let previous = NutritionTargets(calories: 2000, protein: 100, carbohydrates: 200, fat: 70)
        state.nutrition.targets = previous
        state.nutrition.targetHistory = [NutritionTargetSnapshot(effectiveDate: "2020-01-01", targets: previous)]
        let corrected = try BackupImporter.preview(data: bytes, current: state, options: .init(weightUnit: .lb, nutrientBasis: .serving), useIncomingConflicts: true)
        XCTAssertFalse(corrected.alreadyImported)
        XCTAssertEqual(corrected.candidate.checkins.weights.count, 1)
        XCTAssertEqual(try XCTUnwrap(corrected.candidate.checkins.weights.first?.kilograms), 80 * 0.45359237, accuracy: 0.000001)
        XCTAssertEqual(corrected.candidate.nutritionTargets(on: "2021-01-01").calories, 2000)
        XCTAssertEqual(corrected.candidate.nutritionTargets(on: LocalDay.string()).calories, 2400)
    }
    func testPerUnitNutrientsScaleGramsMillilitresAndWholeItems() throws {
        var source = fixture()
        source["foods"] = [
            ["id":"oats", "name":"Synthetic gram food", "cal":4.0, "p":0.1, "c":0.6, "f":0.08, "unit":"g", "serving":"50 g"],
            ["id":"milk", "name":"Synthetic millilitre food", "cal":0.6, "p":0.03, "c":0.05, "f":0.03, "unit":"ml", "serving":"unavailable"],
            ["id":"egg", "name":"Synthetic whole item", "cal":70.0, "p":6.0, "c":1.0, "f":5.0, "unit":"each", "serving":"2 items"]
        ]
        source["foodLogs"] = ["2026-01-01":[
            ["id":"oats", "meal":"breakfast", "qty":12.5],
            ["id":"milk", "meal":"breakfast", "qty":125.0],
            ["id":"egg", "meal":"breakfast", "qty":2.0]
        ]]
        let preview = try BackupImporter.preview(data: data(source), current: .empty, options: .init(weightUnit: .kg, nutrientBasis: .perUnit))
        let logs = preview.candidate.nutrition.logs
        XCTAssertEqual(logs.count, 3)
        XCTAssertEqual(logs.first { $0.foodID == "web:oats" }?.calories, 50)
        XCTAssertEqual(logs.first { $0.foodID == "web:milk" }?.calories, 75)
        XCTAssertEqual(logs.first { $0.foodID == "web:egg" }?.calories, 140)
        XCTAssertEqual(preview.mappedFoodCalories, 265)
        XCTAssertEqual(try XCTUnwrap(preview.candidate.nutritionTotals(on: "2026-01-01").protein), 17, accuracy: 0.000001)
        XCTAssertTrue(preview.candidate.nutrition.foods.allSatisfy { $0.basisAmount == 1 })
        XCTAssertTrue(preview.warnings.contains { $0.contains("per 1 g/mL; each foods per item") })
    }
    func testPerGramCorrectionUsesExistingIdentitiesAndPreservesTombstones() throws {
        var source = fixture()
        source["foods"] = [["id":"oats", "name":"Synthetic gram food", "cal":4.0, "p":0.1, "c":0.6, "f":0.08, "unit":"g", "serving":"50 g"]]
        let bytes = try data(source)
        var state = try BackupImporter.preview(data: bytes, current: .empty, options: options).candidate
        XCTAssertEqual(state.nutrition.logs.first?.calories, 2)
        let keepCurrent = try BackupImporter.preview(data: bytes, current: state, options: .init(weightUnit: .kg, nutrientBasis: .perUnit))
        XCTAssertFalse(keepCurrent.alreadyImported)
        XCTAssertGreaterThan(keepCurrent.conflicts, 0)
        XCTAssertEqual(keepCurrent.candidate.nutrition.logs.first?.calories, 2)
        let corrected = try BackupImporter.preview(data: bytes, current: state, options: .init(weightUnit: .kg, nutrientBasis: .perUnit), useIncomingConflicts: true)
        XCTAssertEqual(corrected.candidate.nutrition.logs.count, 1)
        XCTAssertEqual(corrected.candidate.nutrition.logs.first?.id, state.nutrition.logs.first?.id)
        XCTAssertEqual(corrected.candidate.nutrition.logs.first?.calories, 200)
        XCTAssertEqual(corrected.mappedFoodCalories, 200)
        let repeated = try BackupImporter.preview(data: bytes, current: corrected.candidate, options: .init(weightUnit: .kg, nutrientBasis: .perUnit))
        XCTAssertTrue(repeated.alreadyImported)
        state.nutrition.logs[0].deletedAt = .now
        let deleted = try BackupImporter.preview(data: bytes, current: state, options: .init(weightUnit: .kg, nutrientBasis: .perUnit), useIncomingConflicts: true)
        XCTAssertNotNil(deleted.candidate.nutrition.logs[0].deletedAt)
    }
    func testImportReusesUniqueSupplementAliasesAndExistingDatedDose() throws {
        var state = LogbookState.empty
        let vitamin = Supplement(name: "Vitamin D", schedule: "weekdays", weekdays: [2, 4], doseDescription: "Preserve this dose")
        state.checkins.supplements = [vitamin]
        let dose = SupplementDose(supplementID: vitamin.id, supplementName: vitamin.name, date: "2026-01-01", taken: true, explicitlyMarked: true)
        state.checkins.doses = [dose]
        let preview = try BackupImporter.preview(data: data(fixture()), current: state, options: options)
        XCTAssertEqual(preview.candidate.checkins.supplements.filter { BackupImporter.supplementKey($0.name) == "vitd" }.count, 1)
        XCTAssertEqual(preview.candidate.checkins.supplements.first { $0.id == vitamin.id }, vitamin)
        XCTAssertEqual(preview.candidate.checkins.doses.filter { $0.supplementID == vitamin.id && $0.date == dose.date }.count, 1)
        XCTAssertEqual(preview.candidate.checkins.doses.first { $0.id == dose.id }, dose)
        XCTAssertGreaterThan(preview.conflicts, 0) // Incoming false status cannot silently overwrite today's explicit Taken.
        XCTAssertEqual(preview.candidate.checkins.supplements.first { $0.name == "Creatine" }?.schedule, "daily")
    }
    func testDeletedSupplementIsNotResurrectedOrMatchedByName() throws {
        var state = LogbookState.empty
        var deleted = Supplement(name: "Vitamin D"); deleted.deletedAt = .now
        state.checkins.supplements = [deleted]
        let preview = try BackupImporter.preview(data: data(fixture()), current: state, options: options)
        XCTAssertNotNil(preview.candidate.checkins.supplements.first { $0.id == deleted.id }?.deletedAt)
        let imported = try XCTUnwrap(preview.candidate.checkins.supplements.first { $0.id == BackupImporter.identity("supplement:vitd") })
        XCTAssertEqual(imported.schedule, "daily")
        XCTAssertNil(imported.deletedAt)
    }
    func testAmbiguousSupplementNamesStayArchivedWithoutAnotherDuplicate() throws {
        var state = LogbookState.empty
        state.checkins.supplements = [Supplement(name: "Vitamin D"), Supplement(name: "vit-d")]
        let preview = try BackupImporter.preview(data: data(fixture()), current: state, options: options)
        XCTAssertEqual(preview.candidate.checkins.supplements.filter { BackupImporter.supplementKey($0.name) == "vitd" }.count, 2)
        XCTAssertFalse(preview.candidate.checkins.doses.contains { $0.supplementName == "Vitamin D" })
        XCTAssertTrue(preview.warnings.contains { $0.hasPrefix("1 supplement statuses remain archive-only") })
        XCTAssertNotNil(preview.candidate.legacyImports?.first?.data)
    }
    func testRepairOnlyChangesArchiveProvenInvalidActiveSchedules() throws {
        var state = try BackupImporter.preview(data: data(fixture()), current: .empty, options: options).candidate
        let imported = BackupImporter.identity("supplement:creatine")
        let valid = BackupImporter.identity("supplement:vitd")
        state.checkins.supplements[state.checkins.supplements.firstIndex { $0.id == imported }!].schedule = "weekdays"
        state.checkins.supplements[state.checkins.supplements.firstIndex { $0.id == valid }!].schedule = "weekdays"
        state.checkins.supplements[state.checkins.supplements.firstIndex { $0.id == valid }!].weekdays = [3]
        let unrelated = Supplement(name: "Unrelated invalid", schedule: "weekdays")
        var deleted = Supplement(id: BackupImporter.identity("supplement:omega"), name: "Omega", schedule: "weekdays"); deleted.deletedAt = .now
        state.checkins.supplements += [unrelated, deleted]
        state.legacyImports?.append(LegacyImportArchive(id: "synthetic-deleted-provenance", importedAt: .now, data: Data("{\"supplements\":{\"2026-01-01\":{\"omega\":false}}}".utf8), notes: []))
        let doseBytes = try JSONEncoder.logbook.encode(state.checkins.doses)
        XCTAssertEqual(BackupImporter.repairImportedSupplementSchedules(in: &state), 1)
        XCTAssertEqual(state.checkins.supplements.first { $0.id == imported }?.schedule, "daily")
        XCTAssertEqual(state.checkins.supplements.first { $0.id == valid }?.weekdays, [3])
        XCTAssertEqual(state.checkins.supplements.first { $0.id == unrelated.id }, unrelated)
        XCTAssertEqual(state.checkins.supplements.first { $0.id == deleted.id }, deleted)
        XCTAssertEqual(try JSONEncoder.logbook.encode(state.checkins.doses), doseBytes)
        XCTAssertEqual(BackupImporter.repairImportedSupplementSchedules(in: &state), 0)
    }
    @MainActor
    func testSafetyBackupPrecedesAtomicImportAndContainsOriginalState() throws {
        let repository = repository()
        let store = LogbookStore(repository: repository)
        let original = try JSONEncoder.logbook.encode(store.state)
        var source = fixture(); source.removeValue(forKey: "firebaseConfig")
        let preview = try BackupImporter.preview(data: data(source), current: store.state, options: options)
        let safety = try store.applyBackupImport(preview)
        XCTAssertEqual(try Data(contentsOf: safety), original)
        XCTAssertEqual(try repository.load().nutrition.logs.count, 1)
        XCTAssertEqual(store.state.nutrition.logs.count, 1)
        XCTAssertThrowsError(try store.applyBackupImport(preview))
    }
    @MainActor
    func testFailedSafetyBackupLeavesStoreUnchanged() throws {
        let repository = repository()
        let store = LogbookStore(repository: repository)
        try FileManager.default.createDirectory(at: repository.url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("blocked".utf8).write(to: repository.url.deletingLastPathComponent().appendingPathComponent("ImportSafetyBackups"))
        let original = try JSONEncoder.logbook.encode(store.state)
        var source = fixture(); source.removeValue(forKey: "firebaseConfig")
        let preview = try BackupImporter.preview(data: data(source), current: store.state, options: options)
        XCTAssertThrowsError(try store.applyBackupImport(preview))
        XCTAssertEqual(try JSONEncoder.logbook.encode(store.state), original)
    }
    @MainActor
    func testFailedStateWriteLeavesMemoryAndSafetyBackupIntact() throws {
        let repository = repository()
        let store = LogbookStore(repository: repository)
        let original = try JSONEncoder.logbook.encode(store.state)
        var source = fixture(); source.removeValue(forKey: "firebaseConfig")
        let preview = try BackupImporter.preview(data: data(source), current: store.state, options: options)
        try FileManager.default.removeItem(at: repository.url) // Synthetic fixture: simulate an unwritable state destination.
        try FileManager.default.createDirectory(at: repository.url, withIntermediateDirectories: true)
        XCTAssertThrowsError(try store.applyBackupImport(preview))
        XCTAssertEqual(try JSONEncoder.logbook.encode(store.state), original)
        let backups = try FileManager.default.contentsOfDirectory(at: repository.url.deletingLastPathComponent().appendingPathComponent("ImportSafetyBackups"), includingPropertiesForKeys: nil)
        XCTAssertEqual(backups.count, 1)
        XCTAssertEqual(try Data(contentsOf: backups[0]), original)
    }

    @MainActor
    func testLoadedLegacySchedulesRepairWithSafetyBackupAndWidgetCounts() throws {
        var original = try BackupImporter.preview(data: data(fixture()), current: .empty, options: options).candidate
        for i in original.checkins.supplements.indices { original.checkins.supplements[i].schedule = "weekdays"; original.checkins.supplements[i].weekdays = [] }
        original.checkins.supplements.append(Supplement(name: "Vitamin C"))
        let repository = repository(); try repository.save(original)
        let bytes = try Data(contentsOf: repository.url)
        let store = LogbookStore(repository: repository)
        XCTAssertTrue(store.canEdit)
        let backup = try XCTUnwrap(store.supplementRepairBackupURL)
        XCTAssertEqual(try Data(contentsOf: backup), bytes)
        XCTAssertEqual(store.state.checkins.supplements.map(\.id), original.checkins.supplements.map(\.id))
        XCTAssertEqual(DailyHomeMetrics(state: store.state).dueSupplements.count, 3)
        for supplement in store.state.checkins.supplements { store.markSupplement(supplement, taken: true) }
        XCTAssertEqual(DailyHomeMetrics(state: store.state).takenSupplementCount, 3)
        XCTAssertEqual(try repository.load().checkins.doses.filter { $0.date == LocalDay.string() && $0.taken }.count, 3)
        let reopened = LogbookStore(repository: repository)
        XCTAssertEqual(reopened.supplementRepairBackupURL, backup)
        XCTAssertEqual(try Data(contentsOf: XCTUnwrap(reopened.supplementRepairBackupURL)), bytes)
    }
    @MainActor
    func testFailedRepairBackupPreservesOriginalFileAndDisablesEdits() throws {
        var original = try BackupImporter.preview(data: data(fixture()), current: .empty, options: options).candidate
        for i in original.checkins.supplements.indices { original.checkins.supplements[i].schedule = "weekdays"; original.checkins.supplements[i].weekdays = [] }
        let repository = repository(); try repository.save(original)
        let bytes = try Data(contentsOf: repository.url)
        try Data("blocked".utf8).write(to: repository.url.deletingLastPathComponent().appendingPathComponent("ImportSafetyBackups"))
        let store = LogbookStore(repository: repository)
        XCTAssertFalse(store.canEdit)
        XCTAssertNotNil(store.persistenceError)
        XCTAssertEqual(try Data(contentsOf: repository.url), bytes)
        XCTAssertEqual(store.state.checkins.supplements, original.checkins.supplements)
    }

}
