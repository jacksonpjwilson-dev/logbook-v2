import SwiftUI
import UIKit

/// One functional Daily renderer for every theme and supported footprint.
struct DefaultDailyWidgetView: View {
    @EnvironmentObject private var store: LogbookStore
    let widget: HomeWidget
    let palette: ThemePalette
    let state: LogbookState
    var addFood: () -> Void = {}
    let openFood: () -> Void
    let openTraining: () -> Void
    let openCheckIn: (CheckInSection) -> Void
    let startWorkout: (WorkoutTemplate) -> Void

    var body: some View {
        switch widget.kind {
        case .calories:
            Button(action: openFood) { NutritionRemainingContent(state: state, palette: palette, size: widget.size, visualization: widget.nutritionVisualization ?? .calorieRing) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("home-widget-kcal")
                .accessibilityLabel("Calories and macros remaining. View Food.")
                .overlay(alignment: .bottomLeading) {
                    Button(action: addFood) {
                        if widget.size == .small { Image(systemName: "plus.circle.fill").font(.caption.weight(.semibold)) }
                        else { Label("Add Food", systemImage: "plus.circle.fill").font(.caption.weight(.semibold)) }
                    }.accessibilityLabel("Add Food")
                        .buttonStyle(.plain).foregroundStyle(palette.accentColor)
                        .padding(.horizontal, widget.size == .small ? 10 : 16).padding(.bottom, widget.size == .small ? 8 : 12).accessibilityIdentifier("home-calories-add-food")
                }
        case .nextWorkout: workoutWidget
        case .trainingStreak:
            HabitsContent(state: state, palette: palette, openCheckIn: openCheckIn)
                .accessibilityElement(children: .contain).accessibilityIdentifier("home-widget-streak")
        case .vitals:
            CheckInContent(state: state, palette: palette, openCheckIn: openCheckIn)
                .accessibilityElement(children: .contain).accessibilityIdentifier("home-widget-vitals")
        default: EmptyView()
        }
    }

    @ViewBuilder private var workoutWidget: some View {
        let status = DashboardWorkoutSnapshot(state: state).status
        if status == .active || status == .completed || status == .rest {
            DynamicWorkoutWidget(palette: palette, size: widget.size, openTraining: openTraining)
        } else { plannedWorkoutWidget }
    }

    private var plannedWorkoutWidget: some View {
        let workout = nextWorkout
        return GeometryReader { geometry in
            let narrow = geometry.size.width < 245
            let compressed = geometry.size.height < 175
            let tight = geometry.size.height < 125
            let spacious = geometry.size.height > 210
            let showingFuture = state.training.activeSession != nil && state.training.scheduledTemplate?.id != state.training.activeSession?.templateID
            DailyPanel(palette: palette) {
                VStack(alignment: .leading, spacing: 3) {
                    Button(action: openTraining) {
                        HStack(alignment: .top, spacing: 10) {
                            VStack(alignment: .leading, spacing: tight ? 1 : 4) {
                                HStack(spacing: 5) {
                                    DashboardWidgetHeader(title: workout.template == nil ? "Training setup" : store.dailyPlan().intention == .training ? "Today’s workout" : "Next workout", symbol: "dumbbell.fill", palette: palette, section: .training, compact: narrow, detail: workout.position.isEmpty ? nil : workout.position)
                                    if store.dailyPlan().intention == .undecided, workout.template != nil {
                                        Menu {
                                            Button("Train today") { store.setTrainingIntention(.training) }
                                            Button("Rest day") { store.setTrainingIntention(.rest) }
                                        } label: { Image(systemName: "sun.max").font(.system(size: 12)).frame(width: 24, height: 24).foregroundStyle(palette.semanticColor(.training)) }
                                        .accessibilityLabel("Plan today's training or rest")
                                        .accessibilityIdentifier("workout-day-plan")
                                    }
                                }
                                Text(workout.name).font(.system(size: tight ? (narrow ? 14 : 18) : compressed ? (narrow ? 16 : 21) : spacious ? 28 : narrow ? 19 : 23, weight: .bold, design: palette.typography.displayDesign))
                                    .lineLimit(narrow ? 2 : 1).minimumScaleFactor(0.82)
                                if !compressed && !showingFuture {
                                    Text(workout.muscles).font(.system(size: narrow ? 10 : 11.5)).lineLimit(1).foregroundStyle(palette.mutedColor)
                                }
                                Text("\(workout.exerciseCount) exercises · \(workout.setCount) sets · \(workout.duration.map { "~\($0) min" } ?? "Duration —")")
                                    .font(.system(size: tight ? 10 : narrow ? 9 : 11, weight: .medium)).lineLimit(1).minimumScaleFactor(0.8)
                                    .foregroundStyle(palette.mutedColor)
                                if geometry.size.height > 145 && !narrow && state.training.activeSession == nil {
                                    Text(workout.lastCompletion == "No previous completion" ? "Not completed yet" : "Last · \(workout.lastCompletion)")
                                        .font(.system(size: 10)).foregroundStyle(palette.mutedColor).lineLimit(1)
                                }
                                if spacious {
                                    ForEach(Array(workout.rows.prefix(geometry.size.height < 280 ? 3 : 4).enumerated()), id: \.offset) { _, row in
                                        HStack {
                                            Text(row.name).lineLimit(1)
                                            Spacer(minLength: 4)
                                            Text("\(row.sets) sets").foregroundStyle(palette.mutedColor)
                                        }.font(.system(size: 12)).padding(.top, 3)
                                    }
                                } else if geometry.size.height > 185, !workout.preview.isEmpty {
                                    Text(workout.preview).font(.system(size: 13)).foregroundStyle(palette.mutedColor).lineLimit(2)
                                }
                                if (!compressed || !narrow), let active = state.training.activeSession,
                                   let next = state.training.scheduledTemplate, next.id != active.templateID {
                                    Text("Up next · \(next.name)").font(.system(size: 11, weight: .semibold)).lineLimit(1)
                                }
                            }
                            if widget.size != .small && geometry.size.height > 100 {
                                MuscleGroupGraphic(muscles: workout.muscleNames, accent: palette.graphicColor(.training), secondaryMuscles: workout.secondaryMuscleNames)
                                    .frame(width: spacious ? 106 : 92, height: min(spacious ? 130 : 82, geometry.size.height * 0.5))
                                    .accessibilityHidden(true)
                            }
                        }
                        .foregroundStyle(palette.textColor)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("next-workout-card-open")
                    .accessibilityLabel(workout.accessibilityLabel)
                    HStack(spacing: 8) {
                        Button {
                            if state.training.activeSession != nil || state.dailyJournal?.plans[LocalDay.string()]?.intention == .rest { openTraining() }
                            else if let template = workout.template, !template.exercises.isEmpty { startWorkout(template) }
                            else { openTraining() }
                        } label: {
                            Text(state.training.activeSession != nil ? "Resume" : state.dailyJournal?.plans[LocalDay.string()]?.intention == .rest ? "Change Plan" : workout.template == nil ? (narrow ? "Plan" : "Plan Workout") : workout.exerciseCount == 0 ? "Add Exercises" : (narrow ? "Start" : "Start Workout"))
                                .font(.system(size: 12, weight: .bold))
                                .padding(.horizontal, 13).padding(.vertical, tight ? 5 : 8)
                                .foregroundStyle(palette.onAccentColor)
                                .background(palette.accentColor, in: Capsule())
                                .frame(minHeight: tight ? 32 : 38)
                        }
                        .buttonStyle(.plain).accessibilityIdentifier("start-next-workout")
                        .accessibilityLabel(state.training.activeSession != nil ? "Resume active workout" : state.dailyJournal?.plans[LocalDay.string()]?.intention == .rest ? "Change today's training plan" : workout.template == nil ? "Plan workout" : "Start workout")
                        Spacer(minLength: 0)
                        Button(action: openTraining) {
                            HStack(spacing: 4) { Text("View Workout"); Image(systemName: "chevron.right") }
                                .font(.system(size: narrow ? 10 : 12, weight: .semibold))
                                .frame(minHeight: tight ? 32 : compressed && narrow ? 28 : 44).contentShape(Rectangle())
                        }.buttonStyle(.plain).foregroundStyle(palette.accentColor)
                            .accessibilityIdentifier("view-next-workout")
                    }
                }.padding(tight ? 6 : compressed ? 8 : 12)
            }
            .accessibilityElement(children: .contain).accessibilityIdentifier("home-widget-next")
            .accessibilityLabel(workout.accessibilityLabel)
            .accessibilityValue(String(format: "%.2f|%.2f", geometry.size.width, geometry.size.height))
        }
    }

    private var nextWorkout: WorkoutSummary {
        let active = state.training.activeSession
        let template = active?.templateID.flatMap { id in state.training.templates.first { $0.id == id } } ?? DashboardWorkoutSnapshot(state: state).template
        let name = active?.templateName ?? template?.name ?? "No workout planned"
        let names = active?.exercises.map(\.name) ?? template?.exercises.map(\.name) ?? []
        let rows = active?.exercises.map { WorkoutPreviewRow(name: $0.name, sets: $0.sets.count) } ?? template?.exercises.map { WorkoutPreviewRow(name: $0.name, sets: $0.sets.count) } ?? []
        let groups = (active?.targetMuscles ?? template?.targetMuscles ?? []).map(\.rawValue).sorted()
        let sets = active?.exercises.reduce(0) { $0 + $1.sets.count } ?? template?.exercises.reduce(0) { $0 + $1.sets.count } ?? 0
        let last = state.training.visibleCompletedSessions.filter {
            (template != nil && $0.templateID == template?.id) || ($0.templateID == nil && $0.templateName == name)
        }.compactMap(\.finishedAt).max().map { RelativeDateTimeFormatter().localizedString(for: $0, relativeTo: .now) } ?? "No previous completion"
        let templates = state.training.activeProgram?.templateIDs ?? []
        let position = template.flatMap { t in templates.firstIndex(of: t.id) }.map { "\($0 + 1) of \(templates.count)" } ?? ""
        return WorkoutSummary(template: template, name: name, muscleNames: groups, secondaryMuscleNames: (active?.secondaryTargets(in: state.training.exercises) ?? template?.secondaryTargets(in: state.training.exercises) ?? []).map(\.rawValue).sorted(), exerciseCount: names.count, setCount: sets,
            duration: names.isEmpty ? nil : max(1, sets * 2 + names.count * 2 + 5), lastCompletion: last, position: position,
            preview: names.prefix(3).joined(separator: " · "), rows: rows)
    }
}

private struct WorkoutPreviewRow { let name: String; let sets: Int }

private struct WorkoutSummary {
    let template: WorkoutTemplate?
    let name: String
    let muscleNames: [String]
    let secondaryMuscleNames: [String]
    let exerciseCount: Int
    let setCount: Int
    let duration: Int?
    let lastCompletion: String
    let position: String
    let preview: String
    let rows: [WorkoutPreviewRow]
    var muscles: String { muscleNames.isEmpty ? "No exercises planned" : muscleNames.compactMap(MuscleRegion.init(rawValue:)).map(\.title).joined(separator: " · ") }
    var accessibilityLabel: String { "Next workout, \(name), \(exerciseCount) exercises, \(duration.map { "about \($0) minutes" } ?? "estimated duration unavailable"), \(lastCompletion). Primary targets: \(muscles). Secondary targets: \(secondaryMuscleNames.isEmpty ? "none recorded" : secondaryMuscleNames.compactMap(MuscleRegion.init(rawValue:)).map(\.title).joined(separator: ", ")). View Workout." }
}

private struct NutritionRemainingContent: View {
    let state: LogbookState
    let palette: ThemePalette
    let size: WidgetSize
    var visualization: NutritionVisualization = .calorieRing
    private var totals: NutritionTargets { state.nutritionTotals(on: LocalDay.string()) }
    private var goals: NutritionTargets { state.nutritionTargets(on: LocalDay.string()) }
    private var consumed: Double { totals.calories ?? 0 }
    private var remaining: Int { Int(max(0, (goals.calories ?? 0) - consumed)) }

    var body: some View {
        GeometryReader { geometry in
            let small = geometry.size.width < 250
            let vertical = size == .large
            let compactVertical = geometry.size.height < 280
            let tightHorizontal = !vertical && geometry.size.height < 135
            DailyPanel(palette: palette) {
                VStack(spacing: tightHorizontal ? 2 : vertical ? 7 : 4) {
                    DashboardWidgetHeader(title: "Calories & macros remaining", symbol: "flame.fill", palette: palette, section: .food, compact: small)
                    if visualization == .macroRings && size == .large {
                        NutritionMacroRings(state: state, palette: palette, compact: false).frame(maxHeight: .infinity)
                    } else if vertical {
                        ring(diameter: compactVertical ? max(65, min(100, geometry.size.height - 150)) : min(150, geometry.size.height * 0.37), caption: true)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                        macros(compact: compactVertical)
                    } else if small {
                        HStack(spacing: tightHorizontal ? 6 : 10) {
                            ring(diameter: max(tightHorizontal ? 28 : 42, min(58, geometry.size.height * (tightHorizontal ? 0.28 : 0.36))), caption: false)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(goals.calories.map { "\(Int(consumed)) / \(Int($0))" } ?? "Set your target")
                                    .font(.system(size: 12, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.8)
                                Text(goals.calories == nil ? "Calories from your food log" : "kcal logged")
                                    .font(.system(size: 9)).foregroundStyle(palette.mutedColor).lineLimit(2)
                            }.frame(maxWidth: .infinity, alignment: .leading)
                        }
                        if geometry.size.height < 145 { compactMacroColumns }
                        else { macros(compact: true) }
                    } else {
                        HStack(spacing: 16) {
                            ring(diameter: min(90, max(tightHorizontal ? 40 : 58, geometry.size.height * (tightHorizontal ? 0.40 : 0.52))), caption: true)
                            macros(compact: tightHorizontal)
                        }.frame(maxHeight: .infinity)
                    }
                    HStack { Spacer(); Text("View Food"); Image(systemName: "chevron.right") }
                        .font(.system(size: small ? 9 : 11, weight: .semibold)).foregroundStyle(palette.accentColor)
                }
                .foregroundStyle(palette.textColor)
                .padding(tightHorizontal ? (small ? 6 : 9) : small ? 9 : 12)
            }
        }
    }

    private func ring(diameter: CGFloat, caption: Bool) -> some View {
        VStack(spacing: 4) {
            NutritionRingPlot(totals: totals, goals: goals, palette: palette, concentric: false)
            .frame(width: diameter, height: diameter)
            if caption {
                Text(goals.calories.map { "\(Int(consumed).formatted()) / \(Int($0).formatted()) kcal logged" } ?? "Set a calorie target")
                    .font(.system(size: diameter > 100 ? 11 : 9, weight: .medium)).lineLimit(1).minimumScaleFactor(0.8)
                    .foregroundStyle(palette.mutedColor)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityIdentifier("calorie-progress-ring")
        .accessibilityLabel("Calories remaining, \(remaining) kilocalories. \(Int(consumed)) of \(Int(goals.calories ?? 0)) logged.")
    }

    private var compactMacroColumns: some View {
        HStack(spacing: 5) {
            compactMacro("Protein", consumed: totals.protein ?? 0, goal: goals.protein, color: palette.graphicColor(.food))
            compactMacro("Carbs", consumed: totals.carbohydrates ?? 0, goal: goals.carbohydrates, color: palette.graphicColor(.training))
            compactMacro("Fat", consumed: totals.fat ?? 0, goal: goals.fat, color: palette.graphicColor(.achievements))
        }.accessibilityIdentifier("calorie-macro-bars")
    }
    private func compactMacro(_ title: String, consumed: Double, goal: Double?, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.system(size: 8, weight: .semibold))
            Text(goal.map { "\(Int(consumed))/\(Int($0))g" } ?? "Set goal").font(.system(size: 7.5)).lineLimit(1).minimumScaleFactor(0.8)
            ProgressView(value: goal.map { $0 > 0 ? min(1, consumed / $0) : 0 } ?? 0).tint(color)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }

    private func macros(compact: Bool) -> some View {
        VStack(spacing: compact ? 3 : 6) {
            macro("Protein", consumed: totals.protein ?? 0, goal: goals.protein, color: palette.graphicColor(.food), compact: compact)
            macro("Carbs", consumed: totals.carbohydrates ?? 0, goal: goals.carbohydrates, color: palette.graphicColor(.training), compact: compact)
            macro("Fat", consumed: totals.fat ?? 0, goal: goals.fat, color: palette.graphicColor(.achievements), compact: compact)
        }.accessibilityIdentifier("calorie-macro-bars")
    }

    private func macro(_ title: String, consumed: Double, goal: Double?, color: Color, compact: Bool) -> some View {
        VStack(spacing: compact ? 2 : 3) {
            HStack(spacing: 5) {
                Text(title).font(.system(size: compact ? 9 : 11, weight: .semibold))
                Text(goal.map { "\(Int(consumed))/\(Int($0)) g" } ?? "Set goal")
                    .font(.system(size: compact ? 8 : 10)).foregroundStyle(palette.mutedColor)
                Spacer(minLength: 1)
                Text(goal.map { "\(Int(max(0, $0 - consumed))) g left" } ?? "—")
                    .font(.system(size: compact ? 8 : 10, weight: .medium)).lineLimit(1)
            }.lineLimit(1).minimumScaleFactor(0.8)
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(palette.progressTrackColor)
                    Capsule().fill(color).frame(width: proxy.size.width * (goal.map { $0 > 0 ? min(1, consumed / $0) : 0 } ?? 0))
                }
            }.frame(height: compact ? 3.5 : 6)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(Int(consumed)) of \(Int(goal ?? 0)) grams, \(goal.map { "\(Int(max(0, $0 - consumed))) grams remaining" } ?? "target not set")")
    }
}

private struct HabitsContent: View {
    let state: LogbookState
    let palette: ThemePalette
    let openCheckIn: (CheckInSection) -> Void
    private var metrics: DailyHomeMetrics { DailyHomeMetrics(state: state) }
    var body: some View {
        GeometryReader { geometry in
            let compact = geometry.size.height < 175
            let tight = geometry.size.height < 125
            DailyPanel(palette: palette) {
                VStack(alignment: .leading, spacing: tight ? 0 : compact ? 1 : 3) {
                    DashboardWidgetHeader(title: "Habits", symbol: "flame.fill", palette: palette, section: .achievements, compact: compact)
                    Text("\(metrics.perfectDayStreak)-day streak").font(.system(size: tight ? 12 : compact ? 15 : 21, weight: .bold, design: palette.typography.displayDesign)).lineLimit(1).minimumScaleFactor(0.8)
                    habit(.sleep, title: "Sleep", value: metrics.sleep.map { sleepDuration($0.durationMinutes) } ?? "Log", complete: metrics.sleep != nil, neutral: false, compact: compact, rowHeight: tight ? 20 : 22)
                    habit(.weight, title: "Weight", value: metrics.weight.map { weightText($0.kilograms) } ?? "Log", complete: metrics.weight != nil, neutral: false, compact: compact, rowHeight: tight ? 20 : 22)
                    habit(.supplements, title: "Supplements", value: metrics.dueSupplements.isEmpty ? "None due" : "\(metrics.takenSupplementCount)/\(metrics.dueSupplements.count)", complete: metrics.supplementsComplete, neutral: metrics.dueSupplements.isEmpty, compact: compact, rowHeight: tight ? 20 : 22)
                    Text("\(metrics.completedCount)/\(metrics.eligibleCount) complete")
                        .accessibilityIdentifier("habits-completion-count")
                        .font(.system(size: compact ? 9 : 10, weight: .medium)).foregroundStyle(palette.mutedColor)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }.padding(.horizontal, compact ? 8 : 10).padding(.top, tight ? 2 : compact ? 7 : 10).padding(.bottom, tight ? 5 : compact ? 7 : 10)
            }
        }
    }
    private func habit(_ section: CheckInSection, title: String, value: String, complete: Bool, neutral: Bool, compact: Bool, rowHeight: CGFloat) -> some View {
        Button { openCheckIn(section) } label: {
            HStack(spacing: 6) {
                Image(systemName: neutral ? "minus.circle" : complete ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: compact ? 10 : 12)).foregroundStyle(complete && !neutral ? palette.completionGraphicColor : palette.mutedColor)
                Text(title).font(.system(size: compact ? 10 : 12, weight: .medium)).lineLimit(1)
                Spacer(minLength: 2)
                Text(value).font(.system(size: compact ? 9 : 11)).foregroundStyle(palette.mutedColor).lineLimit(1)
            }.frame(maxWidth: .infinity, minHeight: rowHeight, maxHeight: .infinity).contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityIdentifier("habit-\(section.rawValue)")
            .accessibilityLabel("\(title), \(value), \(neutral ? "neutral" : complete ? "complete" : "incomplete"). Open \(title) check-in.")
    }
    private func weightText(_ kg: Double) -> String {
        (state.home.preferredWeightUnit == "lb" ? kg * 2.2046226218 : kg).formatted(.number.precision(.fractionLength(1))) + " " + state.home.preferredWeightUnit
    }
}

private struct CheckInContent: View {
    let state: LogbookState
    let palette: ThemePalette
    let openCheckIn: (CheckInSection) -> Void
    private var metrics: DailyHomeMetrics { DailyHomeMetrics(state: state) }
    var body: some View {
        GeometryReader { geometry in
            let compact = geometry.size.height < 175
            let tight = geometry.size.height < 125
            DailyPanel(palette: palette) {
                VStack(alignment: .leading, spacing: tight ? 2 : 5) {
                    DashboardWidgetHeader(title: "Daily check-in", symbol: "checklist", palette: palette, section: .progress, compact: compact, action: { openCheckIn(.supplements) }, actionLabel: "Open check-in checklist", actionIdentifier: "checkin-checklist")
                    HStack(spacing: 8) {
                        value(.sleep, title: "Sleep", symbol: "moon.fill", value: metrics.sleep.map { sleepDuration($0.durationMinutes) } ?? "—", compact: compact)
                        value(.weight, title: "Weight", symbol: "scalemass.fill", value: metrics.weight.map { weightText($0.kilograms) } ?? "—", compact: compact)
                    }.frame(maxHeight: .infinity)
                    Button { openCheckIn(.supplements) } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "pills.fill").foregroundStyle(metrics.supplementsComplete ? palette.completionGraphicColor : palette.graphicColor(.supplements))
                            Text("Supplements").font(.system(size: compact ? 10 : 11, weight: .medium)).lineLimit(1).layoutPriority(1)
                            Spacer(minLength: 0)
                            Text(metrics.dueSupplements.isEmpty ? "None due" : "\(metrics.takenSupplementCount)/\(metrics.dueSupplements.count)")
                                .font(.system(size: metrics.dueSupplements.isEmpty ? 10 : compact ? 11 : 14, weight: .semibold)).foregroundStyle(palette.mutedColor).lineLimit(1).minimumScaleFactor(0.8)
                        }.frame(maxWidth: .infinity, minHeight: compact ? 24 : 32).contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityIdentifier("checkin-supplements")
                        .accessibilityLabel("Supplements, \(metrics.dueSupplements.isEmpty ? "none due" : "\(metrics.takenSupplementCount) of \(metrics.dueSupplements.count) taken"). Open supplement check-in.")
                }.padding(tight ? 6 : 10)
            }
        }
    }
    private func value(_ section: CheckInSection, title: String, symbol: String, value: String, compact: Bool) -> some View {
        Button { openCheckIn(section) } label: {
            VStack(alignment: .leading, spacing: 4) {
                Label { Text(title).foregroundStyle(palette.mutedColor) } icon: {
                    Image(systemName: symbol).foregroundStyle((section == .sleep ? metrics.sleep != nil : metrics.weight != nil) ? palette.completionGraphicColor : palette.graphicColor(section == .sleep ? .sleep : .weight))
                }.font(.system(size: compact ? 10 : 11, weight: .medium))
                Text(value).font(.system(size: compact ? 18 : 24, weight: .bold, design: palette.typography.displayDesign)).lineLimit(1).minimumScaleFactor(0.5)
            }.frame(maxWidth: .infinity, minHeight: 40, maxHeight: .infinity, alignment: .leading).contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityIdentifier("checkin-\(section.rawValue)")
            .accessibilityLabel("\(title), \(value). Open \(title.lowercased()) check-in.")
    }
    private func weightText(_ kg: Double) -> String {
        (state.home.preferredWeightUnit == "lb" ? kg * 2.2046226218 : kg).formatted(.number.precision(.fractionLength(1))) + " " + state.home.preferredWeightUnit
    }
}

private struct DailyPanel<Content: View>: View {
    let palette: ThemePalette
    @ViewBuilder let content: () -> Content
    var body: some View {
        content().foregroundStyle(palette.textColor).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(LogbookPanel(palette: palette))
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .shadow(color: .black.opacity(palette.widgetShadowOpacity), radius: palette.widgetShadowRadius, y: 5)
    }
}

private func sleepDuration(_ minutes: Int) -> String {
    "\(minutes / 60)h \(minutes % 60)m"
}

/// Inline actions share the same scheduled-dose model as Check-In and history.
struct InteractiveSupplementWidget: View {
    @EnvironmentObject private var store: LogbookStore
    let size: WidgetSize
    let palette: ThemePalette
    let open: () -> Void
    @State private var date = Calendar.current.startOfDay(for: Date.now)
    @State private var undoIDs: [UUID] = []
    @State private var feedbackToken = 0
    private var metrics: DailyHomeMetrics { DailyHomeMetrics(state: store.state, date: date) }
    private func taken(_ id: UUID) -> Bool {
        store.state.checkins.doses.contains { $0.supplementID == id && $0.date == LocalDay.string(date) && $0.deletedAt == nil && $0.explicitlyMarked && $0.taken }
    }
    var body: some View {
        GeometryReader { geometry in
            let limit = max(0, min(size == .small ? 1 : 8, Int((geometry.size.height - 104) / 40)))
            DailyPanel(palette: palette) {
                VStack(alignment: .leading, spacing: 7) {
                    Button(action: open) {
                        DashboardWidgetHeader(title: "Supplements", symbol: "pills.fill", palette: palette, section: .supplements, compact: size == .small)
                    }.buttonStyle(.plain)
                    Text("\(metrics.takenSupplementCount)/\(metrics.dueSupplements.count) taken").font(.headline).foregroundStyle(palette.textColor).accessibilityIdentifier("supplement-widget-count")
                    if metrics.dueSupplements.isEmpty {
                        Button(store.state.checkins.supplements.contains(where: { $0.deletedAt == nil }) ? "None scheduled today" : "Set up supplements", action: open).font(.caption)
                    } else {
                        ForEach(Array(metrics.dueSupplements.prefix(limit))) { supplement in
                            Button {
                                let previous = taken(supplement.id)
                                store.markSupplement(supplement, taken: !previous, on: date)
                                if taken(supplement.id) != previous { feedbackToken += 1 }
                            } label: {
                                HStack(spacing: 6) {
                                    Image(systemName: taken(supplement.id) ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(taken(supplement.id) ? Color.green : palette.mutedColor)
                                    VStack(alignment: .leading, spacing: 1) {
                                        Text(supplement.name).lineLimit(1)
                                        if size != .small, let dose = supplement.doseDescription, !dose.isEmpty { Text(dose).font(.caption2).foregroundStyle(palette.mutedColor).lineLimit(1) }
                                    }
                                    Spacer(minLength: 0)
                                }.font(.caption).foregroundStyle(palette.textColor)
                            }.buttonStyle(.plain).accessibilityLabel("\(supplement.name), \(taken(supplement.id) ? "taken, undo" : "not taken, mark taken")").accessibilityIdentifier("supplement-widget-toggle-\(supplement.id)")
                        }
                        if metrics.dueSupplements.count > limit { Button("View all \(metrics.dueSupplements.count)", action: open).font(.caption) }
                        Spacer(minLength: 0)
                        if !undoIDs.isEmpty {
                            Button("Undo mark all") {
                                let previous = metrics.takenSupplementCount
                                store.markSupplements(Set(undoIDs), taken: false, on: date)
                                if metrics.takenSupplementCount != previous { feedbackToken += 1 }
                                undoIDs = []
                            }.font(.caption).accessibilityIdentifier("supplement-widget-undo-all")
                        } else if size != .small && !metrics.supplementsComplete {
                            Button("Mark all remaining taken") {
                                let pending = metrics.dueSupplements.filter { !taken($0.id) }
                                store.markSupplements(Set(pending.map(\.id)), taken: true, on: date)
                                undoIDs = pending.filter { taken($0.id) }.map(\.id)
                                if !undoIDs.isEmpty { feedbackToken += 1 }
                            }.font(.caption).accessibilityIdentifier("supplement-widget-mark-all")
                        }
                    }
                }.padding(12)
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in refreshDay() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in refreshDay() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in refreshDay() }
        .sensoryFeedback(.selection, trigger: feedbackToken)
    }
    private func refreshDay() {
        let today = Calendar.current.startOfDay(for: Date.now)
        if date != today { date = today; undoIDs = [] }
    }
}
