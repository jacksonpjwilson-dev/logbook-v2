import Foundation
import CryptoKit
import Security

struct BackupImportOptions {
    enum WeightUnit: String, CaseIterable { case kg, lb }
    enum NutrientBasis: String, CaseIterable {
        case per100, serving, perUnit
        var description: String {
            switch self {
            case .per100: return "per 100 g/mL; each foods per item"
            case .serving: return "per declared serving; each foods per item"
            case .perUnit: return "per 1 g/mL; each foods per item"
            }
        }
    }
    var weightUnit: WeightUnit
    var nutrientBasis: NutrientBasis
}

enum BackupImportError: LocalizedError {
    case invalid(String)
    var errorDescription: String? { if case .invalid(let message) = self { return message }; return nil }
}

struct BackupImportPreview {
    var candidate: LogbookState
    var sourceFingerprint: String
    var baseline: Data
    var counts: [String: Int]
    var warnings: [String]
    var conflicts: Int
    var alreadyImported: Bool
    var inactiveConfiguration: Data?
    var conflictDetails: [String] = []
    var mappedFoodCalories: Double = 0
}

/// Pure conversion: reading or previewing a file never changes the store.
/// Unmapped fields are retained verbatim in the portable legacy archive.
enum BackupImporter {
    static func fingerprint(_ data: Data) -> String { SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined() }
    static func identity(_ key: String) -> UUID {
        let bytes = Array(SHA256.hash(data: Data(("logbook-web-v1:" + key).utf8)).prefix(16))
        return UUID(uuid: (bytes[0],bytes[1],bytes[2],bytes[3],bytes[4],bytes[5],bytes[6],bytes[7],bytes[8],bytes[9],bytes[10],bytes[11],bytes[12],bytes[13],bytes[14],bytes[15]))
    }
    static func day(_ value: String) throws -> Date {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.isLenient = false
        guard value.count == 10, let date = formatter.date(from: value), formatter.string(from: date) == value else {
            throw BackupImportError.invalid("The backup contains an invalid calendar date. No data was imported.")
        }
        return date
    }
    private static func number(_ value: Any?) throws -> Double {
        guard let value = value as? NSNumber, CFGetTypeID(value) != CFBooleanGetTypeID(), value.doubleValue.isFinite, value.doubleValue >= 0 else {
            throw BackupImportError.invalid("A required numeric value is missing, negative or invalid. No data was imported.")
        }
        return value.doubleValue
    }
    private static func string(_ object: [String: Any], _ key: String) throws -> String {
        guard let value = object[key] as? String, !value.isEmpty else { throw BackupImportError.invalid("A required text field is missing. No data was imported.") }
        return value
    }
    /// Deliberately conservative aliases: do not conflate dose amounts or unrelated names.
    static func supplementKey(_ name: String) -> String {
        let key = name.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) }.map(String.init).joined()
        switch key {
        case "vitd", "vitamind": return "vitd"
        case "omega", "omega3": return "omega"
        default: return key
        }
    }

    /// Fix only the invalid schedule created by earlier imports, with archive-backed provenance.
    /// No IDs, doses, user-selected valid schedules or deleted records are changed.
    @discardableResult
    static func repairImportedSupplementSchedules(in state: inout LogbookState) -> Int {
        guard state.checkins.supplements.contains(where: { $0.deletedAt == nil && $0.schedule == "weekdays" && $0.weekdays.isEmpty }) else { return 0 }
        var importedIDs = Set<UUID>()
        for archive in state.legacyImports ?? [] {
            guard let root = try? JSONSerialization.jsonObject(with: archive.data) as? [String: Any],
                  let dates = root["supplements"] as? [String: [String: Any]] else { continue }
            for row in dates.values { for key in row.keys { importedIDs.insert(identity("supplement:" + key)) } }
        }
        var count = 0
        for index in state.checkins.supplements.indices {
            let record = state.checkins.supplements[index]
            guard importedIDs.contains(record.id), record.deletedAt == nil,
                  record.schedule == "weekdays", record.weekdays.isEmpty else { continue }
            state.checkins.supplements[index].schedule = "daily"
            count += 1
        }
        return count
    }

    static func preview(data: Data, current: LogbookState, options: BackupImportOptions, useIncomingConflicts: Bool = false) throws -> BackupImportPreview {
        guard !data.isEmpty, data.count <= 25_000_000,
              var root = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              root["foods"] is [[String: Any]], root["logs"] is [String: Any], root["foodLogs"] is [String: Any], root["split"] is [[String: Any]] else {
            throw BackupImportError.invalid("Choose an original web Logbook JSON export (maximum 25 MB). This is not a supported web backup.")
        }
        let canonical = try JSONSerialization.data(withJSONObject: root, options: [.sortedKeys])
        let hash = fingerprint(canonical + Data(("|" + options.weightUnit.rawValue + "|" + options.nutrientBasis.rawValue).utf8))
        var result = BackupImportPreview(candidate: current, sourceFingerprint: hash, baseline: try JSONEncoder.logbook.encode(current), counts: [:], warnings: [], conflicts: 0, alreadyImported: current.legacyImports?.contains { $0.id == hash } == true, inactiveConfiguration: nil)
        if result.alreadyImported { return result }
        if let config = root.removeValue(forKey: "firebaseConfig") {
            result.inactiveConfiguration = try JSONSerialization.data(withJSONObject: config, options: [.fragmentsAllowed, .sortedKeys])
        }
        func rows(_ name: String) throws -> [[String: Any]] {
            guard let rows = root[name] as? [[String: Any]] else { throw BackupImportError.invalid("The backup is missing the \(name) collection.") }; return rows
        }
        func dates(_ name: String) throws -> [String: Any] {
            guard let rows = root[name] as? [String: Any] else { throw BackupImportError.invalid("The backup is missing the \(name) collection.") }
            for key in rows.keys { _ = try day(key) }; return rows
        }
        var conflicts = 0
        var details: [String] = []
        // Keep existing records on collisions unless the user explicitly selects incoming values.
        // Tombstones always win; an old export must never resurrect deleted records.
        func merge<T: Identifiable & Encodable>(_ incoming: [T], into existing: inout [T], deleted: (T) -> Bool = { _ in false }) throws where T.ID: Hashable {
            for row in incoming {
                if let index = existing.firstIndex(where: { $0.id == row.id }) {
                    if try JSONEncoder.logbook.encode(existing[index]) != JSONEncoder.logbook.encode(row) {
                        conflicts += 1
                        let before = String(decoding: try JSONEncoder.logbook.encode(existing[index]), as: UTF8.self)
                        let after = String(decoding: try JSONEncoder.logbook.encode(row), as: UTF8.self)
                        details.append("Current: \(before)\nIncoming: \(after)")
                        if useIncomingConflicts && !deleted(existing[index]) { existing[index] = row }
                    }
                } else { existing.append(row) }
            }
        }
        for section in ["exerciseLib", "split", "foods", "meals"] {
            let ids = try rows(section).map { try string($0, "id") }
            guard Set(ids).count == ids.count else { throw BackupImportError.invalid("Duplicate identities inside the \(section) collection must be corrected before import.") }
        }
        var exercises: [ExerciseDefinition] = []
        for row in try rows("exerciseLib") {
            exercises.append(ExerciseDefinition(id: "web:" + (try string(row,"id")), name: try string(row,"name"), group: row["group"] as? String ?? "Other", equipment: "", isCustom: true))
        }
        var templates: [WorkoutTemplate] = []
        for row in try rows("split") {
            let id = try string(row,"id")
            guard let ids = row["exerciseIds"] as? [String] else { throw BackupImportError.invalid("Invalid workout split references.") }
            let planned = ids.map { key -> PlannedExercise in
                let exercise = exercises.first { $0.id == "web:" + key }
                return PlannedExercise(id: identity("plan:\(id):\(key)"), exerciseID: "web:" + key, name: exercise?.name ?? key, muscle: exercise?.group ?? "Other", equipment: exercise?.equipment ?? "", sets: [])
            }
            templates.append(WorkoutTemplate(id: identity("template:" + id), name: try string(row,"name"), exercises: planned))
        }
        var meals: [MealSlot] = []
        var mealMapping: [String: MealSlot] = [:]
        let archivedMeals = current.nutrition.archivedMeals ?? []
        var importedMealIDs = current.nutrition.importedMealIDs ?? [:]
        for row in try rows("meals") {
            let key = try string(row, "id"), name = try string(row, "label")
            let stableID = identity("meal:" + key)
            let existing = (current.nutrition.meals + archivedMeals).first { $0.id == (importedMealIDs[stableID.uuidString] ?? stableID) }
            let matches = current.nutrition.meals.filter { $0.name.trimmingCharacters(in: .whitespacesAndNewlines).caseInsensitiveCompare(name.trimmingCharacters(in: .whitespacesAndNewlines)) == .orderedSame }
            let meal = existing ?? (matches.count == 1 ? matches[0] : MealSlot(id: stableID, name: name))
            mealMapping[key] = meal
            importedMealIDs[stableID.uuidString] = meal.id
            if !archivedMeals.contains(where: { $0.id == meal.id }) && !meals.contains(where: { $0.id == meal.id }) { meals.append(meal) }
        }
        var foods: [FoodDefinition] = []
        var unconvertedFoods = 0
        for row in try rows("foods") {
            let unit = try string(row,"unit")
            guard ["g", "ml", "each"].contains(unit) else { unconvertedFoods += 1; continue }
            var basis = unit == "each" || options.nutrientBasis == .perUnit ? 1.0 : 100.0
            if options.nutrientBasis == .serving && unit != "each" {
                let serving = row["serving"] as? String ?? ""
                let prefix = String(serving.prefix { "0123456789.".contains($0) })
                guard let amount = Double(prefix), amount.isFinite, amount > 0,
                      serving.dropFirst(prefix.count).trimmingCharacters(in: .whitespaces).lowercased() == unit.lowercased() else { unconvertedFoods += 1; continue }
                basis = amount
            }
            foods.append(FoodDefinition(id: "web:" + (try string(row,"id")), name: try string(row,"name"), basisAmount: basis, basisUnit: unit, calories: try number(row["cal"]), protein: try number(row["p"]), carbohydrates: try number(row["c"]), fat: try number(row["f"]), source: "Imported web backup", isPersonal: true))
        }
        var foodLogs: [FoodLog] = []
        var unresolvedFoodLogs = 0
        for (date, value) in try dates("foodLogs").sorted(by: { $0.key < $1.key }) {
            guard let entries = value as? [[String: Any]] else { throw BackupImportError.invalid("Invalid food history.") }
            var occurrences: [String: Int] = [:]
            for row in entries {
                let key = try string(row,"id"), mealKey = try string(row,"meal")
                let quantity = try number(row["qty"])
                let group = key + ":" + mealKey
                let occurrence = occurrences[group, default: 0]; occurrences[group] = occurrence + 1
                guard let food = foods.first(where: { $0.id == "web:" + key }),
                      let meal = mealMapping[mealKey],
                      let multiplier = food.multiplier(for: quantity, unit: food.basisUnit) else { unresolvedFoodLogs += 1; continue }
                guard [food.calories, food.protein, food.carbohydrates, food.fat].allSatisfy({ ($0 * multiplier).isFinite }) else { throw BackupImportError.invalid("A food entry exceeds the supported numeric range.") }
                foodLogs.append(FoodLog(id: identity("foodlog:\(date):\(group):\(occurrence)"), foodID: food.id, foodName: food.name, mealID: meal.id, mealName: meal.name, date: date, quantity: quantity, unit: food.basisUnit, calories: food.calories * multiplier, protein: food.protein * multiplier, carbohydrates: food.carbohydrates * multiplier, fat: food.fat * multiplier, confirmedAt: try day(date)))
            }
        }
        var weights: [WeightLog] = []
        for (date,value) in try dates("bodyweight") {
            let weight = try number(value)
            guard weight > 0 else { throw BackupImportError.invalid("Weight must be greater than zero.") }
            weights.append(WeightLog(id: identity("weight:" + date), date: date, kilograms: weight * (options.weightUnit == .lb ? 0.45359237 : 1)))
        }
        var sleep: [SleepLog] = []
        for (date,value) in try dates("sleep") {
            guard let row = value as? [String: Any] else { throw BackupImportError.invalid("Invalid sleep history.") }
            let hours = try number(row["hours"])
            guard hours <= 24 else { throw BackupImportError.invalid("A sleep record exceeds 24 hours.") }
            let anchor = try day(date)
            var record = SleepLog(id: identity("sleep:" + date), wakeDate: date, bedtime: anchor, wakeTime: anchor, manualMinutes: Int((hours * 60).rounded()))
            record.importedDurationOnly = true; record.legacyQuality = row["quality"] as? String
            sleep.append(record)
        }
        var supplements: [Supplement] = [], doses: [SupplementDose] = []
        var unresolvedSupplementStatuses = 0
        for (date,value) in try dates("supplements").sorted(by: { $0.key < $1.key }) {
            guard let row = value as? [String: Any] else { throw BackupImportError.invalid("Invalid supplement history.") }
            for (key,value) in row.sorted(by: { $0.key < $1.key }) {
                guard let boolean = value as? NSNumber, CFGetTypeID(boolean) == CFBooleanGetTypeID(), let taken = value as? Bool else { throw BackupImportError.invalid("Invalid supplement status.") }
                let importedID = identity("supplement:" + key)
                let name = ["creatine":"Creatine","vitd":"Vitamin D","omega":"Omega"][key] ?? key
                let supplement: Supplement
                if let imported = current.checkins.supplements.first(where: { $0.id == importedID }) {
                    supplement = imported // Includes tombstones; never resurrect an old identity.
                } else {
                    let matches = current.checkins.supplements.filter { $0.deletedAt == nil && supplementKey($0.name) == supplementKey(name) }
                    guard matches.count <= 1 else { unresolvedSupplementStatuses += 1; continue }
                    supplement = matches.first ?? Supplement(id: importedID, name: name, schedule: "daily")
                }
                if !supplements.contains(where: { $0.id == supplement.id }) { supplements.append(supplement) }
                let existingDose = current.checkins.doses.first { $0.supplementID == supplement.id && $0.date == date }
                doses.append(SupplementDose(id: existingDose?.id ?? identity("dose:\(date):\(key)"), supplementID: supplement.id, supplementName: supplement.name, date: date, taken: taken, explicitlyMarked: taken))
            }
        }
        var sessions: [WorkoutSession] = []
        var archiveOnlyWorkouts = 0
        for (date,value) in try dates("logs").sorted(by: { $0.key < $1.key }) {
            guard let row = value as? [String: Any], let entries = row["exercises"] as? [String: [[String: Any]]] else { throw BackupImportError.invalid("Invalid workout history.") }
            var recorded: [WorkoutExercise] = []
            let order = row["exerciseIds"] as? [String] ?? []
            let keys = order.filter { entries[$0] != nil } + entries.keys.filter { !order.contains($0) }.sorted()
            for key in keys {
                var sets: [WorkoutSet] = []
                for (index,set) in (entries[key] ?? []).enumerated() {
                    let w = set["w"] as? String ?? "", r = set["r"] as? String ?? ""
                    guard !w.isEmpty, !r.isEmpty else { continue } // Blank/partial rows remain in the archive, never fabricated as completed sets.
                    guard let weight = Double(w), weight.isFinite, weight >= 0, let reps = Int(r), reps >= 0 else { throw BackupImportError.invalid("Invalid workout set value.") }
                    sets.append(WorkoutSet(id: identity("set:\(date):\(key):\(index)"), weightKg: weight * (options.weightUnit == .lb ? 0.45359237 : 1), reps: reps, completed: true))
                }
                guard !sets.isEmpty else { continue }
                let exercise = exercises.first { $0.id == "web:" + key || $0.name == key }
                recorded.append(WorkoutExercise(id: identity("exercise:\(date):\(key)"), exerciseID: exercise?.id ?? "web:" + key, name: exercise?.name ?? key, muscle: exercise?.group ?? "Other", equipment: "", sets: sets))
            }
            guard !recorded.isEmpty else { archiveOnlyWorkouts += 1; continue }
            let anchor = try day(date)
            var session = WorkoutSession(id: identity("session:" + date), templateName: row["programDay"] as? String ?? "Imported workout", templateVersion: 1, localDate: date, startedAt: anchor, finishedAt: anchor, notes: row["notes"] as? String ?? "", exercises: recorded)
            session.importedDateOnly = true
            sessions.append(session)
        }
        // Sorting keeps the conversion stable across JSON dictionary order and repeated exports.
        try merge(exercises, into: &result.candidate.training.exercises)
        try merge(templates, into: &result.candidate.training.templates)
        if !templates.isEmpty {
            var programs = result.candidate.training.availablePrograms
            try merge([WorkoutProgram(id: identity("program:web-split"), name: "Imported web split", templateIDs: templates.map(\.id))], into: &programs)
            result.candidate.training.programs = programs
        }
        try merge(foods, into: &result.candidate.nutrition.foods)
        try merge(meals, into: &result.candidate.nutrition.meals)
        result.candidate.nutrition.importedMealIDs = importedMealIDs
        try merge(foodLogs, into: &result.candidate.nutrition.logs, deleted: { $0.deletedAt != nil })
        try merge(weights.sorted { $0.date < $1.date }, into: &result.candidate.checkins.weights, deleted: { $0.deletedAt != nil })
        try merge(sleep.sorted { $0.wakeDate < $1.wakeDate }, into: &result.candidate.checkins.sleep, deleted: { $0.deletedAt != nil })
        try merge(supplements, into: &result.candidate.checkins.supplements, deleted: { $0.deletedAt != nil })
        try merge(doses.sorted { $0.id.uuidString < $1.id.uuidString }, into: &result.candidate.checkins.doses, deleted: { $0.deletedAt != nil })
        try merge(sessions, into: &result.candidate.training.completedSessions, deleted: { $0.deletedAt != nil })
        if let row = root["targets"] as? [String: Any] {
            let targets = NutritionTargets(calories: try number(row["cal"]), protein: try number(row["protein"]), carbohydrates: try number(row["carbs"]), fat: try number(row["fat"]))
            let hasTargets = current.nutrition.targets.calories != nil || current.nutrition.targets.protein != nil || current.nutrition.targets.carbohydrates != nil || current.nutrition.targets.fat != nil
            let changed = try JSONEncoder.logbook.encode(targets) != JSONEncoder.logbook.encode(current.nutrition.targets)
            if hasTargets && changed {
                conflicts += 1
                details.append("Nutrition targets differ. Current: " + String(decoding: try JSONEncoder.logbook.encode(current.nutrition.targets), as: UTF8.self) + "\nIncoming: " + String(decoding: try JSONEncoder.logbook.encode(targets), as: UTF8.self))
            }
            if !hasTargets || useIncomingConflicts {
                result.candidate.nutrition.targets = targets
                if var history = current.nutrition.targetHistory, !history.isEmpty {
                    let today = LocalDay.string()
                    history.removeAll { $0.effectiveDate == today }
                    history.append(NutritionTargetSnapshot(effectiveDate: today, targets: targets))
                    result.candidate.nutrition.targetHistory = history.sorted { $0.effectiveDate < $1.effectiveDate }
                }
            }
        }
        result.mappedFoodCalories = foodLogs.reduce(0) { $0 + $1.calories }
        result.conflicts = conflicts
        result.conflictDetails = details
        result.counts = ["Foods": foods.count, "Food entries": foodLogs.count, "Meals": meals.count, "Exercises": exercises.count, "Workout templates": templates.count, "Workouts with recorded sets": sessions.count, "Sleep records": sleep.count, "Weight records": weights.count, "Supplement definitions": supplements.count, "Supplement statuses": doses.count]
        result.warnings = [
            "All original sections are retained in an exportable legacy archive, including plans, overrides, photos, stamps, pantry, barcodes and incomplete rows. These archived fields are not activated as native schedules or image downloads.",
            "Imported split templates are available in the Imported web split program. Select that program in Training to use them; your active program is preserved. New imported supplements use Daily scheduling so they appear in check-in widgets; review their schedules after import. A unique matching active supplement keeps its existing identity, dose description and schedule.",
            "\(unresolvedSupplementStatuses) supplement statuses remain archive-only because more than one active supplement matches. Resolve those duplicates before retrying an updated import; no ambiguous identity was guessed.",
            "Only sets containing both weight and reps become recorded sets. No completion flag or workout times were exported; imported workouts show date only and no duration. \(archiveOnlyWorkouts) dates without complete sets remain archive-only.",
            "Sleep durations and original quality text are retained. Bed/wake times were not recorded and are not inferred.",
            "\(unresolvedFoodLogs) food entries and \(unconvertedFoods) food definitions remain archive-only because their food, meal or serving basis is unavailable. They are excluded from nutrition totals.",
            "Weight unit: \(options.weightUnit.rawValue). Food nutrients: \(options.nutrientBasis.description). These choices also apply to workout weights.",
            "Firebase configuration is retained privately in the device Keychain, inactive and excluded from portable archives. Keep your original file for complete recovery. No account, cloud connection, Health access, theme or Home layout is changed. Targets have no historical effective date."
        ]
        let archive = LegacyImportArchive(id: hash, importedAt: Date(), data: try JSONSerialization.data(withJSONObject: root, options: [.sortedKeys]), notes: result.warnings)
        result.candidate.legacyImports = (current.legacyImports ?? []) + [archive]
        return result
    }
}

/// Cloud settings are never executed or copied into App Group state / Watch payloads.
enum LegacyConfigurationVault {
    static func retain(_ data: Data, fingerprint: String) throws {
        let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword, kSecAttrService as String: "Logbook.InactiveLegacyConfiguration", kSecAttrAccount as String: fingerprint]
        let status = SecItemAdd(query.merging([kSecValueData as String: data, kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly]) { _, new in new } as CFDictionary, nil)
        guard status == errSecSuccess || status == errSecDuplicateItem else { throw BackupImportError.invalid("The inactive cloud configuration could not be secured. No records were imported.") }
    }
}
