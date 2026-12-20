import SwiftUI

struct SetupScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    @State private var draft: SetupProgress
    @State private var error: String?
    @State private var showThemes = false
    private let titles = ["Welcome", "Your account", "About you", "Nutrition targets", "Training", "Daily wellbeing", "Apple Health", "Your theme", "Ready to begin"]

    init(progress: SetupProgress) {
        var restored = progress
        restored.step = max(0, min(8, restored.step))
        if restored.step == 1 { restored.step = 2 }; if restored.step == 6 { restored.step = 7 }
        _draft = State(initialValue: restored)
    }

    private let steps = [0, 2, 3, 4, 5, 7, 8]
    private var stepIndex: Int { steps.firstIndex(of: draft.step) ?? 0 }
    private var palette: ThemePalette { store.state.home.theme.palette }
    private var stageSymbol: String {
        switch draft.step { case 0: "figure.mind.and.body"; case 2: "person.crop.circle"; case 3: "chart.pie"; case 4: "figure.strengthtraining.traditional"; case 5: "moon.stars"; case 7: "paintpalette"; default: "checkmark.seal" }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    HStack {
                        Text("YOUR LOGBOOK").font(.caption.weight(.bold)).tracking(2)
                        Spacer()
                        Text("\(stepIndex + 1) / \(steps.count)").monospacedDigit()
                    }.foregroundStyle(palette.mutedColor)
                    ProgressView(value: Double(stepIndex + 1), total: Double(steps.count))
                        .tint(palette.accentColor).accessibilityLabel("Setup step \(stepIndex + 1) of \(steps.count)")
                    Image(systemName: stageSymbol).font(.system(size: 62, weight: .light))
                        .foregroundStyle(palette.accentColor).frame(maxWidth: .infinity).padding(.vertical, 12)
                        .contentTransition(.symbolEffect(.replace))
                    Text(titles[draft.step]).font(.system(size: 32, weight: .bold, design: store.state.home.theme.palette.typography.displayDesign))
                    VStack(alignment: .leading, spacing: 18) { stage }
                        .padding(20).frame(maxWidth: .infinity, alignment: .leading)
                        .background(LogbookPanel(palette: palette))
                    if let error { Text(error).foregroundStyle(.red).accessibilityIdentifier("setup-error") }
                    if let message = store.persistenceError { Text(message).foregroundStyle(.red) }
                }.padding(22)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(ThemeBackdrop(theme: store.state.home.theme))
            .foregroundStyle(palette.textColor)
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 10) {
                    Button(draft.step == 8 ? "Open Logbook" : "Continue") { advance() }
                        .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 16)
                        .background(palette.accentColor, in: RoundedRectangle(cornerRadius: 16))
                        .foregroundStyle(palette.onAccentColor).accessibilityIdentifier("setup-continue")
                    HStack {
                        if stepIndex > 0 { Button("Back") { changeStep(by: -1) }.accessibilityIdentifier("setup-back") }
                        Spacer()
                        if (2...7).contains(draft.step) { Button("Skip this step") { changeStep(by: 1) }.accessibilityIdentifier("setup-skip") }
                    }.font(.subheadline.weight(.medium)).foregroundStyle(palette.mutedColor)
                }.padding(18).background(.ultraThinMaterial)
            }
            .navigationTitle(titles[draft.step])
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Finish later") { saveProgress(); if store.persistenceError == nil { dismiss() } }
                }
                ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Done") { UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) } }
            }
            .sheet(isPresented: $showThemes) { ThemeGalleryScreen() }
        }
        .interactiveDismissDisabled()
        .tint(store.state.home.theme.palette.accentColor)
    }

    @ViewBuilder private var stage: some View {
        switch draft.step {
        case 0:
            Section {
                Label("Welcome to Logbook", systemImage: "book.closed.fill").font(.title2.bold())
                Text("Make room for your food, training and daily wellbeing. Set your goals now or come back whenever you’re ready.")
                Text("Your records stay on this iPhone. Accounts and sync are deferred. Existing records and layouts stay with you.")
            }
        case 1:
            Section {
                Label("Accounts are coming later", systemImage: "person.crop.circle")
                Text("Account registration and sign-in are deferred while we choose a provider. You can set up and use Logbook on this iPhone.")
                Text("Your records are saved locally. Account sync is unavailable.")
            }
        case 2:
            Section("Personal profile") {
                TextField("First name", text: persisted(\.name)).textContentType(.givenName).autocorrectionDisabled().textInputAutocapitalization(.words).accessibilityIdentifier("Preferred name")
                choices("Fitness objective", options: [("General fitness", "figure.mind.and.body"), ("Build strength", "dumbbell.fill"), ("Build muscle", "figure.strengthtraining.traditional"), ("Improve endurance", "figure.run"), ("Manage weight", "scalemass.fill")], selection: persisted(\.objective))
            }
        case 3:
            Section("Your daily targets") {
                HStack(spacing: 18) {
                    ZStack {
                        Circle().stroke(palette.accentColor.opacity(0.25), lineWidth: 8)
                        VStack(spacing: 2) { Text(Double(draft.calories).map { String(Int($0)) } ?? "—").font(.title2.bold()); Text("kcal / day").font(.caption) }
                    }.frame(width: 105, height: 105)
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Protein · \(draft.protein.isEmpty ? "—" : draft.protein) g", systemImage: "dumbbell.fill")
                        Label("Carbs · \(draft.carbohydrates.isEmpty ? "—" : draft.carbohydrates) g", systemImage: "leaf.fill")
                        Label("Fat · \(draft.fat.isEmpty ? "—" : draft.fat) g", systemImage: "drop.fill")
                    }.font(.subheadline)
                }.padding(.vertical, 8).accessibilityIdentifier("setup-target-preview")
                Text("Enter your own targets. Leave any target blank to keep it unset.")
                target("Calories (kcal)", text: persisted(\.calories))
                target("Protein (g)", text: persisted(\.protein))
                target("Carbohydrates (g)", text: persisted(\.carbohydrates))
                target("Fat (g)", text: persisted(\.fat))
            }
        case 4:
            Section("Training preferences") {
                choices("Approach", options: [("Flexible", "arrow.triangle.branch"), ("Strength", "dumbbell.fill"), ("Hypertrophy", "figure.strengthtraining.traditional"), ("Endurance", "figure.run")], selection: persisted(\.trainingPreference))
                TextField("Optional first workout name", text: persisted(\.workoutName))
                Text("Your workout will be added to your active program.")
                NavigationLink("Configure workout split", destination: TrainingScreen())
                Text("Workouts edited here are saved immediately in Training.")
                if let program = store.state.training.activeProgram {
                    Text("Where are you in your cycle?").font(.headline)
                    ForEach(program.templateIDs, id: \.self) { id in
                        if let template = store.state.training.templates.first(where: { $0.id == id }) {
                            Button {
                                draft.nextWorkoutID = id; draft.nextWorkoutProgramID = program.id; saveProgress()
                            } label: {
                                HStack { Text(template.name); Spacer(); Image(systemName: (draft.nextWorkoutID ?? store.state.training.scheduledTemplate?.id) == id ? "checkmark.circle.fill" : "circle") }
                                    .padding(12).background(palette.accentColor.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
                            }.buttonStyle(.plain).accessibilityIdentifier("setup-next-\(id.uuidString)")
                        }
                    }
                    Text("Selecting the next workout does not start a session or record skipped workouts.").font(.caption)
                }
            }
        case 5:
            Section("Daily wellbeing") {
                target("Sleep goal (hours)", text: persisted(\.sleepHours))
                target("Hydration goal (mL)", text: persisted(\.waterMilliliters))
                Picker("Weight unit", selection: persisted(\.weightUnit)) {
                    Text("Kilograms").tag("kg")
                    Text("Pounds").tag("lb")
                }
                TextField("Optional daily supplement", text: persisted(\.supplementName))
                Text("Existing records are preserved. Apple Health access stays off; entries are manual.")
            }
        case 6:
            Section {
                Label("Apple Health access is off", systemImage: "heart.slash")
                Text("This build uses manual entries. Health permission and import setup remain deferred; continuing will not request access.")
            }
        case 7:
            Section {
                Button { showThemes = true } label: {
                    HStack { Text("Choose your theme"); Spacer(); Text(store.state.home.theme.title).foregroundStyle(.secondary) }
                }
                Text("Every theme uses the same widgets and controls.")
            }
        default:
            Section {
                Label(draft.name.isEmpty ? "Your Logbook is ready" : "Ready, \(draft.name)", systemImage: "checkmark.circle.fill")
                    .font(.title2.bold())
                LabeledContent("Objective", value: draft.objective)
                LabeledContent("Training", value: draft.trainingPreference)
                LabeledContent("Theme", value: store.state.home.theme.title)
                Text("Your targets and preferences will appear across Logbook. Revisit setup from Settings at any time.")
            }
        }
    }

    private func choices(_ title: String, options: [(String, String)], selection: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.headline)
            ForEach(options, id: \.0) { option in
                Button { selection.wrappedValue = option.0 } label: {
                    HStack(spacing: 12) {
                        Image(systemName: option.1).frame(width: 24).foregroundStyle(palette.accentColor)
                        Text(option.0).frame(maxWidth: .infinity, alignment: .leading)
                        Image(systemName: selection.wrappedValue == option.0 ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(palette.accentColor)
                    }.padding(14).frame(minHeight: 48)
                        .background(palette.accentColor.opacity(selection.wrappedValue == option.0 ? 0.18 : 0.05), in: RoundedRectangle(cornerRadius: 14))
                        .overlay(RoundedRectangle(cornerRadius: 14).stroke(palette.accentColor.opacity(selection.wrappedValue == option.0 ? 0.7 : 0.15)))
                }.buttonStyle(.plain).accessibilityAddTraits(selection.wrappedValue == option.0 ? .isSelected : [])
            }
        }
    }

    private func target(_ title: String, text: Binding<String>) -> some View {
        TextField(title, text: text).keyboardType(.decimalPad)
    }

    private func changeStep(by amount: Int) {
        error = nil
        draft.step = steps[max(0, min(steps.count - 1, stepIndex + amount))]
        saveProgress()
    }

    // Persist inside the edit binding: a later render callback can be lost
    // when the process exits immediately after the final keystroke.
    private func persisted<Value>(_ keyPath: WritableKeyPath<SetupProgress, Value>) -> Binding<Value> {
        Binding(get: { draft[keyPath: keyPath] }, set: { value in
            draft[keyPath: keyPath] = value
            saveProgress()
        })
    }

    private func saveProgress() { store.saveSetupProgress(draft) }

    private func advance() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        if let message = draft.validationMessage(forStep: draft.step) { error = message; return }
        if draft.step < titles.count - 1 { changeStep(by: 1); return }
        store.completeSetup(draft)
        if store.persistenceError == nil { dismiss() }
    }
}
