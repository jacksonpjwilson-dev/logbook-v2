import AppIntents
import SwiftUI
import WidgetKit

struct NutritionDeviceWidgetContent: View {
    let state: LogbookState
    let date: Date
    let family: WidgetFamily
    var previewWaterAction: (() -> Void)? = nil
    private var snapshot: WidgetNutritionSnapshot { WidgetNutritionSnapshot(state: state, date: date) }
    private var palette: ThemePalette { state.home.theme.palette.accented(for: .food) }
    private var small: Bool { family == .systemSmall }
    private var large: Bool { family == .systemLarge }

    var body: some View {
        VStack(spacing: small ? 4 : 8) {
            if !small {
                DashboardWidgetHeader(title: "Calories & macros remaining", symbol: "flame.fill", palette: palette, section: .food)
            }
            if family == .systemMedium {
                HStack(spacing: 16) {
                    ring.frame(width: 82, height: 82)
                    macroBars
                }.frame(maxHeight: .infinity)
            } else {
                ring.frame(maxWidth: .infinity).frame(height: small ? 62 : 142)
                macroBars
            }
            water
        }
        .padding(small ? 8 : 12)
        .foregroundStyle(palette.textColor)
        .font(.system(.body, design: palette.typography.bodyDesign))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("device-widget-nutrition")
    }

    private var ring: some View {
        NutritionRingPlot(totals: snapshot.totals, goals: snapshot.targets, palette: palette, concentric: large)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(snapshot.caloriesRemaining.map { "\(Int($0)) calories remaining" } ?? "Set calorie goal")
            .accessibilityIdentifier(large ? "device-widget-macro-rings" : "device-widget-calorie-ring")
    }

    private var calorieProgress: Double {
        guard let goal = snapshot.targets.calories, goal > 0 else { return 0 }
        return min(1, max(0, (snapshot.totals.calories ?? 0) / goal))
    }

    @ViewBuilder private var macroBars: some View {
        if large {
            HStack(alignment: .top, spacing: 8) {
                macroColumn("Protein", color: palette.semanticColor(.food), goal: snapshot.targets.protein, consumed: snapshot.totals.protein)
                macroColumn("Carbs", color: palette.semanticColor(.training), goal: snapshot.targets.carbohydrates, consumed: snapshot.totals.carbohydrates)
                macroColumn("Fat", color: palette.semanticColor(.achievements), goal: snapshot.targets.fat, consumed: snapshot.totals.fat)
            }
        } else {
            VStack(spacing: small ? 3 : 6) {
                macro("Protein", color: palette.graphicColor(.food), symbol: "dumbbell.fill", goal: snapshot.targets.protein, consumed: snapshot.totals.protein)
                macro("Carbs", color: palette.graphicColor(.training), symbol: "leaf.fill", goal: snapshot.targets.carbohydrates, consumed: snapshot.totals.carbohydrates)
                macro("Fat", color: palette.graphicColor(.achievements), symbol: "drop.fill", goal: snapshot.targets.fat, consumed: snapshot.totals.fat)
            }.frame(maxWidth: .infinity)
        }
    }

    private func macroColumn(_ title: String, color: Color, goal: Double?, consumed: Double?) -> some View {
        VStack(spacing: 4) {
            Text(title).font(.caption.weight(.semibold)).foregroundStyle(color)
            Text(goal.map { "\(Int(consumed ?? 0))/\(Int($0))g" } ?? "\(Int(consumed ?? 0))g")
                .font(.subheadline.weight(.semibold))
            Text(snapshot.remaining(goal: goal, eaten: consumed).map { "\(Int($0)) g left" } ?? "Set goal")
                .font(.caption2).foregroundStyle(palette.mutedColor)
        }.lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth: .infinity)
    }

    private func macro(_ title: String, color: Color, symbol: String, goal: Double?, consumed: Double?) -> some View {
        VStack(spacing: small ? 1 : 3) {
            HStack {
                Label(title, systemImage: symbol)
                Spacer(minLength: 2)
                Text(snapshot.remaining(goal: goal, eaten: consumed).map { "\(Int($0)) g left" } ?? "Set goal")
                    .foregroundStyle(palette.mutedColor)
            }.font(.system(size: small ? 8 : 11, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.8)
            GeometryReader { geometry in
                Capsule().fill(palette.progressTrackColor)
                Capsule().fill(color)
                    .frame(width: geometry.size.width * WidgetProgress.fraction(consumed ?? 0, goal: goal))
            }.frame(height: small ? 3 : 5)
        }
    }

    private var water: some View {
        HStack(spacing: 4) {
            Image(systemName: "drop.fill").foregroundStyle(palette.semanticColor(.hydration))
            Text(snapshot.waterGoal.map { "\(snapshot.waterMilliliters)/\($0) mL" } ?? "\(snapshot.waterMilliliters) mL")
                .lineLimit(1).minimumScaleFactor(0.6)
                .accessibilityIdentifier("device-widget-water-total")
            Spacer(minLength: 1)
            Group {
                if let previewWaterAction {
                    Button(action: previewWaterAction) { waterButtonLabel }
                } else {
                    Button(intent: AddWidgetWaterIntent()) { waterButtonLabel }
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Add 250 millilitres of water")
            .accessibilityIdentifier("device-widget-add-water")
        }
        .font(.system(size: small ? 8 : 11, weight: .semibold, design: palette.typography.displayDesign))
        .padding(.top, small ? 1 : 4)
    }

    private var waterButtonLabel: some View {
        Text("+250").font(.system(size: small ? 10 : 12, weight: .bold))
            .padding(.horizontal, small ? 5 : 10).padding(.vertical, small ? 5 : 7)
            .foregroundStyle(Color(hex: PaletteContrast.foreground(palette.onAccent, on: [palette.semanticHex(.hydration)])))
            .background(palette.semanticColor(.hydration), in: Capsule())
    }
}

struct NextWorkoutDeviceWidgetContent: View {
    let state: LogbookState
    let date: Date
    let family: WidgetFamily
    private var palette: ThemePalette { state.home.theme.palette.accented(for: .training) }
    private var workout: DashboardWorkoutSnapshot { DashboardWorkoutSnapshot(state: state, now: date) }
    private var template: WorkoutTemplate? { workout.template }
    private var active: WorkoutSession? { workout.status == .active ? workout.session : nil }
    private var title: String { workout.status == .rest ? "Rest day" : workout.session?.templateName ?? template?.name ?? "No workout planned" }
    private var exercises: [(String, Int)] {
        if let session = workout.session { return session.exercises.map { ($0.name, $0.sets.count) } }
        return template?.exercises.map { ($0.name, $0.sets.count) } ?? []
    }
    private var limit: Int { family == .systemSmall ? 2 : family == .systemMedium ? 3 : 7 }
    var body: some View {
        VStack(alignment: .leading, spacing: family == .systemSmall ? 6 : 10) {
            DashboardWidgetHeader(title: workout.status == .rest ? "Recovery" : workout.status == .completed ? "Workout completed" : active == nil ? "Next workout" : "Workout in progress", symbol: workout.status == .completed ? "checkmark.circle.fill" : workout.status == .rest ? "moon.stars" : "dumbbell.fill", palette: palette, section: workout.status == .rest ? .sleep : .training, compact: family == .systemSmall, completed: workout.status == .completed)
            if family == .systemMedium {
                HStack(alignment: .top, spacing: 12) {
                    heading.frame(maxWidth: .infinity, alignment: .leading)
                    exerciseList.frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                heading
                exerciseList
            }
            Spacer(minLength: 0)
            HStack {
                Text(workout.status == .completed || workout.status == .active ? "\(workout.completedSets)/\(workout.plannedSets) sets · \(workout.elapsedSeconds / 60) min" : "\(exercises.count) exercises · \(exercises.reduce(0) { $0 + $1.1 }) sets")
                    .font(.system(size: 10, weight: .medium)).foregroundStyle(palette.mutedColor)
                Spacer(minLength: 1)
                Image(systemName: "chevron.right").font(.caption.weight(.bold))
            }
        }
        .padding(12).foregroundStyle(palette.textColor)
        .font(.system(.body, design: palette.typography.bodyDesign))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("device-widget-next-workout")
    }
    private var heading: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.system(size: family == .systemSmall ? 18 : 23, weight: .bold, design: palette.typography.displayDesign))
                .lineLimit(2).minimumScaleFactor(0.7)
            if workout.status == .rest { Text(workout.next.map { "Next · " + $0.name } ?? "No upcoming workout").font(.system(size: 10)).foregroundStyle(palette.mutedColor).lineLimit(2) }
            if family != .systemSmall, let program = state.training.activeProgram, template != nil {
                Text(program.name).font(.system(size: 10, weight: .medium)).foregroundStyle(palette.mutedColor).lineLimit(1)
            }
        }
    }
    private var exerciseList: some View {
        VStack(alignment: .leading, spacing: family == .systemSmall ? 4 : 6) {
            if exercises.isEmpty {
                Text(template == nil ? "Create your plan in Training" : "Add exercises in Training")
                    .font(.caption).foregroundStyle(palette.mutedColor)
            } else {
                ForEach(Array(exercises.prefix(limit).enumerated()), id: \.offset) { _, exercise in
                    HStack {
                        Text(exercise.0).lineLimit(1)
                        Spacer(minLength: 2)
                        Text("\(exercise.1) sets").foregroundStyle(palette.mutedColor)
                    }.font(.system(size: family == .systemSmall ? 10 : 12))
                }
                if exercises.count > limit {
                    Text("+\(exercises.count - limit) more").font(.caption2).foregroundStyle(palette.mutedColor)
                }
            }
        }
    }
}
