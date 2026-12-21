import SwiftUI

/// System faces retain accessibility support without bundled font dependencies.
enum ThemeTypography: String {
    case rounded, modern, editorial, technical
    var displayDesign: Font.Design {
        switch self { case .rounded: .rounded; case .modern: .default; case .editorial: .serif; case .technical: .monospaced }
    }
    var bodyDesign: Font.Design { self == .rounded ? .rounded : .default }
}

enum NutritionVisualization: String, Codable, CaseIterable, Identifiable {
    case calorieRing, macroRings
    var id: String { rawValue }
    var title: String { self == .calorieRing ? "Calorie ring & macro bars" : "Concentric macro rings (Large)" }
}

enum WidgetSurfaceTreatment: String {
    case frosted, satin, solid
    case smokedGlass, metallicGlass, silverGlass, crystalGlass, graphiteGlass, slateGlass, sculptedGlass, performanceGlass
    var isCinematic: Bool { ![Self.frosted, .satin, .solid].contains(self) }
    var headerShadeOpacity: Double { 0.55 }
    var reflectionOpacity: Double { self == .metallicGlass ? 0.06 : 0.04 }
}

/// A single header contract for app and native widgets. Statistics remain separate.
struct DashboardWidgetHeader: View {
    let title: String
    let symbol: String
    let palette: ThemePalette
    var section: LogbookSection = .progress
    var compact = false
    var detail: String? = nil
    var completed = false
    var action: (() -> Void)? = nil
    var actionLabel: String? = nil
    var actionIdentifier: String? = nil
    var body: some View {
        HStack(alignment: .center, spacing: 5) {
            Text(title).font(.system(size: compact ? 9 : 10.5, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.8)
                .foregroundStyle(palette.mutedColor)
            Spacer(minLength: 2)
            if let detail { Text(detail).font(.system(size: compact ? 8 : 10, weight: .medium)).foregroundStyle(palette.mutedColor).lineLimit(1) }
            if let action {
                Button(action: action) { Image(systemName: symbol).frame(minWidth: 24, minHeight: 24).contentShape(Rectangle()) }
                    .buttonStyle(.plain).foregroundStyle(completed ? palette.completionGraphicColor : palette.graphicColor(section))
                    .accessibilityLabel(actionLabel ?? title).accessibilityIdentifier(actionIdentifier ?? "")
            } else {
                Image(systemName: symbol).font(.system(size: compact ? 10 : 12, weight: .medium)).foregroundStyle(completed ? palette.completionGraphicColor : palette.graphicColor(section))
            }
        }
    }
}

/// Theme-owned surfaces; category accents never affect material or wallpaper.
struct DashboardWidgetMaterial: View {
    let palette: ThemePalette
    var radius: CGFloat = 22
    var style: RoundedCornerStyle = .continuous
    var body: some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: style)
        ZStack {
            if palette.surfaceTreatment != .solid {
                shape.fill(palette.surfaceTreatment == .satin ? .thinMaterial : .ultraThinMaterial)
                    .opacity(0.18)
            }
            shape.fill(palette.surfaceColor.opacity(palette.cardOpacity))
            if palette.surfaceTreatment.isCinematic {
                shape.fill(LinearGradient(colors: [.white.opacity(palette.surfaceTreatment.reflectionOpacity), .clear, .black.opacity(0.08)], startPoint: .topLeading, endPoint: .bottomTrailing))
                shape.strokeBorder(LinearGradient(colors: [.white.opacity(0.30), palette.borderColor.opacity(0.06), .clear, palette.borderColor.opacity(0.18)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 0.65)
            }
            if palette.surfaceTreatment == .satin {
                shape.fill(LinearGradient(colors: [.white.opacity(palette.light ? 0.18 : 0.08), .clear, .black.opacity(0.04)], startPoint: .topLeading, endPoint: .bottomTrailing))
            }
        }
    }
}

struct NutritionMacroRings: View {
    let state: LogbookState
    let palette: ThemePalette
    var compact = false
    private var totals: NutritionTargets { state.nutritionTotals(on: LocalDay.string()) }
    private var goals: NutritionTargets { state.nutritionTargets(on: LocalDay.string()) }
    private var metrics: [(String, Double, Double?, LogbookSection)] {
        [("Protein", totals.protein ?? 0, goals.protein, .food), ("Carbs", totals.carbohydrates ?? 0, goals.carbohydrates, .training), ("Fat", totals.fat ?? 0, goals.fat, .achievements)]
    }
    var body: some View {
        GeometryReader { bounds in
            if bounds.size.height < 110 {
                VStack(spacing: 3) {
                    HStack(spacing: 6) {
                        ringPlot(diameter: min(48, max(36, bounds.size.height - 14)), tight: true)
                        VStack(alignment: .leading, spacing: 3) {
                            ForEach(Array(metrics.enumerated()), id: \.offset) { _, metric in
                                HStack(spacing: 2) {
                                    Text(metric.0).fontWeight(.semibold)
                                    Spacer(minLength: 0)
                                    Text(metric.2.map { "\(Int(metric.1))/\(Int($0))g" } ?? "\(Int(metric.1))g")
                                    Text(metric.2.map { metric.1 > $0 ? "+\(Int(metric.1 - $0)) over" : "\(Int(max(0, $0 - metric.1))) left" } ?? "Set goal").foregroundStyle(palette.mutedColor)
                                }.font(.system(size: 7)).lineLimit(1).minimumScaleFactor(0.8)
                            }
                        }.frame(maxWidth: .infinity)
                    }.frame(maxHeight: .infinity)
                    calorieCaption.font(.system(size: 7))
                }
            } else {
                VStack(spacing: compact ? 3 : 8) {
                    GeometryReader { geometry in
                        ringPlot(diameter: max(40, min(geometry.size.width, geometry.size.height)), tight: false)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }.frame(minHeight: compact ? 58 : 86)
                    calorieCaption.font(.system(size: compact ? 7 : 10))
                    HStack(alignment: .top, spacing: compact ? 3 : 7) {
                        ForEach(Array(metrics.enumerated()), id: \.offset) { _, metric in
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 3) { Circle().fill(palette.graphicColor(metric.3)).frame(width: 4, height: 4); Text(metric.0) }.font(.system(size: compact ? 7 : 9, weight: .semibold))
                                Text(metric.2.map { "\(Int(metric.1))/\(Int($0)) g" } ?? "\(Int(metric.1)) g · Set goal")
                                Text(metric.2.map { metric.1 > $0 ? "+\(Int(metric.1 - $0)) g over" : "\(Int(max(0, $0 - metric.1))) g left" } ?? "No target")
                            }.font(.system(size: compact ? 6.5 : 8)).foregroundStyle(palette.textColor).lineLimit(1).minimumScaleFactor(0.65).frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
            }
        }
        .foregroundStyle(palette.textColor)
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier("nutrition-concentric-rings")
        .accessibilityLabel(accessibilitySummary)
    }
    private var calorieCaption: some View {
        Text(goals.calories.map { "\(Int(totals.calories ?? 0)) / \(Int($0)) kcal consumed" } ?? "Set a calorie target")
            .foregroundStyle(palette.mutedColor).lineLimit(1).minimumScaleFactor(0.75)
    }
    private func ringPlot(diameter: CGFloat, tight: Bool) -> some View {
        NutritionRingPlot(totals: totals, goals: goals, palette: palette, concentric: !compact)
            .frame(width: diameter, height: diameter)
    }
    private var accessibilitySummary: String {
        let calories = goals.calories.map { String(Int(max(0, $0 - (totals.calories ?? 0)))) } ?? "target not set"
        return "Remaining calories: " + calories + ". Calories consumed: \(Int(totals.calories ?? 0)) of \(goals.calories.map { String(Int($0)) } ?? "target not set"). " + metrics.map { metric in
            let comparison = metric.2.map { target in metric.1 > target ? "over target by \(Int(metric.1 - target)) grams" : "remaining \(Int(max(0, target - metric.1))) grams" } ?? "target not set"
            return "\(metric.0): \(Int(metric.1)) of \(Int(metric.2 ?? 0)) grams, \(comparison)"
        }.joined(separator: ". ")
    }
}

enum DashboardWorkoutStatus: String, Codable { case unconfigured, undecided, planned, rest, active, completed }
struct DashboardWorkoutSnapshot {
    let status: DashboardWorkoutStatus
    let template: WorkoutTemplate?
    let session: WorkoutSession?
    let next: WorkoutTemplate?
    let completedSets: Int
    let plannedSets: Int
    let completedExercises: Int
    let elapsedSeconds: Int
    let personalRecordCount: Int
    init(state: LogbookState, now: Date = .now) {
        next = state.training.scheduledTemplate
        let plan = state.dailyJournal?.plans[LocalDay.string(now)]
        template = plan?.templateID.flatMap { id in
            guard state.training.activeProgram?.templateIDs.contains(id) != false else { return nil }
            return state.training.templates.first { $0.id == id }
        } ?? next
        if let active = state.training.activeSession {
            status = .active; session = active
        } else if let completed = state.training.visibleCompletedSessions.filter({ $0.localDate == LocalDay.string(now) && $0.finishedAt != nil }).max(by: { ($0.finishedAt ?? $0.startedAt) < ($1.finishedAt ?? $1.startedAt) }) {
            status = .completed; session = completed
        } else {
            session = nil
            status = plan?.intention == .rest ? .rest : template == nil ? .unconfigured : plan?.intention == .training ? .planned : .undecided
        }
        completedSets = session?.exercises.flatMap(\.sets).filter(\.completed).count ?? 0
        plannedSets = session?.exercises.flatMap(\.sets).count ?? template?.exercises.reduce(0) { $0 + $1.sets.count } ?? 0
        completedExercises = session?.exercises.filter { !$0.sets.isEmpty && $0.sets.allSatisfy(\.completed) }.count ?? 0
        if let session {
            let pausedNow = session.pausedAt.map { (session.finishedAt ?? now).timeIntervalSince($0) } ?? 0
            elapsedSeconds = max(0, Int((session.finishedAt ?? now).timeIntervalSince(session.startedAt) - session.pausedSeconds - pausedNow))
            personalRecordCount = status == .completed ? state.training.personalRecordEvents.filter { $0.sessionID == session.id }.count : 0
        } else { elapsedSeconds = 0; personalRecordCount = 0 }
    }
}

extension HomeState {
    @discardableResult
    mutating func introducePageSelectorTitles() -> Bool {
        guard pageSelectorIntroduced != true else { return false }
        pageSelectorIntroduced = true
        for index in pages.indices {
            if pages[index].name == "Food", pages[index].widgets.contains(where: { $0.kind == .meals }) { pages[index].name = "Nutrition" }
            if pages[index].name == "Progress & History", pages[index].widgets.contains(where: { $0.kind == .graph }) { pages[index].name = "Progress" }
        }
        return true
    }
}

/// All text is constrained to the innermost ring's safe square, not the outer circle.
/// The inscribed square prevents long grouped calorie values from touching the stroke.
enum NutritionRingLayout {
    static func metrics(diameter: CGFloat, concentric: Bool = true) -> (stroke: CGFloat, step: CGFloat, textWidth: CGFloat) {
        let diameter = max(0, diameter)
        let stroke = max(1, diameter * 0.045)
        let step = stroke * 1.55
        let hole = max(0, diameter - stroke * 2 - (concentric ? step * 4 : 0))
        return (stroke, step, max(0, hole * 0.68))
    }
}

struct NutritionRingPlot: View {
    let totals: NutritionTargets
    let goals: NutritionTargets
    let palette: ThemePalette
    var concentric = true
    var body: some View {
        GeometryReader { geometry in
            let diameter = max(0, min(geometry.size.width, geometry.size.height))
            let layout = NutritionRingLayout.metrics(diameter: diameter, concentric: concentric)
            let values: [(Double, Double?, LogbookSection)] = concentric ? [
                (totals.protein ?? 0, goals.protein, .food),
                (totals.carbohydrates ?? 0, goals.carbohydrates, .training),
                (totals.fat ?? 0, goals.fat, .achievements)
            ] : [(totals.calories ?? 0, goals.calories, .food)]
            ZStack {
                ForEach(Array(values.enumerated()), id: \.offset) { index, metric in
                    let inset = layout.stroke / 2 + CGFloat(index) * layout.step
                    let progress = WidgetProgress.fraction(metric.0, goal: metric.1)
                    Circle().inset(by: inset).stroke(palette.progressTrackColor, lineWidth: layout.stroke)
                    if progress > 0 {
                        Circle().inset(by: inset).trim(from: 0, to: progress)
                            .stroke(palette.graphicColor(metric.2), style: StrokeStyle(lineWidth: layout.stroke, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                    }
                }
                VStack(spacing: diameter < 85 ? 0 : 2) {
                    Text(goals.calories.map { max(0, $0 - (totals.calories ?? 0)).formatted(.number.precision(.fractionLength(0))) } ?? "—")
                        .font(.system(size: diameter * (concentric ? 0.16 : 0.23), weight: .bold, design: palette.typography.displayDesign))
                        .lineLimit(1).minimumScaleFactor(0.4)
                    Text(goals.calories == nil ? "Set goal" : "kcal left")
                        .font(.system(size: max(5, diameter * (concentric ? 0.065 : 0.10)), weight: .medium))
                        .foregroundStyle(palette.mutedColor).lineLimit(1).minimumScaleFactor(0.5)
                }
                .frame(width: layout.textWidth, height: layout.textWidth)
                .foregroundStyle(palette.textColor)
            }.frame(width: diameter, height: diameter)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

/// Geometry can transiently collapse while sheets and the keyboard change safe areas.
enum LayoutDimension {
    static func nonnegative(_ value: CGFloat) -> CGFloat { value.isFinite ? max(0, value) : 0 }
}
