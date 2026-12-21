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
                Text(store.state.profileFirstName.map { "Hello, \($0)" } ?? "Your day, at a glance").font(.title3).foregroundStyle(store.state.home.theme.palette.headerMutedColor)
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
                        HStack { TextField("Weight", text: $weight).keyboardType(.decimalPad).font(.system(size: 42, weight: .semibold, design: store.state.home.theme.palette.typography.displayDesign)).accessibilityIdentifier("daily-weight-input"); Text(store.state.home.preferredWeightUnit) }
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
                Text(initialDate.formatted(date: .complete, time: .omitted)).font(.subheadline).foregroundStyle(store.state.home.theme.palette.headerMutedColor).frame(maxWidth: .infinity, alignment: .leading)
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
            Text(date.formatted(date: .complete, time: .omitted)).font(.subheadline).foregroundStyle(store.state.home.theme.palette.headerMutedColor).frame(maxWidth: .infinity, alignment: .leading).accessibilityIdentifier("sleep-journal-date")
            JournalCard(title: "Last night's sleep", symbol: "moon.stars.fill", area: .recovery) {
                let today = records.last { $0.wakeDate == LocalDay.string(date) }
                Text(today.map { "\($0.durationMinutes / 60)h \($0.durationMinutes % 60)m" } ?? "Sleep not recorded").font(.largeTitle.bold())
                ProgressView(value: Double(today?.durationMinutes ?? 0), total: Double(max(1, store.state.checkins.sleepGoalMinutes)))
                Text("Goal \(store.state.checkins.sleepGoalMinutes / 60)h \(store.state.checkins.sleepGoalMinutes % 60)m").font(.subheadline)
                if let today, !today.isDurationOnly { Text("\(today.bedtime.formatted(date: .omitted, time: .shortened)) – \(today.wakeTime.formatted(date: .omitted, time: .shortened))").foregroundStyle(store.state.home.theme.palette.mutedColor) }
                Button(today == nil ? "Log Sleep" : "Edit Sleep") { editing = true }.journalPrimary(.recovery).accessibilityIdentifier("sleep-journal-log")
                Button("Log a nap") { addingNap = true }.buttonStyle(.bordered).accessibilityIdentifier("sleep-journal-nap")
            }
            if !records.isEmpty {
            JournalCard(title: "Sleep trend", symbol: "chart.bar.fill", area: .recovery) {
                let points = records.compactMap { log -> LogbookTrendPoint? in
                    guard let day = LocalDay.formatter.date(from: log.wakeDate) else { return nil }
                    return LogbookTrendPoint(date: day, value: Double(log.durationMinutes) / 60, goal: Double(store.state.checkins.sleepGoalMinutes) / 60, goalDescription: "Current sleep goal")
                }
                LogbookTrendChart(points: points, title: "Nightly sleep", unit: "hours", section: .sleep, preferenceKey: "sleep", bars: true)
                Text(week.isEmpty ? "No recorded nights in the last seven days" : "Last seven nights: average \(String(format: "%.1f", Double(week.reduce(0) { $0 + $1.durationMinutes }) / Double(week.count) / 60)) hours · \(week.count) recorded nights")
                    .font(.caption).foregroundStyle(store.state.home.theme.palette.mutedColor)
            }
            }
            JournalCard(title: "Sleep history", symbol: "clock.arrow.circlepath", area: .recovery) {
                Text("Review recorded nights and naps, or correct an earlier entry.").font(.subheadline).foregroundStyle(store.state.home.theme.palette.mutedColor)
                NavigationLink(destination: CheckInCategoryHistoryScreen(category: .sleep)) {
                    HStack { Label("View sleep history", systemImage: "moon.fill"); Spacer(); Image(systemName: "chevron.right") }.frame(minHeight: 44).contentShape(Rectangle())
                }.accessibilityIdentifier("sleep-history-link")
            }
        }.padding(16) }.navigationTitle("Sleep").logbookPageStyle(.recovery)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Menu { NavigationLink("Sleep preferences", destination: DailyPreferencesScreen()) } label: { Image(systemName: "ellipsis.circle") }.accessibilityLabel("Sleep options") } }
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
            Text(date.formatted(date: .complete, time: .omitted)).font(.subheadline).foregroundStyle(store.state.home.theme.palette.headerMutedColor).frame(maxWidth: .infinity, alignment: .leading).accessibilityIdentifier("weight-journal-date")
            JournalCard(title: "Weight check-in", symbol: "scalemass.fill", area: .weight) {
                let today = records.first { $0.date == LocalDay.string(date) }
                Text(today.map { "\(amount($0.kilograms).formatted(.number.precision(.fractionLength(1)))) \(store.state.home.preferredWeightUnit)" } ?? "Weight not recorded").font(.largeTitle.bold())
                if today == nil, let last = records.last { Text("Previous: \(amount(last.kilograms).formatted(.number.precision(.fractionLength(1)))) \(store.state.home.preferredWeightUnit) · \(last.date)").foregroundStyle(store.state.home.theme.palette.mutedColor) }
                if records.count > 1 { Text("\(amount(records[records.count - 1].kilograms - records[records.count - 2].kilograms).formatted(.number.sign(strategy: .always()).precision(.fractionLength(1)))) \(store.state.home.preferredWeightUnit) since previous weigh-in") }
                HStack { TextField("Today's weight", text: $value).keyboardType(.decimalPad).textFieldStyle(.roundedBorder).accessibilityIdentifier("journal-weight-input"); Text(store.state.home.preferredWeightUnit) }
                Button("Log Weight") { if let number = Double(value), store.addWeight(number, unit: store.state.home.preferredWeightUnit, date: date, confirmedReplace: false) { value = "" } else { error = true } }.journalPrimary(.weight).accessibilityIdentifier("journal-weight-save")
                if records.contains(where: { $0.date == LocalDay.string(date) }) { NavigationLink("Edit today's weight", destination: CheckInEditorScreen(initialDate: date, focusSection: .weight)) }
            }
            JournalCard(title: "Weight trend", symbol: "chart.xyaxis.line", area: .weight) {
                let points = records.compactMap { log -> LogbookTrendPoint? in
                    guard let day = LocalDay.formatter.date(from: log.date) else { return nil }
                    return LogbookTrendPoint(date: day, value: amount(log.kilograms))
                }
                LogbookTrendChart(points: points, title: "Weight", unit: store.state.home.preferredWeightUnit, section: .weight, preferenceKey: "weight", domain: WeightChartScale.domain(values: points.map(\.value), unit: store.state.home.preferredWeightUnit))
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
            JournalCard(title: Calendar.current.isDateInToday(date) ? "Today's routine" : "Routine · \(date.formatted(date: .abbreviated, time: .omitted))", symbol: "pills.fill", area: .supplements) {
                Text("\(status.takenCount) of \(status.dueCount) taken").font(.largeTitle.bold())
                ProgressView(value: Double(status.takenCount), total: Double(max(1, status.dueCount))).tint(.green)
                ForEach(due) { supplement in
                    let taken = store.state.checkins.doses.contains { $0.supplementID == supplement.id && $0.date == LocalDay.string(date) && $0.deletedAt == nil && $0.taken && $0.explicitlyMarked }
                    Button { store.markSupplement(supplement, taken: !taken, on: date) } label: {
                        HStack { Image(systemName: taken ? "checkmark.circle.fill" : "circle").font(.title2).foregroundStyle(taken ? Color(hex: store.state.home.theme.palette.readable(store.state.home.theme.palette.light ? "#258467" : "#85DBB7")) : store.state.home.theme.palette.mutedColor); VStack(alignment: .leading) { Text(supplement.name).font(.headline); if let dose = supplement.doseDescription { Text(dose).font(.caption) } }; Spacer() }.frame(minHeight: 52)
                    }.buttonStyle(.plain).accessibilityLabel(taken ? "Undo \(supplement.name)" : "Mark \(supplement.name) taken").accessibilityValue(taken ? "Taken" : "Pending").accessibilityIdentifier("routine-toggle-\(supplement.id)")
                }
                if due.isEmpty { Text(store.state.checkins.supplements.contains(where: { $0.deletedAt == nil }) ? "No supplements scheduled for this date." : "Set up your supplement routine.") }
                Button("Mark All Taken") { store.markSupplements(Set(due.map(\.id)), taken: true, on: date) }.journalPrimary(.supplements).disabled(due.isEmpty || status.takenCount == status.dueCount)
            }
            NavigationLink(store.state.checkins.supplements.contains(where: { $0.deletedAt == nil }) ? "Manage routine" : "Set up supplements", destination: CheckInEditorScreen(initialDate: date, focusSection: .supplements)).accessibilityIdentifier("supplement-manage")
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
                        MuscleGroupGraphic(muscles: next.targetMuscles.map(\.rawValue), accent: store.state.home.theme.palette.graphicColor(.training), secondaryMuscles: next.secondaryTargets(in: store.state.training.exercises).map(\.rawValue)).frame(width: 105, height: 160).accessibilityLabel(next.targetMuscles.map(\.title).joined(separator: ", "))
                    }
                    if store.state.training.activeSession != nil { Button("Resume Workout") { active = true }.journalPrimary(.training).accessibilityIdentifier("training-active-session") }
                    else if store.dailyPlan().intention != .rest {
                        if next.exercises.isEmpty {
                            NavigationLink(destination: WorkoutTemplateScreen(templateID: next.id)) { Label("Add Exercises", systemImage: "plus.circle") }.journalPrimary(.training).accessibilityIdentifier("training-configure-empty")
                        } else {
                            Button("Start Workout") { store.startWorkout(next); active = store.state.training.activeSession != nil }.journalPrimary(.training).accessibilityIdentifier("training-start-next")
                        }
                    }
                    if !next.exercises.isEmpty { NavigationLink("Preview Workout", destination: WorkoutTemplateScreen(templateID: next.id)) }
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
            if !liftingVolumePoints.isEmpty {
                JournalCard(title: "Training volume", symbol: "chart.bar.fill", area: .training) {
                    LogbookTrendChart(points: liftingVolumePoints, title: "Lifting volume", unit: "\(volumeUnit)·reps", section: .training, preferenceKey: "training-volume", bars: true)
                }
            }
            JournalCard(title: "Training tools", symbol: "dumbbell.fill", area: .training) {
                NavigationLink(destination: ExerciseLibraryScreen()) {
                    HStack { Label("Exercise Library", systemImage: "books.vertical"); Spacer(); Image(systemName: "chevron.right") }.frame(minHeight: 44).contentShape(Rectangle())
                }.accessibilityIdentifier("training-exercise-library")
                NavigationLink(destination: WorkoutCalendarScreen(usesOwnNavigationStack: false)) {
                    HStack { Label("Training history", systemImage: "calendar"); Spacer(); Image(systemName: "chevron.right") }.frame(minHeight: 44).contentShape(Rectangle())
                }.accessibilityIdentifier("training-history")
                Button { managing = true } label: {
                    HStack { Label("Manage Program", systemImage: "list.bullet.rectangle"); Spacer(); Image(systemName: "chevron.right") }.frame(minHeight: 44).contentShape(Rectangle())
                }.buttonStyle(.bordered).accessibilityIdentifier("training-manage-program")
            }
        }.padding(16) }.navigationTitle("Training").logbookPageStyle(.training)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Menu { Button("Manage Program") { managing = true }; NavigationLink("Training preferences", destination: ReminderSettingsScreen()) } label: { Image(systemName: "ellipsis.circle") }.accessibilityLabel("Training options") } }
            .sheet(isPresented: $active) { ActiveWorkoutScreen() }
            .sheet(isPresented: $managing) { NavigationStack { ManageTrainingScreen().toolbar { ToolbarItem(placement: .cancellationAction) { Button("Done") { managing = false } } } } }
            .onAppear { presentActiveIfRequested() }
            .onChange(of: store.activeWorkoutPresentationRequest) { _, _ in presentActiveIfRequested() }
    }
    private var volumeUnit: String { store.state.home.preferredWeightUnit == "lb" ? "lb" : "kg" }
    private var liftingVolumePoints: [LogbookTrendPoint] {
        let factor = volumeUnit == "lb" ? 2.2046226218 : 1.0
        let sessions = store.state.training.visibleCompletedSessions.filter { $0.finishedAt != nil }
        return Dictionary(grouping: sessions, by: \.localDate).compactMap { key, sessions in
            guard let day = LocalDay.formatter.date(from: key) else { return nil }
            let sets = sessions.flatMap(\.exercises).filter { ($0.trackingMode ?? .weightAndReps) == .weightAndReps }.flatMap(\.sets).filter(\.completed)
            guard !sets.isEmpty else { return nil }
            return LogbookTrendPoint(date: day, value: sets.reduce(0) { $0 + ($1.weightKg ?? 0) * Double($1.reps) } * factor)
        }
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
    @State private var selectedDate: Date
    @State private var quantity = ""
    init(date: Date = .now) { _selectedDate = State(initialValue: Calendar.current.startOfDay(for: date)) }
    private var dateKey: String { LocalDay.string(selectedDate) }
    @State private var undoWater: UUID?
    private var entries: [WaterLog] { store.state.nutrition.water.filter { $0.deletedAt == nil && $0.date == dateKey }.sorted { $0.createdAt > $1.createdAt } }
    var body: some View {
        ScrollView { VStack(spacing: 18) {
            DatePicker("Log date", selection: $selectedDate, displayedComponents: .date)
                .datePickerStyle(.compact).padding(12)
                .background(LogbookPanel(palette: store.state.home.theme.palette, radius: 14))
                .accessibilityIdentifier("hydration-log-date")
            JournalCard(title: Calendar.current.isDateInToday(selectedDate) ? "Today's water" : "Water", symbol: "drop.fill", area: .hydration) {
                let total = entries.reduce(0) { $0 + $1.milliliters }; let goal = store.state.nutrition.waterGoalMilliliters
                ZStack {
                    Circle().stroke(store.state.home.theme.palette.trackColor, lineWidth: 12)
                    Circle().trim(from: 0, to: WidgetProgress.fraction(Double(total), goal: goal.map(Double.init)))
                        .stroke(LogbookArea.hydration.accent(store.state.home.theme.palette), style: StrokeStyle(lineWidth: 12, lineCap: .round)).rotationEffect(.degrees(-90))
                    VStack(spacing: 8) {
                        Image(systemName: "drop.fill").font(.title2).foregroundStyle(LogbookArea.hydration.accent(store.state.home.theme.palette))
                        Text("\(total) mL").font(.title.bold()).minimumScaleFactor(0.7)
                        Text(goal.map { "of \($0) mL" } ?? "Goal not set").font(.caption).foregroundStyle(store.state.home.theme.palette.mutedColor)
                    }.padding(18)
                }.frame(width: 180, height: 180).frame(maxWidth: .infinity).padding(.vertical, 8)
                    .accessibilityElement(children: .ignore).accessibilityLabel(goal.map { "Water, \(total) of \($0) milliliters" } ?? "Water, \(total) milliliters, goal not set").accessibilityIdentifier("hydration-progress-ring")
                HStack { ForEach(presets, id: \.self) { amount in Button("+\(amount)") { store.addWater(amount, date: dateKey) }.buttonStyle(.bordered).frame(minHeight: 44) } }
                HStack { TextField("Custom mL", text: $quantity).keyboardType(.numberPad).textFieldStyle(.roundedBorder); Button("Add") { if let amount = Int(quantity), (1...5000).contains(amount) { store.addWater(amount, date: dateKey); quantity = "" } }.disabled(Int(quantity).map { !(1...5000).contains($0) } ?? true) }
            }
            JournalCard(title: Calendar.current.isDateInToday(selectedDate) ? "Today's entries" : "Entries", symbol: "clock", area: .hydration) {
                if entries.isEmpty { Text("No water recorded yet.") }
                ForEach(entries) { log in
                    HStack(spacing: 8) {
                        NavigationLink(destination: WaterLogEditorScreen(logID: log.id)) {
                            HStack {
                                Text("\(log.milliliters) mL")
                                Spacer()
                                Text(log.createdAt.formatted(date: .omitted, time: .shortened)).foregroundStyle(store.state.home.theme.palette.mutedColor)
                                Image(systemName: "chevron.right").font(.caption.weight(.semibold))
                            }.frame(minHeight: 44).contentShape(Rectangle())
                        }.buttonStyle(.plain).accessibilityIdentifier("water-history-\(log.id.uuidString)")
                        Button(role: .destructive) { store.removeWater(log.id); undoWater = log.id } label: {
                            Image(systemName: "trash").frame(width: 44, height: 44)
                        }.accessibilityLabel("Remove \(log.milliliters) mL")
                    }
                }
                if let id = undoWater { Button("Undo removal") { _ = store.restoreDeletedWaterLog(id); undoWater = nil } }
            }
            JournalCard(title: "Hydration trend", symbol: "chart.bar.fill", area: .hydration) {
                let points = Dictionary(grouping: store.state.nutrition.water.filter { $0.deletedAt == nil }, by: \.date).compactMap { key, logs -> LogbookTrendPoint? in
                    guard let day = LocalDay.formatter.date(from: key) else { return nil }
                    return LogbookTrendPoint(date: day, value: Double(logs.reduce(0) { $0 + $1.milliliters }))
                }
                LogbookTrendChart(points: points, title: "Water", unit: "mL", section: .hydration, preferenceKey: "hydration", bars: true)
                if let goal = store.state.nutrition.waterGoalMilliliters { Text("Current daily goal: \(goal) mL").font(.caption).foregroundStyle(.secondary) }
            }
            NavigationLink("Hydration preferences", destination: DailyPreferencesScreen())
        }.padding(16) }.navigationTitle("Hydration").logbookPageStyle(.hydration)
    }
    private var presets: [Int] { var result = [250, 500]; if let amount = store.state.nutrition.water.filter({ $0.deletedAt == nil }).max(by: { $0.createdAt < $1.createdAt })?.milliliters, !result.contains(amount) { result.insert(amount, at: 0) }; return result }
}

struct HistoryScreen: View {
    @EnvironmentObject private var store: LogbookStore
    var initialDate: String? = nil
    @AppStorage("logbook.progress.range", store: LogbookChartPreferences.defaults) private var range = 30
    private var start: Date { range == 0 ? .distantPast : Calendar.current.date(byAdding: range == 365 ? .year : .day, value: range == 365 ? -1 : -range + 1, to: Calendar.current.startOfDay(for: .now)) ?? .now }
    private var weights: [WeightLog] { store.state.checkins.weights.filter { $0.deletedAt == nil && $0.date >= LocalDay.string(start) && $0.date <= LocalDay.string() }.sorted { $0.date < $1.date } }
    var body: some View {
        Group {
            if let initialDate { HistoryDetailScreen(initialDate: initialDate) }
            else { overview }
        }
    }
    private var overview: some View {
        ScrollView { VStack(spacing: 18) {
            Picker("Time range", selection: $range) { ForEach([7, 30, 90, 365, 0], id: \.self) { Text($0 == 0 ? "All" : $0 == 365 ? "Year" : "\($0)d").tag($0) } }.pickerStyle(.segmented).logbookWallpaperControl(store.state.home.theme.palette).accessibilityIdentifier("history-time-range")
            JournalCard(title: "Weight trend", symbol: "chart.xyaxis.line", area: .weight) {
                let points = weights.compactMap { log -> LogbookTrendPoint? in
                    guard let day = LocalDay.formatter.date(from: log.date) else { return nil }
                    return LogbookTrendPoint(date: day, value: displayed(log.kilograms))
                }
                LogbookTrendChart(points: points, title: "Weight", unit: store.state.home.preferredWeightUnit, section: .weight, preferenceKey: "progress-weight", compact: true, filterRange: false, domain: WeightChartScale.domain(values: points.map(\.value), unit: store.state.home.preferredWeightUnit)).frame(height: 200)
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
                LogbookTrendChart(points: targetDays.compactMap { key in
                    LocalDay.formatter.date(from: key).map { LogbookTrendPoint(date: $0, value: store.state.nutritionAdherence(on: key) == .onTarget ? 100 : 0) }
                }, title: "Nutrition adherence", unit: "%", section: .food, preferenceKey: "adherence", compact: true, bars: true, filterRange: false, domain: 0...100).frame(height: 160)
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

enum LogbookChartPreferences {
    static var defaults: UserDefaults {
        let arguments = ProcessInfo.processInfo.arguments
        guard arguments.contains("--ui-testing"), let id = arguments.first(where: { $0.hasPrefix("--qa-storage-id=") }) else { return .standard }
        return UserDefaults(suiteName: "com.logbook.qa.charts." + String(id.dropFirst("--qa-storage-id=".count))) ?? .standard
    }
}

struct LogbookTrendPoint: Identifiable {
    let date: Date
    let value: Double
    var goal: Double? = nil
    var goalDescription = "Target"
    var id: Date { date }
}

enum LogbookChartRange: String, CaseIterable {
    case week, month, quarter, year, all
    var title: String {
        switch self { case .week: "7 days"; case .month: "30 days"; case .quarter: "90 days"; case .year: "1 year"; case .all: "All time" }
    }
    func start(now: Date, calendar: Calendar = .current) -> Date? {
        let today = calendar.startOfDay(for: now)
        switch self {
        case .week: return calendar.date(byAdding: .day, value: -6, to: today)
        case .month: return calendar.date(byAdding: .day, value: -29, to: today)
        case .quarter: return calendar.date(byAdding: .day, value: -89, to: today)
        case .year: return calendar.date(byAdding: .year, value: -1, to: today)
        case .all: return nil
        }
    }
}

/// Presentation only: callers retain responsibility for each metric's established aggregation.
/// Missing local days split lines; a recorded zero remains a real, selectable measurement.
struct LogbookTrendChart: View {
    @EnvironmentObject private var store: LogbookStore
    let points: [LogbookTrendPoint]
    let title: String
    let unit: String
    let section: LogbookSection
    let preferenceKey: String
    let anchor: Date
    var compact = false
    var bars = false
    var filterRange = true
    var allowsDrag = true
    var domain: ClosedRange<Double>? = nil
    @AppStorage private var rangeRaw: String
    @State private var selection: Date?

    init(points: [LogbookTrendPoint], title: String, unit: String, section: LogbookSection, preferenceKey: String, anchor: Date = .now, allowsDrag: Bool = true, compact: Bool = false, bars: Bool = false, filterRange: Bool = true, domain: ClosedRange<Double>? = nil) {
        self.points = points; self.title = title; self.unit = unit; self.section = section; self.preferenceKey = preferenceKey; self.anchor = anchor
        self.allowsDrag = allowsDrag; self.domain = domain
        self.compact = compact; self.bars = bars; self.filterRange = filterRange
        _rangeRaw = AppStorage(wrappedValue: LogbookChartRange.month.rawValue, "logbook.chart.range.\(preferenceKey)", store: LogbookChartPreferences.defaults)
    }
    private var palette: ThemePalette { store.state.home.theme.palette }
    private var visible: [LogbookTrendPoint] {
        let start = (LogbookChartRange(rawValue: rangeRaw) ?? .month).start(now: anchor)
        let end = Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: anchor)) ?? anchor
        return points.filter { $0.value.isFinite && (!filterRange || (($0.date < end) && (start == nil || $0.date >= start!))) }.sorted { $0.date < $1.date }
    }
    private var selected: LogbookTrendPoint? {
        guard let selection else { return nil }
        return visible.min { abs($0.date.timeIntervalSince(selection)) < abs($1.date.timeIntervalSince(selection)) }
    }
    var body: some View {
        Group {
            if compact {
                interactiveChart.overlay(alignment: .topLeading) {
                    if let selected { Text("\(selected.date.formatted(date: .abbreviated, time: .omitted)) · \(selected.value.formatted(.number.precision(.fractionLength(0...1)))) \(unit)").font(.caption2).padding(4).background(.regularMaterial, in: RoundedRectangle(cornerRadius: 5)) }
                }
            } else { detailedChart }
        }.onChange(of: rangeRaw) { _, _ in selection = nil }
        .accessibilityElement(children: .contain)
    }
    private var detailedChart: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title).font(.subheadline.weight(.semibold))
                Spacer()
                Picker("Chart range", selection: $rangeRaw) {
                    ForEach(LogbookChartRange.allCases, id: \.rawValue) { Text($0.title).tag($0.rawValue) }
                }.pickerStyle(.menu).font(.caption)
                    .accessibilityIdentifier("chart-range-\(preferenceKey)")
                    .accessibilityValue((LogbookChartRange(rawValue: rangeRaw) ?? .month).title)
            }
            if let selected {
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(selected.date.formatted(date: .abbreviated, time: .omitted)): \(selected.value.formatted(.number.precision(.fractionLength(0...2)))) \(unit)").font(.caption.weight(.semibold))
                    if let goal = selected.goal { Text("\(selected.goalDescription) \(goal.formatted()) \(unit) · \((selected.value - goal).formatted(.number.sign(strategy: .always()).precision(.fractionLength(0...2)))) \(unit)").font(.caption2) }
                }.foregroundStyle(palette.textColor)
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("chart-selected-value")
            }
            if visible.isEmpty {
                ContentUnavailableView("No recorded \(title.lowercased())", systemImage: "chart.xyaxis.line", description: Text("Only recorded days contribute to this trend."))
            } else {
                interactiveChart.frame(height: 200)
                Text("Recorded-day average \((visible.reduce(0) { $0 + $1.value } / Double(visible.count)).formatted(.number.precision(.fractionLength(0...2)))) \(unit) · \(visible.count) \(visible.count == 1 ? "day" : "days")")
                    .font(.caption2).foregroundStyle(palette.mutedColor)
            }
        }
        .onChange(of: rangeRaw) { _, _ in selection = nil }
    }
    @ViewBuilder private var interactiveChart: some View {
        if allowsDrag { plot.chartXSelection(value: $selection) }
        else { plot }
    }
    private var axisDayStride: Int {
        let first = visible.first?.date ?? anchor
        let last = visible.last?.date ?? first
        let span = max(1, Calendar.current.dateComponents([.day], from: first, to: last).day ?? 1)
        return max(1, (span + 2) / 3)
    }
    private var plot: some View {
        Chart {
            ForEach(visible, id: \.id) { point in
                if bars {
                    BarMark(x: .value("Date", point.date, unit: .day), y: .value(title, point.value)).foregroundStyle(palette.graphicColor(section))
                    if point.value == 0 { PointMark(x: .value("Recorded zero", point.date), y: .value(title, 0)).foregroundStyle(palette.graphicColor(section)).symbolSize(12) }
                } else {
                    LineMark(x: .value("Date", point.date), y: .value(title, point.value))
                        .foregroundStyle(palette.graphicColor(section)).lineStyle(StrokeStyle(lineWidth: 2))
                    PointMark(x: .value("Date", point.date), y: .value(title, point.value))
                        .foregroundStyle(palette.graphicColor(section)).symbolSize(18)
                }
                if let goal = point.goal {
                    let end = Calendar.current.date(byAdding: .day, value: 1, to: point.date) ?? point.date
                    RuleMark(xStart: .value("Target day", point.date), xEnd: .value("Target day end", end), y: .value("Target", goal))
                        .foregroundStyle(palette.mutedColor.opacity(0.45)).lineStyle(StrokeStyle(dash: [3, 3]))
                }
            }
            if let selected {
                RuleMark(x: .value("Selected date", selected.date)).foregroundStyle(palette.mutedColor.opacity(0.5))
            }
        }
        .chartYScale(domain: section == .weight ? WeightChartScale.domain(values: visible.map(\.value), unit: unit) : domain ?? automaticDomain)
        .chartXAxis {
            AxisMarks(values: .stride(by: .day, count: axisDayStride)) {
                AxisGridLine().foregroundStyle(palette.mutedColor.opacity(0.12))
                AxisValueLabel(format: .dateTime.month(.abbreviated).day()).foregroundStyle(palette.mutedColor)
            }
        }
        .chartYAxis { AxisMarks { AxisGridLine().foregroundStyle(palette.mutedColor.opacity(0.12)); AxisValueLabel().foregroundStyle(palette.mutedColor) } }
        .chartOverlay { proxy in
            GeometryReader { geometry in
                Rectangle().fill(.clear).contentShape(Rectangle())
                    .accessibilityIdentifier("chart-selection-surface-\(preferenceKey)")
                    .onTapGesture { location in
                        guard let frame = proxy.plotFrame else { return }
                        selection = proxy.value(atX: location.x - geometry[frame].minX, as: Date.self)
                    }
            }
        }
    }
    private var automaticDomain: ClosedRange<Double> {
        let values = visible.flatMap { [$0.value] + ($0.goal.map { [$0] } ?? []) }
        let low = min(0, values.min() ?? 0)
        let high = max(low + 1, values.max() ?? 1)
        return low...(high * 1.05)
    }
}

/// Every section is bound to the selected local day, including its edit destinations.
struct HistoricalDayJournalContent: View {
    @EnvironmentObject private var store: LogbookStore
    let date: Date
    var includeWorkouts = true
    private var key: String { LocalDay.string(date) }
    private var state: LogbookState { store.state }
    private var unit: String { state.home.preferredWeightUnit }
    private func weight(_ kg: Double) -> String { (unit == "lb" ? kg * 2.2046226218 : kg).formatted(.number.precision(.fractionLength(1))) }
    var body: some View {
        VStack(spacing: 14) {
            if includeWorkouts { workouts }
            food
            sleep
            weighIn
            supplements
            hydration
        }.accessibilityIdentifier("historical-daily-journal")
    }
    private var workouts: some View {
        JournalCard(title: "Training", symbol: "dumbbell.fill", area: .training) {
            let sessions = state.training.visibleCompletedSessions.filter { $0.localDate == key }.sorted { $0.startedAt < $1.startedAt }
            if sessions.isEmpty {
                Text(state.dailyJournal?.plans[key]?.intention == .rest ? "Planned rest day" : "No workout recorded")
            }
            ForEach(sessions) { session in
                VStack(alignment: .leading, spacing: 8) {
                    Text(session.templateName).font(.headline)
                    MuscleGroupGraphic(muscles: session.targetMuscles.map(\.rawValue), accent: store.state.home.theme.palette.graphicColor(.training)).frame(height: 120)
                    Text("\(session.exercises.count) exercises · \(session.exercises.flatMap(\.sets).filter(\.completed).count) completed sets")
                    Text("\(max(0, Int(((session.finishedAt ?? session.startedAt).timeIntervalSince(session.startedAt) - session.pausedSeconds) / 60))) min")
                    ForEach(state.training.personalRecordEvents.filter { $0.sessionID == session.id }) { PersonalRecordAchievementCard(record: $0) }
                    NavigationLink("View Session", destination: WorkoutHistoryDetailScreen(sessionID: session.id))
                }
            }
        }
    }
    private var food: some View {
        JournalCard(title: "Nutrition", symbol: "fork.knife", area: .food) {
            let logs = state.nutrition.logs.filter { $0.date == key && $0.deletedAt == nil }
            let totals = state.nutritionTotals(on: key)
            let goals = state.nutritionTargets(on: key)
            if logs.isEmpty { Text("Food not recorded").foregroundStyle(.secondary) }
            else {
                Text("\(Int(totals.calories ?? 0)) kcal · P \(Int(totals.protein ?? 0)) g · C \(Int(totals.carbohydrates ?? 0)) g · F \(Int(totals.fat ?? 0)) g")
                let mealIDs = Array(Set(logs.map(\.mealID))).sorted { $0.uuidString < $1.uuidString }
                ForEach(mealIDs, id: \.self) { id in
                    let mealLogs = logs.filter { $0.mealID == id }
                    LabeledContent(mealLogs.first?.mealName ?? "Meal", value: "\(Int(mealLogs.reduce(0) { $0 + $1.calories })) kcal")
                }
            }
            if let calories = goals.calories {
                let historical = state.nutrition.targetHistory?.contains { $0.effectiveDate <= key } == true
                Text("\(historical ? "Dated" : "Current comparison") target: \(Int(calories)) kcal").font(.caption).foregroundStyle(.secondary)
            }
            NavigationLink(logs.isEmpty ? "Log Food" : "View Food Diary", destination: FoodScreen(initialDate: date))
        }
    }
    private var sleep: some View {
        JournalCard(title: "Sleep", symbol: "moon.fill", area: .recovery) {
            let nights = state.checkins.sleep.filter { $0.deletedAt == nil && $0.wakeDate == key }
            if nights.isEmpty { Text("Sleep not recorded") }
            ForEach(nights) { log in
                VStack(alignment: .leading, spacing: 3) {
                    Text("\(log.isNap ? "Nap" : "Night"): \(log.durationMinutes / 60)h \(log.durationMinutes % 60)m")
                    if log.durationOnly != true && log.importedDurationOnly != true {
                        Text("\(log.bedtime.formatted(date: .abbreviated, time: .shortened)) – \(log.wakeTime.formatted(date: .abbreviated, time: .shortened))").font(.caption)
                    }
                }
            }
            Text("Current sleep goal: \(state.checkins.sleepGoalMinutes / 60)h \(state.checkins.sleepGoalMinutes % 60)m").font(.caption).foregroundStyle(.secondary)
            NavigationLink(nights.isEmpty ? "Log Sleep" : "Edit Sleep", destination: CheckInEditorScreen(initialDate: date, focusSection: .sleep))
        }
    }
    private var weighIn: some View {
        JournalCard(title: "Weight", symbol: "scalemass.fill", area: .weight) {
            if let log = state.checkins.weights.first(where: { $0.deletedAt == nil && $0.date == key }) {
                Text("\(weight(log.kilograms)) \(unit)").font(.title2.weight(.semibold))
                if let previous = state.checkins.weights.filter({ $0.deletedAt == nil && $0.date < key }).max(by: { $0.date < $1.date }) {
                    Text("\(weight(log.kilograms - previous.kilograms)) \(unit) since \(previous.date)").font(.caption)
                }
            } else { Text("Weight not recorded") }
            NavigationLink("Log or Edit Weight", destination: CheckInEditorScreen(initialDate: date, focusSection: .weight))
        }
    }
    private var supplements: some View {
        JournalCard(title: "Supplements", symbol: "pills.fill", area: .supplements) {
            let doses = state.checkins.doses.filter { $0.deletedAt == nil && $0.date == key && $0.explicitlyMarked }
            if doses.isEmpty { Text("No supplement doses recorded") }
            ForEach(doses) { dose in
                Label(dose.supplementName, systemImage: dose.taken ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(dose.taken ? .green : .secondary)
            }
            Text("Recorded dose history is preserved; the current routine may differ.").font(.caption).foregroundStyle(.secondary)
            NavigationLink("View or Edit Routine", destination: SupplementJournalScreen(date: date))
        }
    }
    private var hydration: some View {
        JournalCard(title: "Hydration", symbol: "drop.fill", area: .hydration) {
            let entries = state.nutrition.water.filter { $0.deletedAt == nil && $0.date == key }
            Text(entries.isEmpty ? "Water not recorded" : "\(entries.reduce(0) { $0 + $1.milliliters }) mL")
            NavigationLink("View or Log Water", destination: FoodScreen(initialDate: date))
        }
    }
}
