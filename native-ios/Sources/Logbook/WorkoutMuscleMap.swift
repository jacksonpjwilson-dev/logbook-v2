import SwiftUI
import UIKit

/// Stable anatomical identities shared by metadata, manual targets and masks.
enum MuscleRegion: String, CaseIterable, Codable, Identifiable {
    case chest, shoulders, biceps, triceps, forearms, abs, obliques
    case upperBack = "upper_back", lats, lowerBack = "lower_back", glutes, quads, hamstrings, calves
    var id: String { rawValue }
    var title: String {
        switch self {
        case .upperBack: "Upper back"
        case .lowerBack: "Lower back"
        case .abs: "Abdominals"
        case .quads: "Quadriceps"
        default: rawValue.capitalized
        }
    }
    static func matching(_ metadata: String) -> Set<Self> {
        switch metadata.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "chest", "pectorals": [.chest]
        case "shoulders", "deltoids": [.shoulders]
        case "back": [.upperBack, .lats, .lowerBack]
        case "upper back", "upper_back", "traps", "trapezius": [.upperBack]
        case "lats", "latissimus dorsi": [.lats]
        case "lower back", "lower_back": [.lowerBack]
        case "biceps": [.biceps]
        case "triceps": [.triceps]
        case "arms": [.biceps, .triceps]
        case "forearms": [.forearms]
        case "abs", "abdominals", "core": [.abs]
        case "obliques": [.obliques]
        case "glutes": [.glutes]
        case "quads", "quadriceps": [.quads]
        case "hamstrings": [.hamstrings]
        case "calves": [.calves]
        default: [] // Ambiguous custom metadata must stay neutral.
        }
    }
    static func targets(name: String, exerciseMuscles: [String], manual: [String]? = nil) -> Set<Self> {
        // An explicit empty selection intentionally requests a neutral map.
        if let manual { return manual.reduce(into: Set<Self>()) { $0.formUnion(matching($1)) } }
        return exerciseMuscles.reduce(into: Set<Self>()) { $0.formUnion(matching($1)) }
    }

    /// Only used by the one-time migration of the six previously approved empty
    /// split templates. New plans never infer anatomy from an ambiguous title.
    static func knownLegacySplitTargets(name: String) -> Set<Self> {
        switch name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "back and hamstrings": return matching("back").union([.hamstrings])
        case "chest and shoulders": return [.chest, .shoulders]
        case "back and biceps": return matching("back").union([.biceps])
        case "shoulders and triceps": return [.shoulders, .triceps]
        case "quads and hamstrings": return [.quads, .hamstrings]
        case "arms and calves": return [.biceps, .triceps, .calves]
        default: return []
        }
    }
}

extension WorkoutTemplate {
    var targetMuscles: Set<MuscleRegion> {
        MuscleRegion.targets(name: name, exerciseMuscles: exercises.flatMap { $0.primaryMuscles ?? [$0.muscle] }, manual: targetMuscleIDs)
    }
    func secondaryTargets(in catalogue: [ExerciseDefinition]) -> Set<MuscleRegion> {
        if targetMuscleIDs != nil && targetMuscles.isEmpty { return [] }
        let metadata = exercises.flatMap { row in row.secondaryMuscles ?? catalogue.first { $0.id == row.exerciseID }?.secondary ?? [] }
        return metadata.reduce(into: Set<MuscleRegion>()) { $0.formUnion(MuscleRegion.matching($1)) }.subtracting(targetMuscles)
    }
}

extension WorkoutSession {
    var targetMuscles: Set<MuscleRegion> {
        MuscleRegion.targets(name: templateName, exerciseMuscles: exercises.flatMap { $0.primaryMuscles ?? [$0.muscle] }, manual: targetMuscleIDs)
    }
    func secondaryTargets(in catalogue: [ExerciseDefinition]) -> Set<MuscleRegion> {
        if targetMuscleIDs != nil && targetMuscles.isEmpty { return [] }
        let metadata = exercises.flatMap { row in row.secondaryMuscles ?? catalogue.first { $0.id == row.exerciseID }?.secondary ?? [] }
        return metadata.reduce(into: Set<MuscleRegion>()) { $0.formUnion(MuscleRegion.matching($1)) }.subtracting(targetMuscles)
    }
}

struct AnatomyMask: Decodable, Identifiable {
    let id: String
    let group: String
    let view: String
    let x: Double
    let y: Double
    let path: String
    static let all: [Self] = {
        guard let data = NSDataAsset(name: "anatomy-masks")?.data else { return [] }
        return (try? JSONDecoder().decode([Self].self, from: data)) ?? []
    }()
    var nativePath: Path { AnatomyPath.decode(path, offset: CGPoint(x: x, y: y)) }
}

/// The bundled authored masks use only M/L/H/V/C/S/Z; unsupported commands fail closed.
/// Coordinates and offsets share the original SVG's millimetre view box.
enum AnatomyPath {
    static func decode(_ data: String, offset: CGPoint = .zero) -> Path {
        let pattern = "[A-Za-z]|[-+]?(?:[0-9]*\\.[0-9]+|[0-9]+\\.?[0-9]*)(?:[eE][-+]?[0-9]+)?"
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return Path() }
        let ns = data as NSString
        let tokens = regex.matches(in: data, range: NSRange(location: 0, length: ns.length)).map { ns.substring(with: $0.range) }
        var result = Path(), index = 0, command = "", point = CGPoint.zero, origin = CGPoint.zero
        var previousControl: CGPoint?, previousCommand = ""
        func number() -> CGFloat? {
            guard index < tokens.count, let value = Double(tokens[index]), value.isFinite else { return nil }
            index += 1; return CGFloat(value)
        }
        while index < tokens.count {
            if tokens[index].first?.isLetter == true { command = tokens[index]; index += 1 }
            let relative = command == command.lowercased()
            let start = point
            func pair() -> CGPoint? {
                guard let x = number(), let y = number() else { return nil }
                return CGPoint(x: x + (relative ? start.x : 0), y: y + (relative ? start.y : 0))
            }
            switch command.uppercased() {
            case "M":
                guard let p = pair() else { return Path() }; result.move(to: p); point = p; origin = p
                command = relative ? "l" : "L"
            case "L":
                guard let p = pair() else { return Path() }; result.addLine(to: p); point = p
            case "H":
                guard let x = number() else { return Path() }; point.x = x + (relative ? start.x : 0); result.addLine(to: point)
            case "V":
                guard let y = number() else { return Path() }; point.y = y + (relative ? start.y : 0); result.addLine(to: point)
            case "C":
                guard let c1 = pair(), let c2 = pair(), let end = pair() else { return Path() }
                result.addCurve(to: end, control1: c1, control2: c2); point = end; previousControl = c2
            case "S":
                guard let c2 = pair(), let end = pair() else { return Path() }
                let c1: CGPoint
                if ["C", "S"].contains(previousCommand), let c = previousControl { c1 = CGPoint(x: 2 * start.x - c.x, y: 2 * start.y - c.y) }
                else { c1 = start }
                result.addCurve(to: end, control1: c1, control2: c2); point = end; previousControl = c2
            case "Z": result.closeSubpath(); point = origin; command = ""
            default: return Path()
            }
            previousCommand = command.uppercased()
            if !["C", "S"].contains(previousCommand) { previousControl = nil }
        }
        return result.applying(CGAffineTransform(translationX: offset.x, y: offset.y))
    }
}

struct MuscleGroupGraphic: View {
    let muscles: [String]
    let accent: Color
    var secondaryMuscles: [String] = []
    private var regions: Set<MuscleRegion> { muscles.reduce(into: []) { $0.formUnion(MuscleRegion.matching($1)) } }
    private var secondaryRegions: Set<MuscleRegion> {
        secondaryMuscles.reduce(into: Set<MuscleRegion>()) { $0.formUnion(MuscleRegion.matching($1)) }.subtracting(regions)
    }
    var body: some View {
        GeometryReader { geometry in
            let aspect: CGFloat = 361.15625 / 541.8666667
            let height = max(0, min(LayoutDimension.nonnegative(geometry.size.height), max(0, LayoutDimension.nonnegative(geometry.size.width) - 3) / (2 * aspect)))
            HStack(spacing: 3) {
                ForEach(["front", "back"], id: \.self) { view in
                    ZStack(alignment: .topLeading) {
                        Image("anatomy-matte-\(view)").resizable().scaledToFit()
                            .mask(Image("anatomy-\(view)").resizable().scaledToFit())
                        ForEach(AnatomyMask.all.filter { mask in
                            guard mask.view == view, let region = MuscleRegion(rawValue: mask.group) else { return false }
                            return regions.contains(region) || secondaryRegions.contains(region)
                        }) { mask in
                            mask.nativePath
                                .applying(CGAffineTransform(scaleX: height * aspect / 361.15625, y: height / 541.8666667))
                                .fill(accent.opacity(regions.contains(MuscleRegion(rawValue: mask.group) ?? .chest) ? 0.78 : 0.34))
                                .blendMode(.color)
                        }
                    }.frame(width: height * aspect, height: height)
                }
            }.frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(regions.isEmpty ? "Front and rear muscle map. No targets configured." : "Primary targets: \(regions.map(\.title).sorted().joined(separator: ", ")). Secondary targets: \(secondaryRegions.isEmpty ? "none recorded" : secondaryRegions.map(\.title).sorted().joined(separator: ", ")). Front and rear anatomical views.")
    }
}
