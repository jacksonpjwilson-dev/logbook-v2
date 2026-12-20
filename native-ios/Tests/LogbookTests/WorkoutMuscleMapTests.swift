import XCTest
import SwiftUI
@testable import Logbook

final class WorkoutMuscleMapTests: XCTestCase {
    func testExerciseCatalogSearchUsesAliasesMusclesAndEquipmentTogether() throws {
        let exercise = ExerciseDefinition(id: "stable", name: "Dumbbell row", group: "Lats", secondary: ["Biceps"], equipment: "Dumbbell", aliases: ["Single arm row"], primaryMuscles: ["Lats", "Upper back"])
        XCTAssertTrue(exercise.matches(query: "single arm", muscle: "Lats", equipment: "Dumbbell"))
        XCTAssertTrue(exercise.matches(query: "upper back dumbbell"))
        XCTAssertFalse(exercise.matches(query: "row", muscle: "Chest"))
        XCTAssertFalse(exercise.matches(query: "row", equipment: "Barbell"))
        let old = Data(#"{"id":"legacy","name":"Custom curl","group":"Biceps","secondary":[],"equipment":"Cable","description":"Personal note","isCustom":true}"#.utf8)
        let loaded = try JSONDecoder().decode(ExerciseDefinition.self, from: old)
        XCTAssertEqual(loaded.primaryMuscleLabels, ["Biceps"])
        XCTAssertNil(loaded.demonstrationAsset)
        XCTAssertTrue(loaded.isCustom)
        XCTAssertEqual(try JSONDecoder().decode(ExerciseDefinition.self, from: JSONEncoder().encode(exercise)), exercise)
    }

    func testSixApprovedSplitsAndUnknownNames() {
        let back: Set<MuscleRegion> = [.upperBack, .lats, .lowerBack]
        let expected: [(String, Set<MuscleRegion>)] = [
            ("Back and Hamstrings", back.union([.hamstrings])),
            ("Chest and Shoulders", [.chest, .shoulders]),
            ("Back and Biceps", back.union([.biceps])),
            ("Shoulders and Triceps", [.shoulders, .triceps]),
            ("Quads and Hamstrings", [.quads, .hamstrings]),
            ("Arms and Calves", [.biceps, .triceps, .calves])
        ]
        for (title, regions) in expected {
            let configured = MuscleRegion.knownLegacySplitTargets(name: title)
            XCTAssertEqual(configured, regions, title)
            XCTAssertEqual(MuscleRegion.targets(name: title, exerciseMuscles: [], manual: configured.map(\.rawValue)), regions, title)
        }
        XCTAssertTrue(MuscleRegion.targets(name: "My back-to-basics day", exerciseMuscles: []).isEmpty)
        XCTAssertTrue(MuscleRegion.targets(name: "", exerciseMuscles: []).isEmpty)
        XCTAssertEqual(MuscleRegion.targets(name: "Back and Biceps", exerciseMuscles: ["Quadriceps"]), [.quads], "Real planned metadata takes priority over a title")
        XCTAssertEqual(MuscleRegion.targets(name: "Custom", exerciseMuscles: [], manual: ["calves", "unknown"]), [.calves])
        XCTAssertTrue(MuscleRegion.targets(name: "Back and Biceps", exerciseMuscles: [], manual: []).isEmpty)
    }

    func testExplicitTargetsOverrideExercisesAndNormalizeImportedLabels() {
        XCTAssertEqual(MuscleRegion.targets(name: "Chest and Shoulders", exerciseMuscles: [], manual: ["Chest", "Shoulders"]), [.chest, .shoulders])
        XCTAssertEqual(MuscleRegion.targets(name: "Custom", exerciseMuscles: ["Quadriceps"], manual: ["CHEST", " Shoulders "]), [.chest, .shoulders])
        XCTAssertTrue(MuscleRegion.targets(name: "Chest and Shoulders", exerciseMuscles: []).isEmpty, "New plans must not infer anatomical facts from titles")
        XCTAssertTrue(MuscleRegion.targets(name: "Custom", exerciseMuscles: ["Chest"], manual: []).isEmpty)
    }

    func testSecondaryMetadataRequiresMatchingCatalogueIdentity() {
        let catalogue = [ExerciseDefinition(id: "known", name: "Press", group: "Chest", secondary: ["Shoulders", "Triceps", "Chest"], equipment: "Barbell")]
        let known = WorkoutTemplate(name: "Press", exercises: [PlannedExercise(exerciseID: "known", name: "Press", muscle: "Chest", equipment: "Barbell")])
        XCTAssertEqual(known.secondaryTargets(in: catalogue), [.shoulders, .triceps])
        var neutral = known
        neutral.targetMuscleIDs = []
        XCTAssertTrue(neutral.secondaryTargets(in: catalogue).isEmpty, "An explicit neutral map must not reintroduce secondary highlights")
        let custom = WorkoutTemplate(name: "Press", exercises: [PlannedExercise(exerciseID: "custom", name: "Press", muscle: "Chest", equipment: "Barbell")])
        XCTAssertTrue(custom.secondaryTargets(in: catalogue).isEmpty, "An exercise name alone is not reliable secondary metadata")
    }

    func testLegacyPlanDecodesAndManualTargetsRoundTrip() throws {
        let id = UUID()
        let json = "{\"id\":\"\(id)\",\"name\":\"Custom\",\"exercises\":[],\"version\":1}"
        var plan = try JSONDecoder().decode(WorkoutTemplate.self, from: Data(json.utf8))
        XCTAssertNil(plan.targetMuscleIDs)
        XCTAssertTrue(plan.targetMuscles.isEmpty)
        plan.targetMuscleIDs = ["biceps", "calves"]
        let loaded = try JSONDecoder().decode(WorkoutTemplate.self, from: JSONEncoder().encode(plan))
        XCTAssertEqual(loaded.id, id)
        XCTAssertEqual(loaded.targetMuscles, [.biceps, .calves])
        XCTAssertTrue(loaded.exercises.isEmpty, "Targets never fabricate exercises or completion")
    }

    func testEveryRegionHasValidBundledPathsAndCorrectAnatomicalView() throws {
        let masks = AnatomyMask.all
        XCTAssertEqual(masks.count, 16)
        XCTAssertEqual(Set(masks.compactMap { MuscleRegion(rawValue: $0.group) }), Set(MuscleRegion.allCases))
        XCTAssertEqual(Set(masks.map(\.id)).count, masks.count)
        for mask in masks {
            let bounds = mask.nativePath.boundingRect
            XCTAssertFalse(mask.nativePath.isEmpty, mask.id)
            XCTAssertGreaterThan(bounds.width, 0, mask.id)
            XCTAssertGreaterThan(bounds.height, 0, mask.id)
            XCTAssertTrue(CGRect(x: 0, y: 0, width: 361.15625, height: 541.8666667).contains(bounds), mask.id)
        }
        for region in ["biceps", "quads", "chest", "abs"] { XCTAssertEqual(Set(masks.filter { $0.group == region }.map(\.view)), ["front"], region) }
        for region in ["upper_back", "lats", "lower_back", "hamstrings", "calves", "glutes", "triceps"] { XCTAssertEqual(Set(masks.filter { $0.group == region }.map(\.view)), ["back"], region) }
    }

    func testRelativeAndReflectedPathCommandsKeepOffsets() {
        let path = AnatomyPath.decode("M1 2l3 0v4h-3z", offset: CGPoint(x: 10, y: 20))
        XCTAssertEqual(path.boundingRect, CGRect(x: 11, y: 22, width: 3, height: 4))
        XCTAssertFalse(AnatomyPath.decode("M0 0C0 1 1 1 1 0s1 -1 1 0z").isEmpty)
        XCTAssertTrue(AnatomyPath.decode("M0").isEmpty)
        XCTAssertTrue(AnatomyPath.decode("M0 0Q1 2 3 4").isEmpty, "Unsupported vector commands fail closed")
    }
}
