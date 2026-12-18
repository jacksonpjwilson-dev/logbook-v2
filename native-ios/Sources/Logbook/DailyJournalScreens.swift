import SwiftUI
import Charts

/// Shared purpose-built surfaces. Detail editors retain all archival and management actions.
struct JournalCard<Content: View>: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.logbookPageSection) private var pageSection
    let title: String
    let symbol: String
    let area: LogbookArea
    @ViewBuilder var content: Content
    var body: some View {
        let palette = store.state.home.theme.palette.accented(for: pageSection ?? area.section)
        VStack(alignment: .leading, spacing: 16) {
            Label(title, systemImage: symbol).font(.headline).foregroundStyle(area.accent(store.state.home.theme.palette))
            content
        }.frame(maxWidth: .infinity, alignment: .leading).padding(20)
            .background(LogbookPanel(palette: palette))
    }
}

struct TrainingIntentionControl: View {
    @EnvironmentObject private var store: LogbookStore
    var date: Date = .now
    var body: some View {
        let plan = store.dailyPlan(on: date)
        HStack {
            ForEach(TrainingIntention.allCases, id: \.self) { intention in
                Button { store.setTrainingIntention(intention, on: date) } label: {
                    Label(intention == .training ? "Train" : intention == .rest ? "Rest" : "Decide later", systemImage: intention == .training ? "dumbbell.fill" : intention == .rest ? "leaf.fill" : "ellipsis")
                        .font(.caption.bold()).frame(maxWidth: .infinity, minHeight: 44)
                        .background(plan.intention == intention ? LogbookArea.training.accent(store.state.home.theme.palette).opacity(0.2) : Color.clear, in: RoundedRectangle(cornerRadius: 12))
                }.buttonStyle(.plain).accessibilityIdentifier("intention-" + intention.rawValue)
                    .accessibilityAddTraits(plan.intention == intention ? .isSelected : [])
                    .disabled(intention == .training && store.state.training.scheduledTemplate == nil)
            }
        }
    }
}

struct DailyFirstOpenScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    @State private var stage = 0
    @State private var hours = 8
    @State private var minutes = 0
    @State private var weight = ""
    @State private var error: String?
    @State private var date = Date.now
    private var status: DayTracking { DayTracking(state: store.state, date: date) }
    private var title: String { stage == 0 ? "How much did you sleep last night?" : stage == 1 ? "What's your weight today?" : "Are you planning on training today?" }
    var body: some View {
        NavigationStack {
            ScrollView { VStack(alignment: .leading, spacing: 24) {
                Text(store.state.profileFirstName.map { "Hello, \($0)" } ?? "Your day, at a glance").font(.title3).foregroundStyle(store.state.home.theme.palette.mutedColor)
                HStack { ForEach(0..<3) { index in Capsule().fill(index <= stage ? LogbookArea.recovery.accent(store.state.home.theme.palette) : Color.secondary.opacity(0.2)).frame(height: 5) } }
                Text(title).font(.largeTitle.bold()).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: stage == 0 ? "moon.stars.fill" : stage == 1 ? "scalemass.fill" : "figure.strengthtraining.traditional")
                    .font(.system(size: 64, weight: .light)).foregroundStyle((stage == 0 ? LogbookArea.recovery : stage == 1 ? .weight : .training).accent(store.state.home.theme.palette)).frame(maxWidth: .infinity).accessibilityHidden(true)
                if stage == 0 {
                    if let recorded = status.sleepMinutes { Text("Already recorded: \(recorded / 60)h \(recorded % 60)m").font(.title2) }
                    else {
                        HStack {
                            Picker("Hours", selection: $hours) { ForEach(0...23, id: \.self) { Text("\($0) h").tag($0) } }
                            Picker("Minutes", selection: $minutes) { ForEach(0...59, id: \.self) { Text("\($0) min").tag($0) } }
                        }.pickerStyle(.wheel).frame(height: 150).accessibilityIdentifier("daily-sleep-input")
                    }
                } else if stage == 1 {
                    if let kg = status.weightKilograms { Text("Already recorded: \(displayWeight(kg)) \(store.state.home.preferredWeightUnit)").font(.title2) }
                    else {
                        HStack { TextField("Weight", text: $weight).keyboardType(.decimalPad).font(.system(size: 42, weight: .semibold, design: .rounded)).accessibilityIdentifier("daily-weight-input"); Text(store.state.home.preferredWeightUnit) }
                        if let previous = store.state.checkins.weights.filter({ $0.deletedAt == nil && $0.date < LocalDay.string(date) }).max(by: { $0.date < $1.date }) {
                            Text("Previous: \(displayWeight(previous.kilograms)) \(store.state.home.preferredWeightUnit) · \(previous.date)").font(.subheadline).foregroundStyle(store.state.home.theme.palette.mutedColor)
                        }
                    }
                } else {
                    Button { saveIntention(.training) } label: {
                        JournalCard(title: "Training Day", symbol: "dumbbell.fill", area: .training) { Text(store.state.training.scheduledTemplate?.name ?? "Create a program first").font(.title2.bold()); Text(store.state.training.scheduledTemplate?.targetMuscles.map(\.title).joined(separator: " · ") ?? "") }
                    }.buttonStyle(.plain).disabled(store.state.training.scheduledTemplate == nil).accessibilityIdentifier("daily-plan-training")
                    Button { saveIntention(.rest) } label: {
                        JournalCard(title: "Rest Day", symbol: "leaf.fill", area: .recovery) { Text("Recover today. Your next workout stays next.") }
                    }.buttonStyle(.plain).accessibilityIdentifier("daily-plan-rest")
                }
                Spacer(minLength: 0)
            }.padding(24) }.logbookPageStyle(.recovery)
                .safeAreaInset(edge: .bottom) {
                    VStack(spacing: 10) {
                        if let error { Text(error).foregroundStyle(.red).font(.footnote) }
                        if stage < 2 { Button(statusComplete ? "Continue" : "Save & Continue", action: save).journalPrimary(.recovery).frame(maxWidth: .infinity).accessibilityIdentifier("daily-save-continue") }
                        Button("Skip for Now", action: advance).frame(maxWidth: .infinity, minHeight: 44).accessibilityIdentifier("daily-skip-stage")
                    }.padding(.horizontal, 24).padding(.vertical, 10).background(.regularMaterial)
                }
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Dismiss") { dismiss() }.accessibilityIdentifier("daily-dismiss") } }
        }
    }
    private func saveIntention(_ intention: TrainingIntention) {
        store.setTrainingIntention(intention, on: date)
        guard store.dailyPlan(on: date).intention == intention, store.persistenceError == nil else { error = store.persistenceError ?? "Your plan could not be saved. Try again."; return }
        dismiss()
    }
    private var statusComplete: Bool { stage == 0 ? status.sleepMinutes != nil : status.weightKilograms != nil }
    private func displayWeight(_ kg: Double) -> String { String(format: "%.1f", store.state.home.preferredWeightUnit == "lb" ? kg * 2.2046226218 : kg) }
    private func advance() { error = nil; if stage < 2 { stage += 1 } else { dismiss() } }
    private func save() {
        guard Calendar.current.isDateInToday(date) else { error = "The day changed. Dismiss and reopen today's check-in."; return }
        if statusComplete { advance(); return }
        if stage == 0 {
            let total = hours * 60 + minutes
            guard total > 0 else { error = "Enter a sleep duration greater than zero."; return }
            // Duration-only entry: no fabricated measured bed/wake times.
            let wake = date
            guard store.addSleep(bedtime: wake.addingTimeInterval(-Double(total * 60)), wakeTime: wake, manualMinutes: total, durationOnly: true) else { error = "Sleep could not be saved. Your existing record is preserved."; return }
        } else {
            guard let value = Double(weight), store.addWeight(value, unit: store.state.home.preferredWeightUnit, date: date) else { error = "Enter a valid positive weight. Existing entries are preserved."; return }
        }
        advance()
    }
}

struct CheckInScreen: View {
    @EnvironmentObject private var store: LogbookStore
    let initialDate: Date
    let focusSection: CheckInSection?
    let sleepID: UUID?
    @State private var destination: CheckInSection?
    @State private var showEditor = false
    @State private var focusedJournal: CheckInSection?
    @State private var handledInitialFocus = false
    init(initialDate: Date = .now, focusSection: CheckInSection? = nil, sleepID: UUID? = nil) { self.initialDate = initialDate; self.focusSection = focusSection; self.sleepID = sleepID }
    var body: some View {
        Group {
            if sleepID != nil { CheckInEditorScreen(initialDate: initialDate, focusSection: focusSection, sleepID: sleepID) }
            else {
                switch focusedJournal {
                case .sleep: SleepJournalScreen(date: initialDate)
                case .weight: WeightJournalScreen(date: initialDate)
                case .supplements: SupplementJournalScreen(date: initialDate)
                default: dailyOverview
                }
            }
        }
        .onAppear { if !handledInitialFocus { handledInitialFocus = true; openRequestedSection(focusSection ?? store.focusedCheckInSection) } }
        .onChange(of: store.focusedCheckInSection) { _, focus in openRequestedSection(focus) }
    }
    private var dailyOverview: some View {
        ScrollView {
            VStack(spacing: 18) {
                Text(initialDate.formatted(date: .complete, time: .omitted)).font(.subheadline).foregroundStyle(store.state.home.theme.palette.mutedColor).frame(maxWidth: .infinity, alignment: .leading)
                NavigationLink { SleepJournalScreen(date: initialDate) } label: { overview("Sleep", value: sleepValue, action: "Log or edit sleep", symbol: "moon.fill", area: .recovery) }.buttonStyle(.plain)
                NavigationLink { WeightJournalScreen(date: initialDate) } label: { overview("Weight", value: weightValue, action: "Log or edit weight", symbol: "scalemass.fill", area: .weight) }.buttonStyle(.plain)
                NavigationLink { SupplementJournalScreen(date: initialDate) } label: { overview("Supplements", value: "\(status.takenCount)/\(status.dueCount) taken", action: "Today's checklist", symbol: "pills.fill", area: .supplements) }.buttonStyle(.plain)
                JournalCard(title: "Training", symbol: "dumbbell.fill", area: .training) {
                    Text(status.workoutCount > 0 ? "Workout completed" : store.dailyPlan(on: initialDate).intention == .rest ? "Rest day" : store.dailyPlan(on: initialDate).intention == .training ? "Training planned" : "Decide when you're ready").font(.title2.bold())
                    Text("Next: \(store.state.training.scheduledTemplate?.name ?? "No program")")
                    TrainingIntentionControl(date: initialDate)
                    NavigationLink("Open Training", destination: TrainingScreen())
                }
                Button("All records and recovery") { destination = nil; showEditor = true }
            }.padding(16)
        }.navigationTitle("Daily Check-In").logbookPageStyle(.recovery)
            .sheet(isPresented: $showEditor) { NavigationStack { CheckInEditorScreen(initialDate: initialDate, focusSection: destination, sleepID: sleepID).toolbar { ToolbarItem(placement: .cancellationAction) { Button("Done") { showEditor = false } } } } }

    }
    private func openRequestedSection(_ focus: CheckInSection?) {
        guard let focus else { return }
        focusedJournal = focus
        store.clearCheckInFocus()
    }
    private var status: DayTracking { .init(state: store.state, date: initialDate) }
    private var sleepValue: String { status.sleepMinutes.map { "\($0 / 60)h \($0 % 60)m" } ?? "Not recorded" }
    private var weightValue: String { status.weightKilograms.map { String(format: "%.1f %@", store.state.home.preferredWeightUnit == "lb" ? $0 * 2.2046226218 : $0, store.state.home.preferredWeightUnit) } ?? "Not recorded" }
    private func overview(_ title: String, value: String, action: String, symbol: String, area: LogbookArea) -> some View {
        JournalCard(title: title, symbol: symbol, area: area) { HStack { Text(value).font(.title.bold()); Spacer(); Image(systemName: "chevron.right") }; Text(action).font(.subheadline) }
    }
}

struct SleepJournalScreen: View {
    @EnvironmentObject private var store: LogbookStore
    var date: Date = .now
    @State private var editing = false
    @State private var addingNap = false
    private var records: [SleepLog] { Dictionary(grouping: store.state.checkins.sleep.filter { $0.deletedAt == nil && !$0.isNap && $0.durationMinutes > 0 && $0.wakeDate <= LocalDay.string(date) }, by: \.wakeDate).compactMap { $0.value.max { $0.wakeTime < $1.wakeTime } }.sorted { $0.wakeDate < $1.wakeDate } }
    private var weekKeys: [String] { DayTracking.weekKeys(ending: date) }
    private var week: [SleepLog] { let start = LocalDay.string(Calendar.current.date(byAdding: .day, value: -6, to: date) ?? date); return records.filter { $0.wakeDate >= start } }
    var body: some View {
        ScrollView { VStack(spacing: 18) {
            Text(date.formatted(date: .complete, time: .omitted)).font(.subheadline).foregroundStyle(store.state.home.theme.palette.mutedColor).frame(maxWidth: .infinity, alignment: .leading).accessibilityIdentifier("sleep-journal-date")
            JournalCard(title: "Last night's sleep", symbol: "moon.stars.fill", area: .recovery) {
                let today = records.last { $0.wakeDate == LocalDay.string(date) }
                Text(today.map { "\($0.durationMinutes / 60)h \($0.durationMinutes % 60)m" } ?? "Ready when you are").font(.largeTitle.bold())
                ProgressView(value: Double(today?.durationMinutes ?? 0), total: Double(max(1, store.state.checkins.sleepGoalMinutes)))
                Text("Goal \(store.state.checkins.sleepGoalMinutes / 60)h \(store.state.checkins.sleepGoalMinutes % 60)m").font(.subheadline)
                if let today, !today.isDurationOnly { Text("\(today.bedtime.formatted(date: .omitted, time: .shortened)) – \(today.wakeTime.formatted(date: .omitted, time: .shortened))").foregroundStyle(store.state.home.theme.palette.mutedColor) }
                Button(today == nil ? "Log Sleep" : "Edit Sleep") { editing = true }.journalPrimary(.recovery).accessibilityIdentifier("sleep-journal-log")
                Button("Log a nap") { addingNap = true }.buttonStyle(.bordered).accessibilityIdentifier("sleep-journal-nap")
            }
            JournalCard(title: "Seven nights", symbol: "chart.bar.fill", area: .recovery) {
                Chart {
                    ForEach(week) { log in BarMark(x: .value("Night", log.wakeDate), y: .value("Hours", Double(log.durationMinutes) / 60)).foregroundStyle(LogbookArea.recovery.accent(store.state.home.theme.palette)) }
                    RuleMark(y: .value("Goal", Double(store.state.checkins.sleepGoalMinutes) / 60)).lineStyle(StrokeStyle(dash: [4])).foregroundStyle(store.state.home.theme.palette.mutedColor)
                }.chartXScale(domain: weekKeys)
                    .chartXAxis { AxisMarks(values: weekKeys) { value in
                        AxisValueLabel { if let key = value.as(String.self), let day = LocalDay.formatter.date(from: key) { Text(day.formatted(.dateTime.weekday(.narrow))).foregroundStyle(store.state.home.theme.palette.mutedColor) } }
                    } }
                    .chartYAxis { AxisMarks { AxisGridLine(); AxisValueLabel().foregroundStyle(store.state.home.theme.palette.mutedColor) } }.frame(height: 190)
                Text(week.isEmpty ? "No recorded nights yet" : "Average \(String(format: "%.1f", Double(week.reduce(0) { $0 + $1.durationMinutes }) / Double(week.count) / 60)) hours · \(week.count) recorded nights")
            }
            NavigationLink("Sleep history", destination: CheckInCategoryHistoryScreen(category: .sleep))
            NavigationLink("Sleep preferences", destination: DailyPreferencesScreen())
        }.padding(16) }.navigationTitle("Sleep").logbookPageStyle(.recovery)
            .sheet(isPresented: $addingNap) { NavigationStack { CheckInEditorScreen(initialDate: date, focusSection: .sleep, startWithNap: true).toolbar { ToolbarItem(placement: .cancellationAction) { Button("Done") { addingNap = false } } } } }
            .sheet(isPresented: $editing) { NavigationStack { CheckInEditorScreen(initialDate: date, focusSection: .sleep, sleepID: records.last { $0.wakeDate == LocalDay.string(date) }?.id).toolbar { ToolbarItem(placement: .cancellationAction) { Button("Done") { editing = false } } } } }
    }
}

struct WeightJournalScreen: View {
    @EnvironmentObject private var store: LogbookStore
    var date: Date = .now
    @State private var value = ""
    @State private var error = false
    private var records: [WeightLog] { Dictionary(grouping: store.state.checkins.weights.filter { $0.deletedAt == nil && $0.kilograms.isFinite && $0.kilograms > 0 && $0.date <= LocalDay.string(date) }, by: \.date).compactMap { $0.value.last }.sorted { $0.date < $1.date } }
    private func amount(_ kg: Double) -> Double { store.state.home.preferredWeightUnit == "lb" ? kg * 2.2046226218 : kg }
    var body: some View {
        ScrollView { VStack(spacing: 18) {
            JournalCard(title: "Latest weigh-in", symbol: "scalemass.fill", area: .weight) {
                Text(records.last.map { "\(amount($0.kilograms).formatted(.number.precision(.fractionLength(1)))) \(store.state.home.preferredWeightUnit)" } ?? "Your next starting point").font(.largeTitle.bold())
                if let last = records.last { Text(last.date).foregroundStyle(store.state.home.theme.palette.mutedColor) }
                if records.count > 1 { Text("\(amount(records[records.count - 1].kilograms - records[records.count - 2].kilograms).formatted(.number.sign(strategy: .always()).precision(.fractionLength(1)))) \(store.state.home.preferredWeightUnit) since previous weigh-in") }
                HStack { TextField("Today's weight", text: $value).keyboardType(.decimalPad).textFieldStyle(.roundedBorder).accessibilityIdentifier("journal-weight-input"); Text(store.state.home.preferredWeightUnit) }
                Button("Log Weight") { if let number = Double(value), store.addWeight(number, unit: store.state.home.preferredWeightUnit, date: date, confirmedReplace: false) { value = "" } else { error = true } }.journalPrimary(.weight).accessibilityIdentifier("journal-weight-save")
                if records.contains(where: { $0.date == LocalDay.string(date) }) { NavigationLink("Edit today's weight", destination: CheckInEditorScreen(initialDate: date, focusSection: .weight)) }
            }
            JournalCard(title: "Weight trend", symbol: "chart.xyaxis.line", area: .weight) {
                let recent = Array(records.suffix(30)); let values = recent.map { amount($0.kilograms) }; let low = values.min() ?? 0; let high = values.max() ?? 1; let pad = max(0.5, (high - low) * 0.2)
                Chart(recent) { log in LineMark(x: .value("Date", LocalDay.formatter.date(from: log.date) ?? date), y: .value("Weight", amount(log.kilograms))); PointMark(x: .value("Date", LocalDay.formatter.date(from: log.date) ?? date), y: .value("Weight", amount(log.kilograms))) }.chartYScale(domain: (low - pad)...(high + pad))
                    .chartXAxis { AxisMarks { AxisGridLine(); AxisValueLabel().foregroundStyle(store.state.home.theme.palette.mutedColor) } }
                    .chartYAxis { AxisMarks { AxisGridLine(); AxisValueLabel().foregroundStyle(store.state.home.theme.palette.mutedColor) } }.frame(height: 220)
                if recent.isEmpty { Text("Record a weigh-in to start your trend.") }
            }
            NavigationLink("All weigh-ins", destination: CheckInCategoryHistoryScreen(category: .weight))
            NavigationLink("Units and preferences", destination: DailyPreferencesScreen())
        }.padding(16) }.navigationTitle("Weight").logbookPageStyle(.weight).alert("Weight not saved", isPresented: $error) { Button("OK", role: .cancel) {} } message: { Text("Enter a positive number. If today already has a record, use Edit today's weight.") }
    }
}

struct SupplementJournalScreen: View {
    @EnvironmentObject private var store: LogbookStore
    var date: Date = .now
    private var status: DayTracking { .init(state: store.state, date: date) }
    private var due: [Supplement] { store.state.checkins.supplements.filter { $0.deletedAt == nil && ($0.schedule.lowercased() == "daily" || $0.weekdays.contains(Calendar.current.component(.weekday, from: date))) } }
    var body: some View {
        ScrollView { VStack(spacing: 18) {
            JournalCard(title: "Today's routine", symbol: "pills.fill", area: .supplements) {
                Text("\(status.takenCount) of \(status.dueCount) taken").font(.largeTitle.bold())
                ProgressView(value: Double(status.takenCount), total: Double(max(1, status.dueCount))).tint(.green)
                ForEach(due) { supplement in
                    let taken = store.state.checkins.doses.contains { $0.supplementID == supplement.id && $0.date == LocalDay.string(date) && $0.deletedAt == nil && $0.taken && $0.explicitlyMarked }
                    Button { store.markSupplement(supplement, taken: !taken, on: date) } label: {
                        HStack { Image(systemName: taken ? "checkmark.circle.fill" : "circle").font(.title2).foregroundStyle(taken ? Color(hex: store.state.home.theme.palette.readable(store.state.home.theme.palette.light ? "#258467" : "#85DBB7")) : store.state.home.theme.palette.mutedColor); VStack(alignment: .leading) { Text(supplement.name).font(.headline); if let dose = supplement.doseDescription { Text(dose).font(.caption) } }; Spacer() }.frame(minHeight: 52)
                    }.buttonStyle(.plain).accessibilityLabel(taken ? "Undo \(supplement.name)" : "Mark \(supplement.name) taken").accessibilityValue(taken ? "Taken" : "Pending").accessibilityIdentifier("routine-toggle-\(supplement.id)")
                }
                if due.isEmpty { Text("No supplements scheduled for this date.") }
                Button("Mark All Taken") { for supplement in due { store.markSupplement(supplement, taken: true, on: date) } }.journalPrimary(.supplements).disabled(due.isEmpty || status.takenCount == status.dueCount)
            }
            NavigationLink("Manage routine", destination: CheckInEditorScreen(initialDate: date, focusSection: .supplements)).accessibilityIdentifier("supplement-manage")
            NavigationLink("Supplement history", destination: CheckInCategoryHistoryScreen(category: .supplements))
        }.padding(16) }.navigationTitle("Supplements").logbookPageStyle(.supplements)
    }
}

struct DailyPreferencesScreen: View {
    @EnvironmentObject private var store: LogbookStore
    var body: some View {
        Form {
            Section("Daily routine") { Toggle("Automatic daily check-in", isOn: Binding(get: { store.state.dailyJournal?.enabled ?? true }, set: store.setDailyCheckInEnabled)) }
            Section("Sleep") { Stepper("Sleep goal: \(store.state.checkins.sleepGoalMinutes) minutes", value: Binding(get: { store.state.checkins.sleepGoalMinutes }, set: store.setSleepGoal), in: 60...1440, step: 15); Text("Apple Health access remains disabled.") }
            Section("Weight") { Picker("Unit", selection: Binding(get: { store.state.home.preferredWeightUnit }, set: store.setWeightUnit)) { Text("Kilograms").tag("kg"); Text("Pounds").tag("lb") } }
            Section("Hydration") { Stepper("Goal: \(store.state.nutrition.waterGoalMilliliters ?? 3000) mL", value: Binding(get: { store.state.nutrition.waterGoalMilliliters ?? 3000 }, set: { store.setWaterGoal($0) }), in: 250...10000, step: 250) }
        }.navigationTitle("Daily preferences")
    }
}

struct TrainingScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @State private var active = false
    @State private var managing = false
    private var next: WorkoutTemplate? { DashboardWorkoutSnapshot(state: store.state).template }
    private var completedToday: Bool { DayTracking(state: store.state, date: .now).workoutCount > 0 }
    private var title: String { store.state.training.activeSession != nil ? "Workout in progress" : completedToday ? "Workout completed" : store.dailyPlan().intention == .rest ? "Rest Day" : store.dailyPlan().intention == .training ? "Training planned" : "Today's training" }
    var body: some View {
        ScrollView { VStack(spacing: 18) {
            JournalCard(title: title, symbol: store.dailyPlan().intention == .rest ? "leaf.fill" : "dumbbell.fill", area: .training) {
                if store.dailyPlan().intention == .rest && !completedToday && store.state.training.activeSession == nil { Text("Make room for recovery").font(.title.bold()); Text("Your cycle position is preserved.") }
                if let next {
                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(store.dailyPlan().intention == .rest ? "Up next" : "Next workout").font(.caption.bold()).foregroundStyle(store.state.home.theme.palette.mutedColor)
                            Text(next.name).font(.title.bold())
                            Text("\(next.exercises.count) exercises · \(next.exercises.reduce(0) { $0 + $1.sets.count }) planned sets").font(.subheadline)
                            if let program = store.state.training.activeProgram, let position = program.templateIDs.firstIndex(of: next.id) { Text("Workout \(position + 1) of \(program.templateIDs.count)").font(.caption) }
                        }
                        Spacer(minLength: 0)
                        MuscleGroupGraphic(muscles: next.targetMuscles.map(\.rawValue), accent: LogbookArea.training.accent(store.state.home.theme.palette), secondaryMuscles: next.secondaryTargets(in: store.state.training.exercises).map(\.rawValue)).frame(width: 105, height: 160).accessibilityLabel(next.targetMuscles.map(\.title).joined(separator: ", "))
                    }
                    if store.state.training.activeSession != nil { Button("Resume Workout") { active = true }.journalPrimary(.training).accessibilityIdentifier("training-active-session") }
                    else if store.dailyPlan().intention != .rest { Button("Start Workout") { store.startWorkout(next); active = store.state.training.activeSession != nil }.journalPrimary(.training).accessibilityIdentifier("training-start-next") }
                    NavigationLink("Preview Workout", destination: WorkoutTemplateScreen(templateID: next.id))
                } else { Text("Build your first training cycle").font(.title.bold()); Button("Create a program") { managing = true }.journalPrimary(.training) }
                TrainingIntentionControl()
            }
            JournalCard(title: "Your training cycle", symbol: "arrow.triangle.2.circlepath", area: .training) {
                Text("Choose a workout to preview. Hold a card to set it next.").font(.caption).foregroundStyle(store.state.home.theme.palette.mutedColor).accessibilityIdentifier("training-workouts-heading")
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(templates) { template in
                        NavigationLink(destination: WorkoutTemplateScreen(templateID: template.id)) {
                            VStack(alignment: .leading, spacing: 8) {
                                if template.id == next?.id { Label("Up next", systemImage: "play.fill").font(.caption.bold()) }
                                Text(template.name).font(.headline)
                                Text("\(template.exercises.count) exercises").font(.caption)
                            }.frame(maxWidth: .infinity, minHeight: 95, alignment: .leading).padding(12).background(LogbookArea.training.accent(store.state.home.theme.palette).opacity(template.id == next?.id ? 0.22 : 0.08), in: RoundedRectangle(cornerRadius: 16))
                        }.buttonStyle(.plain).accessibilityIdentifier("training-cycle-card-\(template.id)")
                            .contextMenu { Button("Set as Next Workout") { store.setNextWorkout(template.id) } }
                    }
                }
            }
            JournalCard(title: "This week", symbol: "calendar", area: .training) {
                HStack { ForEach(week, id: \.self) { date in
                    let count = DayTracking(state: store.state, date: date).workoutCount
                    VStack(spacing: 8) { Text(date.formatted(.dateTime.weekday(.narrow))).font(.caption); Image(systemName: count > 0 ? "checkmark" : "minus").frame(maxWidth: .infinity, minHeight: 34).background(count > 0 ? Color.blue : Color.secondary.opacity(0.12), in: RoundedRectangle(cornerRadius: 9)).foregroundStyle(count > 0 ? .white : store.state.home.theme.palette.textColor) }.accessibilityLabel("\(date.formatted(date: .complete, time: .omitted)), \(count) completed workouts")
                } }
                Text("\(store.state.training.visibleCompletedSessions.filter { $0.finishedAt != nil && $0.localDate >= LocalDay.string(week.first ?? .now) }.count) completed workouts this week").font(.headline)
                Text("Planned sessions are never counted as completed.").font(.caption).foregroundStyle(store.state.home.theme.palette.mutedColor)
            }
            NavigationLink("Training history", destination: WorkoutCalendarScreen(usesOwnNavigationStack: false)).accessibilityIdentifier("training-history")
            Button("Manage Program") { managing = true }.accessibilityIdentifier("training-manage-program")
        }.padding(16) }.navigationTitle("Training").logbookPageStyle(.training)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Menu { Button("Manage Program") { managing = true }; NavigationLink("Training preferences", destination: ReminderSettingsScreen()) } label: { Image(systemName: "ellipsis.circle") }.accessibilityLabel("Training options") } }
            .sheet(isPresented: $active) { ActiveWorkoutScreen() }
            .sheet(isPresented: $managing) { NavigationStack { ManageTrainingScreen().toolbar { ToolbarItem(placement: .cancellationAction) { Button("Done") { managing = false } } } } }
            .onAppear { presentActiveIfRequested() }
            .onChange(of: store.activeWorkoutPresentationRequest) { _, _ in presentActiveIfRequested() }
    }
    private func presentActiveIfRequested() {
        guard store.activeWorkoutPresentationRequest != nil else { return }
        active = store.state.training.activeSession != nil; store.consumeActiveWorkoutPresentationRequest()
    }
    private var templates: [WorkoutTemplate] {
        guard let program = store.state.training.activeProgram else { return store.state.training.templates }
        return program.templateIDs.compactMap { id in store.state.training.templates.first { $0.id == id } }
    }
    private var week: [Date] { let start = Calendar.current.dateInterval(of: .weekOfYear, for: .now)?.start ?? .now; return (0..<7).compactMap { Calendar.current.date(byAdding: .day, value: $0, to: start) } }
}

struct HydrationJournalScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @State private var quantity = ""
    @State private var undoWater: UUID?
    private var entries: [WaterLog] { store.state.nutrition.water.filter { $0.deletedAt == nil && $0.date == LocalDay.string() }.sorted { $0.createdAt > $1.createdAt } }
    var body: some View {
        ScrollView { VStack(spacing: 18) {
            JournalCard(title: "Today's water", symbol: "drop.fill", area: .hydration) {
                let total = entries.reduce(0) { $0 + $1.milliliters }; let goal = store.state.nutrition.waterGoalMilliliters ?? 3000
                ZStack {
                    Circle().stroke(store.state.home.theme.palette.trackColor, lineWidth: 12)
                    Circle().trim(from: 0, to: Double(max(0, min(total, goal))) / Double(max(1, goal)))
                        .stroke(LogbookArea.hydration.accent(store.state.home.theme.palette), style: StrokeStyle(lineWidth: 12, lineCap: .round)).rotationEffect(.degrees(-90))
                    VStack(spacing: 8) {
                        Image(systemName: "drop.fill").font(.title2).foregroundStyle(LogbookArea.hydration.accent(store.state.home.theme.palette))
                        Text("\(total) mL").font(.title.bold()).minimumScaleFactor(0.7)
                        Text("of \(goal) mL").font(.caption).foregroundStyle(store.state.home.theme.palette.mutedColor)
                    }.padding(18)
                }.frame(width: 180, height: 180).frame(maxWidth: .infinity).padding(.vertical, 8)
                    .accessibilityElement(children: .ignore).accessibilityLabel("Water, \(total) of \(goal) milliliters").accessibilityIdentifier("hydration-progress-ring")
                HStack { ForEach(presets, id: \.self) { amount in Button("+\(amount)") { store.addWater(amount) }.buttonStyle(.bordered).frame(minHeight: 44) } }
                HStack { TextField("Custom mL", text: $quantity).keyboardType(.numberPad).textFieldStyle(.roundedBorder); Button("Add") { if let amount = Int(quantity), (1...5000).contains(amount) { store.addWater(amount); quantity = "" } }.disabled(Int(quantity).map { !(1...5000).contains($0) } ?? true) }
            }
            JournalCard(title: "Today's entries", symbol: "clock", area: .hydration) {
                if entries.isEmpty { Text("No water recorded yet.") }
                ForEach(entries) { log in HStack { Text("\(log.milliliters) mL"); Spacer(); Text(log.createdAt.formatted(date: .omitted, time: .shortened)).foregroundStyle(store.state.home.theme.palette.mutedColor); Button(role: .destructive) { store.removeWater(log.id); undoWater = log.id } label: { Image(systemName: "trash").frame(width: 44, height: 44) }.accessibilityLabel("Remove \(log.milliliters) mL") } }
                if let id = undoWater { Button("Undo removal") { _ = store.restoreDeletedWaterLog(id); undoWater = nil } }
            }
            NavigationLink("Hydration preferences", destination: DailyPreferencesScreen())
        }.padding(16) }.navigationTitle("Hydration").logbookPageStyle(.hydration)
    }
    private var presets: [Int] { var result = [250, 500]; if let amount = store.state.nutrition.water.filter({ $0.deletedAt == nil }).max(by: { $0.createdAt < $1.createdAt })?.milliliters, !result.contains(amount) { result.insert(amount, at: 0) }; return result }
}

struct HistoryScreen: View {
    @EnvironmentObject private var store: LogbookStore
    var initialDate: String? = nil
    @State private var range = 30
    private var start: Date { Calendar.current.date(byAdding: .day, value: -range + 1, to: .now) ?? .now }
    private var weights: [WeightLog] { store.state.checkins.weights.filter { $0.deletedAt == nil && $0.date >= LocalDay.string(start) && $0.date <= LocalDay.string() }.sorted { $0.date < $1.date } }
    var body: some View {
        Group {
            if let initialDate { HistoryDetailScreen(initialDate: initialDate) }
            else { overview }
        }
    }
    private var overview: some View {
        ScrollView { VStack(spacing: 18) {
            Picker("Time range", selection: $range) { ForEach([7, 30, 90], id: \.self) { Text("\($0) days").tag($0) } }.pickerStyle(.segmented)
            JournalCard(title: "Weight trend", symbol: "chart.xyaxis.line", area: .weight) {
                let values = weights.map { displayed($0.kilograms) }; let low = values.min() ?? 0; let high = values.max() ?? 1; let pad = max(0.5, (high - low) * 0.2)
                Chart(weights) { record in
                    LineMark(x: .value("Date", LocalDay.formatter.date(from: record.date) ?? .now), y: .value("Weight", displayed(record.kilograms)))
                    PointMark(x: .value("Date", LocalDay.formatter.date(from: record.date) ?? .now), y: .value("Weight", displayed(record.kilograms)))
                }.chartYScale(domain: (low - pad)...(high + pad))
                    .chartXAxis { AxisMarks { AxisGridLine(); AxisValueLabel().foregroundStyle(store.state.home.theme.palette.mutedColor) } }
                    .chartYAxis { AxisMarks { AxisGridLine(); AxisValueLabel().foregroundStyle(store.state.home.theme.palette.mutedColor) } }.frame(height: 200)
                if let latest = weights.last { Text("Latest \(displayed(latest.kilograms).formatted(.number.precision(.fractionLength(1)))) \(store.state.home.preferredWeightUnit)").font(.headline) } else { Text("No weigh-ins in this range") }
                NavigationLink("Weight history", destination: CheckInCategoryHistoryScreen(category: .weight)).accessibilityIdentifier("history-category-weight")
            }
            JournalCard(title: "Nutrition adherence", symbol: "fork.knife", area: .food) {
                let days = Set(store.state.nutrition.logs.filter { $0.deletedAt == nil && $0.date >= LocalDay.string(start) && $0.date <= LocalDay.string() }.map(\.date)).sorted()
                let targetDays = days.filter { store.state.nutritionAdherence(on: $0) != .noTargets }
                let onTarget = targetDays.filter { store.state.nutritionAdherence(on: $0) == .onTarget }.count
                Text(targetDays.isEmpty ? "No target days yet" : "\(onTarget) of \(targetDays.count) logged days on target").font(.title2.bold())
                ProgressView(value: Double(onTarget), total: Double(max(1, targetDays.count)))
                Text("\(days.count) recorded days. Unlogged days are excluded.").font(.caption).foregroundStyle(store.state.home.theme.palette.mutedColor)
                NavigationLink("Nutrition history", destination: FoodHistoryScreen()).accessibilityIdentifier("history-category-nutrition")
            }
            JournalCard(title: "Training and achievements", symbol: "trophy.fill", area: .progress) {
                let sessions = store.state.training.visibleCompletedSessions.filter { $0.finishedAt != nil && $0.localDate >= LocalDay.string(start) && $0.localDate <= LocalDay.string() }
                Text("\(sessions.count) completed workouts").font(.title2.bold())
                Text("\(store.state.training.personalRecordEvents.filter { $0.date >= start }.count) personal records").font(.headline)
                NavigationLink("Training", destination: WorkoutCalendarScreen(usesOwnNavigationStack: false)).accessibilityIdentifier("history-category-training")
                NavigationLink("Exercise progress and detailed reports", destination: HistoryDetailScreen()).accessibilityIdentifier("history-detailed-reports")
            }
            JournalCard(title: "Tracking consistency", symbol: "checkmark.circle", area: .recovery) {
                NavigationLink("Sleep", destination: CheckInCategoryHistoryScreen(category: .sleep)).accessibilityIdentifier("history-category-sleep")
                NavigationLink("Supplements", destination: CheckInCategoryHistoryScreen(category: .supplements)).accessibilityIdentifier("history-category-supplements")
                NavigationLink("Habits", destination: CheckInCategoryHistoryScreen(category: .habits)).accessibilityIdentifier("history-category-habits")
                NavigationLink("Calendar", destination: WorkoutCalendarScreen(usesOwnNavigationStack: false))
            }
        }.padding(16) }.navigationTitle("Progress & History").logbookPageStyle(.progress)
    }
    private func displayed(_ kg: Double) -> Double { store.state.home.preferredWeightUnit == "lb" ? kg * 2.2046226218 : kg }
}

private struct JournalPrimaryStyle: ViewModifier {
    @EnvironmentObject private var store: LogbookStore
    let area: LogbookArea
    func body(content: Content) -> some View {
        content.buttonStyle(.borderedProminent).controlSize(.large).tint(area.accent(store.state.home.theme.palette)).foregroundStyle(area.onAccent(store.state.home.theme.palette))
    }
}
extension View { fileprivate func journalPrimary(_ area: LogbookArea) -> some View { modifier(JournalPrimaryStyle(area: area)) } }
