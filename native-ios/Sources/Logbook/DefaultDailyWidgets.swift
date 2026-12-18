import SwiftUI

/// One functional Daily renderer for every theme and supported footprint.
struct DefaultDailyWidgetView: View {
    @EnvironmentObject private var store: LogbookStore
    let widget: HomeWidget
    let palette: ThemePalette
    let state: LogbookState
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
            let spacious = geometry.size.height > 210
            let showingFuture = state.training.activeSession != nil && state.training.scheduledTemplate?.id != state.training.activeSession?.templateID
            DailyPanel(palette: palette) {
                VStack(alignment: .leading, spacing: 3) {
                    Button(action: openTraining) {
                        HStack(alignment: .top, spacing: 10) {
                            VStack(alignment: .leading, spacing: 4) {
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
                                Text(workout.name).font(.system(size: compressed ? (narrow ? 16 : 21) : spacious ? 28 : narrow ? 19 : 23, weight: .bold, design: .rounded))
                                    .lineLimit(narrow ? 2 : 1).minimumScaleFactor(0.82)
                                if !compressed && !showingFuture {
                                    Text(workout.muscles).font(.system(size: narrow ? 10 : 11.5)).lineLimit(1).foregroundStyle(palette.mutedColor)
                                }
                                Text("\(workout.exerciseCount) exercises · \(workout.setCount) sets · \(workout.duration.map { "~\($0) min" } ?? "Duration —")")
                                    .font(.system(size: narrow ? 9 : 11, weight: .medium)).lineLimit(1).minimumScaleFactor(0.8)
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
                                MuscleGroupGraphic(muscles: workout.muscleNames, accent: LogbookArea.training.accent(palette), secondaryMuscles: workout.secondaryMuscleNames)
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
                            else if let template = workout.template { startWorkout(template) }
                            else { openTraining() }
                        } label: {
                            Text(state.training.activeSession != nil ? "Resume" : state.dailyJournal?.plans[LocalDay.string()]?.intention == .rest ? "Change Plan" : workout.template == nil ? (narrow ? "Plan" : "Plan Workout") : (narrow ? "Start" : "Start Workout"))
                                .font(.system(size: 12, weight: .bold))
                                .padding(.horizontal, 13).padding(.vertical, 8)
                                .foregroundStyle(palette.onAccentColor)
                                .background(palette.accentColor, in: Capsule())
                                .frame(minHeight: 38)
                        }
                        .buttonStyle(.plain).accessibilityIdentifier("start-next-workout")
                        .accessibilityLabel(state.training.activeSession != nil ? "Resume active workout" : state.dailyJournal?.plans[LocalDay.string()]?.intention == .rest ? "Change today's training plan" : workout.template == nil ? "Plan workout" : "Start workout")
                        Spacer(minLength: 0)
                        Button(action: openTraining) {
                            HStack(spacing: 4) { Text("View Workout"); Image(systemName: "chevron.right") }
                                .font(.system(size: narrow ? 10 : 12, weight: .semibold))
                                .frame(minHeight: compressed && narrow ? 28 : 44).contentShape(Rectangle())
                        }.buttonStyle(.plain).foregroundStyle(palette.accentColor)
                            .accessibilityIdentifier("view-next-workout")
                    }
                }.padding(compressed ? 8 : 12)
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
        let groups = MuscleRegion.targets(name: name, exerciseMuscles: active?.exercises.map(\.muscle) ?? template?.exercises.map(\.muscle) ?? [], manual: template?.targetMuscleIDs).map(\.rawValue).sorted()
        let sets = active?.exercises.reduce(0) { $0 + $1.sets.count } ?? template?.exercises.reduce(0) { $0 + $1.sets.count } ?? 0
        let last = state.training.visibleCompletedSessions.filter {
            (template != nil && $0.templateID == template?.id) || ($0.templateID == nil && $0.templateName == name)
        }.compactMap(\.finishedAt).max().map { RelativeDateTimeFormatter().localizedString(for: $0, relativeTo: .now) } ?? "No previous completion"
        let templates = state.training.activeProgram?.templateIDs ?? []
        let position = template.flatMap { t in templates.firstIndex(of: t.id) }.map { "\($0 + 1) of \(templates.count)" } ?? ""
        return WorkoutSummary(template: template, name: name, muscleNames: groups, secondaryMuscleNames: template?.secondaryTargets(in: state.training.exercises).map(\.rawValue).sorted() ?? [], exerciseCount: names.count, setCount: sets,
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
            DailyPanel(palette: palette) {
                VStack(spacing: vertical ? 7 : 4) {
                    DashboardWidgetHeader(title: "Calories & macros remaining", symbol: "flame.fill", palette: palette, section: .food, compact: small)
                    if visualization == .macroRings {
                        NutritionMacroRings(state: state, palette: palette, compact: small || compactVertical).frame(maxHeight: .infinity)
                    } else if vertical {
                        ring(diameter: compactVertical ? max(65, min(100, geometry.size.height - 150)) : min(150, geometry.size.height * 0.37), caption: true)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                        macros(compact: compactVertical)
                    } else if small {
                        HStack(spacing: 10) {
                            ring(diameter: max(42, min(58, geometry.size.height * 0.36)), caption: false)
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
                            ring(diameter: min(90, max(58, geometry.size.height * 0.52)), caption: true)
                            macros(compact: false)
                        }.frame(maxHeight: .infinity)
                    }
                    HStack { Spacer(); Text("View Food"); Image(systemName: "chevron.right") }
                        .font(.system(size: small ? 9 : 11, weight: .semibold)).foregroundStyle(palette.accentColor)
                }
                .foregroundStyle(palette.textColor)
                .padding(small ? 9 : 12)
            }
        }
    }

    private func ring(diameter: CGFloat, caption: Bool) -> some View {
        VStack(spacing: 4) {
            ZStack {
                Circle().stroke(palette.trackColor, lineWidth: diameter > 80 ? 9 : 5)
                Circle().trim(from: 0, to: WidgetProgress.fraction(consumed, goal: goals.calories))
                    .stroke(palette.accentColor, style: StrokeStyle(lineWidth: diameter > 80 ? 9 : 5, lineCap: .round))
                    .rotationEffect(.degrees(-90)).opacity(WidgetProgress.fraction(consumed, goal: goals.calories) > 0 ? 1 : 0)
                VStack(spacing: 1) {
                    Text(goals.calories == nil ? "—" : remaining.formatted())
                        .font(.system(size: diameter * 0.24, weight: .bold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.7)
                    Text("kcal left").font(.system(size: diameter > 80 ? 10 : 7, weight: .medium))
                }.padding(5)
            }
            .frame(width: diameter, height: diameter)
            .accessibilityIdentifier("calorie-progress-ring")
            if caption {
                Text(goals.calories.map { "\(Int(consumed).formatted()) / \(Int($0).formatted()) kcal logged" } ?? "Set a calorie target")
                    .font(.system(size: diameter > 100 ? 11 : 9, weight: .medium)).lineLimit(1).minimumScaleFactor(0.8)
                    .foregroundStyle(palette.mutedColor)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Calories remaining, \(remaining) kilocalories. \(Int(consumed)) of \(Int(goals.calories ?? 0)) logged.")
    }

    private var compactMacroColumns: some View {
        HStack(spacing: 5) {
            compactMacro("Protein", consumed: totals.protein ?? 0, goal: goals.protein, color: LogbookArea.food.accent(palette))
            compactMacro("Carbs", consumed: totals.carbohydrates ?? 0, goal: goals.carbohydrates, color: LogbookArea.hydration.accent(palette))
            compactMacro("Fat", consumed: totals.fat ?? 0, goal: goals.fat, color: LogbookArea.recovery.accent(palette))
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
            macro("Protein", consumed: totals.protein ?? 0, goal: goals.protein, color: LogbookArea.food.accent(palette), compact: compact)
            macro("Carbs", consumed: totals.carbohydrates ?? 0, goal: goals.carbohydrates, color: LogbookArea.hydration.accent(palette), compact: compact)
            macro("Fat", consumed: totals.fat ?? 0, goal: goals.fat, color: LogbookArea.recovery.accent(palette), compact: compact)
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
                    Capsule().fill(palette.trackColor)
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
            let compact = geometry.size.height < 135
            DailyPanel(palette: palette) {
                VStack(alignment: .leading, spacing: compact ? 1 : 3) {
                    DashboardWidgetHeader(title: "Habits", symbol: "flame.fill", palette: palette, section: .achievements, compact: compact)
                    Text("\(metrics.perfectDayStreak)-day streak").font(.system(size: compact ? 15 : 21, weight: .bold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.8)
                    habit(.sleep, title: "Sleep", value: metrics.sleep.map { sleepDuration($0.durationMinutes) } ?? "Log", complete: metrics.sleep != nil, neutral: false, compact: compact)
                    habit(.weight, title: "Weight", value: metrics.weight.map { weightText($0.kilograms) } ?? "Log", complete: metrics.weight != nil, neutral: false, compact: compact)
                    habit(.supplements, title: "Supplements", value: metrics.dueSupplements.isEmpty ? "None due" : "\(metrics.takenSupplementCount)/\(metrics.dueSupplements.count)", complete: metrics.supplementsComplete, neutral: metrics.dueSupplements.isEmpty, compact: compact)
                    Text("\(metrics.completedCount)/\(metrics.eligibleCount) complete")
                        .font(.system(size: compact ? 9 : 10, weight: .medium)).foregroundStyle(palette.mutedColor)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                }.padding(.horizontal, compact ? 8 : 10).padding(.vertical, compact ? 7 : 10)
            }
        }
    }
    private func habit(_ section: CheckInSection, title: String, value: String, complete: Bool, neutral: Bool, compact: Bool) -> some View {
        Button { openCheckIn(section) } label: {
            HStack(spacing: 6) {
                Image(systemName: neutral ? "minus.circle" : complete ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: compact ? 10 : 12)).foregroundStyle(complete && !neutral ? palette.completionColor : palette.mutedColor)
                Text(title).font(.system(size: compact ? 10 : 12, weight: .medium)).lineLimit(1)
                Spacer(minLength: 2)
                Text(value).font(.system(size: compact ? 9 : 11)).foregroundStyle(palette.mutedColor).lineLimit(1)
            }.frame(maxWidth: .infinity, minHeight: 22, maxHeight: .infinity).contentShape(Rectangle())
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
            let compact = geometry.size.height < 135
            DailyPanel(palette: palette) {
                VStack(alignment: .leading, spacing: 5) {
                    DashboardWidgetHeader(title: "Daily check-in", symbol: "checklist", palette: palette, section: .progress, compact: compact, action: { openCheckIn(.supplements) }, actionLabel: "Open check-in checklist", actionIdentifier: "checkin-checklist")
                    HStack(spacing: 8) {
                        value(.sleep, title: "Sleep", symbol: "moon.fill", value: metrics.sleep.map { sleepDuration($0.durationMinutes) } ?? "—", compact: compact)
                        value(.weight, title: "Weight", symbol: "scalemass.fill", value: metrics.weight.map { weightText($0.kilograms) } ?? "—", compact: compact)
                    }.frame(maxHeight: .infinity)
                    Button { openCheckIn(.supplements) } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "pills.fill").foregroundStyle(metrics.supplementsComplete ? palette.completionColor : palette.semanticColor(.supplements))
                            Text("Supplements").font(.system(size: compact ? 10 : 11, weight: .medium)).lineLimit(1).layoutPriority(1)
                            Spacer(minLength: 0)
                            Text(metrics.dueSupplements.isEmpty ? "None due" : "\(metrics.takenSupplementCount)/\(metrics.dueSupplements.count)")
                                .font(.system(size: metrics.dueSupplements.isEmpty ? 10 : compact ? 11 : 14, weight: .semibold)).foregroundStyle(palette.mutedColor).lineLimit(1).minimumScaleFactor(0.8)
                        }.frame(maxWidth: .infinity, minHeight: compact ? 24 : 32).contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityIdentifier("checkin-supplements")
                        .accessibilityLabel("Supplements, \(metrics.dueSupplements.isEmpty ? "none due" : "\(metrics.takenSupplementCount) of \(metrics.dueSupplements.count) taken"). Open supplement check-in.")
                }.padding(10)
            }
        }
    }
    private func value(_ section: CheckInSection, title: String, symbol: String, value: String, compact: Bool) -> some View {
        Button { openCheckIn(section) } label: {
            VStack(alignment: .leading, spacing: 4) {
                Label { Text(title).foregroundStyle(palette.mutedColor) } icon: {
                    Image(systemName: symbol).foregroundStyle((section == .sleep ? metrics.sleep != nil : metrics.weight != nil) ? palette.completionColor : palette.semanticColor(section == .sleep ? .sleep : .weight))
                }.font(.system(size: compact ? 10 : 11, weight: .medium))
                Text(value).font(.system(size: compact ? 18 : 24, weight: .bold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.75)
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
