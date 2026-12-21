import SwiftUI
import UIKit

struct ManageTrainingScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @State private var showCreate = false
    @State private var creatingProgram = false
    @State private var workoutName = ""
    @State private var editMode: EditMode = .inactive
    @State private var showActiveWorkout = false
    @State private var showDeleteTemplate: UUID?
    @State private var pendingProgramID: UUID?
    @State private var editingProgramID: UUID?

    private var activeProgram: WorkoutProgram? { store.state.training.activeProgram }
    private var activeTemplates: [WorkoutTemplate] {
        guard let activeProgram else { return store.state.training.templates }
        let templates = Dictionary(uniqueKeysWithValues: store.state.training.templates.map { ($0.id, $0) })
        return activeProgram.templateIDs.compactMap { templates[$0] }
    }

    var body: some View {
        List {
            if !editMode.isEditing { LogbookPageHero(title: activeProgram?.name ?? "Your training", subtitle: "\(activeTemplates.count) workouts · Your cycle, your pace", symbol: "dumbbell.fill", area: .training) }
            if let active = store.state.training.activeSession {
                Section("Workout in progress") {
                    Button { showActiveWorkout = true } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "play.circle.fill").font(.system(size: 28)).foregroundStyle(store.state.home.theme.palette.accentColor)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(active.templateName).font(.headline)
                                Text("\(active.exercises.flatMap(\.sets).filter(\.completed).count) of \(active.exercises.flatMap(\.sets).count) sets · Started \(active.startedAt.formatted(date: .omitted, time: .shortened))")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.tertiary)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("training-active-session")
                }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
            }

            if !editMode.isEditing {
            Section("Programs") {
                ForEach(store.state.training.availablePrograms) { program in
                    Button { requestProgramSwitch(program.id) } label: {
                        HStack(spacing: 12) {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(program.name).font(.headline)
                                let next = program.scheduledTemplate(in: store.state.training.templates)?.name ?? "No workouts in this program"
                                Text("Next · \(next)").font(.caption).foregroundStyle(.secondary).lineLimit(1)
                            }
                            Spacer(minLength: 8)
                            if program.id == activeProgram?.id {
                                Image(systemName: "checkmark.circle.fill").foregroundStyle(store.state.home.theme.palette.accentColor)
                                    .accessibilityLabel("Active program")
                            }
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("training-program-\(program.id.uuidString)")
                    .contextMenu {
                        Button("Rename program", systemImage: "pencil") {
                            editingProgramID = program.id
                            workoutName = program.name
                            showCreate = true
                        }
                    }
                }
                Button {
                    creatingProgram = true
                    editingProgramID = nil
                    showCreate = true
                } label: { Label("New program", systemImage: "plus.circle") }
                if store.state.training.activeSession == nil, store.state.training.scheduledTemplate != nil {
                    Button(role: .destructive) { _ = store.skipScheduledWorkout() } label: {
                        Label("Skip scheduled workout", systemImage: "forward.fill")
                    }
                    .accessibilityIdentifier("skip-scheduled-workout")
                }
            }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))

            }
            Section {
                if activeTemplates.isEmpty {
                    ContentUnavailableView("Create your first workout", systemImage: "dumbbell", description: Text("Choose a name, add exercises from the built-in library, then start a session. Your history begins when you save a workout."))
                        .listRowBackground(Color.clear)
                }
                ForEach(activeTemplates) { template in
                    NavigationLink(destination: WorkoutTemplateScreen(templateID: template.id)) {
                        HStack(spacing: 16) {
                            MuscleGroupGraphic(muscles: template.targetMuscles.map(\.rawValue), accent: store.state.home.theme.palette.graphicColor(.training), secondaryMuscles: template.secondaryTargets(in: store.state.training.exercises).map(\.rawValue)).frame(width: editMode.isEditing ? 28 : 50, height: editMode.isEditing ? 40 : 78).accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 6) {
                                if store.state.training.scheduledTemplate?.id == template.id { Label("UP NEXT", systemImage: "play.fill").font(.caption2.bold()).foregroundStyle(LogbookArea.training.accent(store.state.home.theme.palette)) }
                                Text(template.name).font(editMode.isEditing ? .headline : .title3.bold())
                                Text("\(template.exercises.count) exercises · \(template.exercises.reduce(0) { $0 + $1.sets.count }) planned sets").font(.subheadline).foregroundStyle(.secondary)
                                if !editMode.isEditing && !template.exercises.isEmpty { Text(Array(Set(template.exercises.flatMap { $0.primaryMuscles ?? [$0.muscle] })).sorted().joined(separator: " · ")).font(.caption).foregroundStyle(.secondary) }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 6)
                        .contentShape(Rectangle())
                    }
                    .accessibilityIdentifier("training-template-\(template.id.uuidString)")
                    .logbookCardRow(store.state.home.theme.palette)
                    .contextMenu {
                        Button("Set as Next Workout", systemImage: "arrow.right.circle") { store.setNextWorkout(template.id) }
                        ForEach(store.state.training.availablePrograms.filter { $0.id != activeProgram?.id }) { destination in
                            Button("Move to \(destination.name)", systemImage: "folder") {
                                store.moveTemplate(template.id, toProgram: destination.id, at: destination.templateIDs.count)
                            }
                        }
                    }
                    .swipeActions {
                        Button("Delete", role: .destructive) { showDeleteTemplate = template.id }
                    }
                }
                .onMove { sources, destination in
                    guard let programID = activeProgram?.id else { return }
                    var orderedIDs = activeTemplates.map(\.id)
                    let moving = sources.map { orderedIDs[$0] }
                    orderedIDs.remove(atOffsets: sources)
                    let adjustedDestination = destination - sources.filter { $0 < destination }.count
                    orderedIDs.insert(contentsOf: moving, at: adjustedDestination)
                    store.reorderProgramTemplates(programID: programID, orderedIDs: orderedIDs)
                }
            } header: {
                HStack {
                    Text("Your workouts")
                        .accessibilityIdentifier("training-workouts-heading")
                    Spacer()
                    Button { creatingProgram = false; editingProgramID = nil; showCreate = true } label: { Label("New", systemImage: "plus") }
                        .labelStyle(.titleAndIcon)
                }
            }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))

            Section("Recent sessions") {
                if store.state.training.visibleCompletedSessions.isEmpty {
                    Text("Completed workouts will appear here.").foregroundStyle(.secondary)
                } else {
                    ForEach(store.state.training.visibleCompletedSessions.sorted { $0.startedAt > $1.startedAt }.prefix(8)) { session in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(session.templateName).font(.headline)
                                Text("\(session.localDate) · \(session.exercises.flatMap(\.sets).filter(\.completed).count) completed sets")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(volume(session)).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                        }
                    }
                }
            }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))

            Section("Exercise library") {
                Label("\(store.state.training.exercises.count) exercises available", systemImage: "figure.strengthtraining.traditional")
                Text("Built-in exercise names and instructions come from the existing Logbook library. Add custom exercises from a workout plan.")
                    .font(.footnote).foregroundStyle(.secondary)
            }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
        }
        .navigationTitle("Manage Program")
        .logbookPageStyle(.training)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { EditButton().accessibilityIdentifier("training-edit-mode") }
            ToolbarItem(placement: .topBarTrailing) { Button { creatingProgram = false; editingProgramID = nil; showCreate = true } label: { Image(systemName: "plus") }.accessibilityLabel("New workout") }
        }
        .environment(\.editMode, $editMode)
        .alert(creatingProgram ? "New program" : (editingProgramID == nil ? "New workout" : "Rename program"), isPresented: $showCreate) {
            TextField("Workout name", text: $workoutName)
            Button(editingProgramID == nil ? "Create" : "Save") {
                if creatingProgram {
                    if let id = store.addProgram(name: workoutName, activate: false) {
                        if store.state.training.activeSession == nil { store.setActiveProgram(id) }
                        else { pendingProgramID = id }
                    }
                } else if let editingProgramID {
                    store.renameProgram(editingProgramID, name: workoutName)
                } else {
                    _ = store.addTemplate(name: workoutName)
                }
                workoutName = ""
                creatingProgram = false
                editingProgramID = nil
            }
            Button("Cancel", role: .cancel) { workoutName = ""; creatingProgram = false; editingProgramID = nil }
        } message: { Text(creatingProgram ? "Each program keeps its own workout order and next scheduled workout." : (editingProgramID == nil ? "You can add exercises after creating it." : "Workout history is unchanged when a program is renamed.")) }
        .confirmationDialog("Switch workout program?", isPresented: Binding(
            get: { pendingProgramID != nil },
            set: { if !$0 { pendingProgramID = nil } }
        ), titleVisibility: .visible) {
            Button("Switch program") {
                if let pendingProgramID { store.setActiveProgram(pendingProgramID) }
                pendingProgramID = nil
            }
            Button("Keep current program", role: .cancel) { pendingProgramID = nil }
        } message: {
            Text("Your unfinished workout stays attached to its original program and will not be moved.")
        }
        .confirmationDialog("Delete this workout plan?", isPresented: Binding(
            get: { showDeleteTemplate != nil },
            set: { if !$0 { showDeleteTemplate = nil } }
        ), titleVisibility: .visible) {
            Button("Delete plan", role: .destructive) {
                if let id = showDeleteTemplate { store.deleteTemplate(id) }
                showDeleteTemplate = nil
            }
        } message: { Text("Completed sessions keep their saved workout details.") }
        .sheet(isPresented: $showActiveWorkout) {
            ActiveWorkoutScreen().presentationDetents([.large]).presentationDragIndicator(.visible)
        }
        .onAppear { presentRequestedWorkoutIfNeeded() }
        .onChange(of: store.activeWorkoutPresentationRequest) { _, _ in presentRequestedWorkoutIfNeeded() }
    }

    private func requestProgramSwitch(_ id: UUID) {
        guard id != activeProgram?.id else { return }
        if store.state.training.activeSession != nil { pendingProgramID = id }
        else { store.setActiveProgram(id) }
    }

    private func presentRequestedWorkoutIfNeeded() {
        guard store.activeWorkoutPresentationRequest != nil,
              store.state.training.activeSession != nil else { return }
        showActiveWorkout = true
        store.consumeActiveWorkoutPresentationRequest()
    }

    private func volume(_ session: WorkoutSession) -> String {
        let value = session.exercises.flatMap(\.sets).filter(\.completed).reduce(0.0) { $0 + ($1.weightKg ?? 0) * Double($1.reps) }
        return value > 0 ? "\(Int(value)) kg" : "Saved"
    }
}

struct WorkoutTemplateScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    let templateID: UUID
    @State private var showExercisePicker = false
    @State private var replacingPlannedID: UUID?
    @State private var pendingPlannedRemoval: PlannedExercise?
    @State private var startSession = false
    @State private var expandedExerciseIDs = Set<UUID>()
    @State private var editingName = false
    @State private var nameDraft = ""

    private var template: WorkoutTemplate? { store.state.training.templates.first { $0.id == templateID } }

    var body: some View {
        Group {
            if let template {
                List {
                    HStack(spacing: 20) {
                        MuscleGroupGraphic(muscles: template.targetMuscles.map(\.rawValue), accent: store.state.home.theme.palette.graphicColor(.training), secondaryMuscles: template.secondaryTargets(in: store.state.training.exercises).map(\.rawValue)).frame(width: 106, height: 160)
                        VStack(alignment: .leading, spacing: 7) {
                            if let position = store.state.training.activeProgram?.templateIDs.firstIndex(of: template.id), let program = store.state.training.activeProgram {
                                Text("Workout \(position + 1) of \(program.templateIDs.count)").font(.caption.weight(.semibold)).foregroundStyle(store.state.home.theme.palette.mutedColor)
                            }
                            Text(template.name).font(.title2.bold())
                            Text("\(template.exercises.count) exercises · \(template.exercises.reduce(0) { $0 + $1.sets.count }) planned sets")
                                .font(.subheadline).foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                            if !template.exercises.isEmpty {
                                let sets = template.exercises.reduce(0) { $0 + $1.sets.count }
                                Text("Estimated \(max(1, sets * 2 + template.exercises.count * 2 + 5)) min")
                                    .font(.caption).foregroundStyle(store.state.home.theme.palette.mutedColor)
                            }
                            Text(template.targetMuscles.isEmpty ? "No targets configured" : template.targetMuscles.map(\.title).sorted().joined(separator: " · "))
                                .font(.caption).foregroundStyle(store.state.home.theme.palette.mutedColor)
                                .accessibilityIdentifier("workout-target-summary")
                            let secondary = template.secondaryTargets(in: store.state.training.exercises)
                            if !secondary.isEmpty {
                                Text("Secondary · \(secondary.map(\.title).sorted().joined(separator: " · "))")
                                    .font(.caption).foregroundStyle(store.state.home.theme.palette.mutedColor)
                            }
                            if store.state.training.activeProgram?.templateIDs.contains(template.id) == true {
                                Button(store.state.training.scheduledTemplate?.id == template.id ? "Next Workout ✓" : "Set as Next Workout") { store.setNextWorkout(template.id) }
                                    .buttonStyle(.bordered).accessibilityIdentifier("workout-template-set-next")
                            }
                        }
                    }.logbookCardRow(store.state.home.theme.palette)
                        Section("Target muscles") {
                            Menu {
                                Button("Use exercise metadata") { store.setTemplateTargetMuscles(templateID, regions: nil) }
                                Button("Show neutral map") { store.setTemplateTargetMuscles(templateID, regions: []) }
                                ForEach(MuscleRegion.allCases) { region in
                                    Button {
                                        var selected = template.targetMuscles
                                        if selected.contains(region) { selected.remove(region) } else { selected.insert(region) }
                                        store.setTemplateTargetMuscles(templateID, regions: selected.map(\.rawValue))
                                    } label: {
                                        if template.targetMuscles.contains(region) { Label(region.title, systemImage: "checkmark") }
                                        else { Text(region.title) }
                                    }
                                }
                            } label: { Label("Edit targets", systemImage: "slider.horizontal.3").frame(maxWidth: .infinity, minHeight: 44, alignment: .leading).contentShape(Rectangle()) }
                            .buttonStyle(.bordered).accessibilityIdentifier("workout-configure-targets")
                        }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                    if template.exercises.isEmpty {
                        Section {
                            Button { replacingPlannedID = nil; showExercisePicker = true } label: {
                                Label("Add Exercises", systemImage: "plus.circle").frame(maxWidth: .infinity, minHeight: 44)
                            }.buttonStyle(.borderedProminent).foregroundStyle(LogbookArea.training.onAccent(store.state.home.theme.palette))
                                .accessibilityIdentifier("workout-empty-add-exercises")
                            Text("Add at least one exercise before starting this plan. Quick Workout remains available for an intentional freeform session.").font(.footnote).foregroundStyle(.secondary)
                        }.listRowBackground(Color.clear)
                    } else {
                    Section {
                        Button { startSession = true } label: {
                            Label("Start \(template.name)", systemImage: "play.fill").frame(maxWidth: .infinity, alignment: .center)
                        }
                        .font(.headline).buttonStyle(.borderedProminent).foregroundStyle(LogbookArea.training.onAccent(store.state.home.theme.palette))
                            .accessibilityIdentifier("workout-template-start")
                    }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                    }
                    Section {
                        if template.exercises.isEmpty {
                            Text("Add exercises to make this plan ready to start.").foregroundStyle(.secondary)
                        }
                        ForEach(template.exercises) { exercise in
                            VStack(alignment: .leading, spacing: 0) {
                                HStack(alignment: .top) {
                                Button {
                                    if expandedExerciseIDs.contains(exercise.id) {
                                        expandedExerciseIDs.remove(exercise.id)
                                    } else {
                                        expandedExerciseIDs.insert(exercise.id)
                                    }
                                } label: {
                                    HStack(alignment: .center, spacing: 12) {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(exercise.name).font(.headline)
                                            Text("\(exercise.muscle) · \(exercise.sets.count) sets · \(exercise.trackingMode?.title ?? "Weight + reps") · \(exercise.equipment)")
                                                .font(.caption).foregroundStyle(store.state.home.theme.palette.mutedColor)
                                            if let performance = previousPerformance(exercise) {
                                                Text("Previous · \(performance)").font(.caption).foregroundStyle(store.state.home.theme.palette.mutedColor)
                                            }
                                        }
                                        Spacer(minLength: 8)
                                        Image(systemName: expandedExerciseIDs.contains(exercise.id) ? "chevron.up" : "chevron.down")
                                            .font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                                    }
                                    .contentShape(Rectangle())
                                    .padding(.vertical, 5)
                                }
                                .buttonStyle(.plain)
                                .accessibilityIdentifier("planned-exercise-\(exercise.id.uuidString)")
                                .accessibilityValue("\(expandedExerciseIDs.contains(exercise.id) ? "Expanded" : "Collapsed")\(exercise.supersetID == nil ? "" : " · Superset")")
                                Menu {
                                    Button("Replace exercise", systemImage: "arrow.triangle.2.circlepath") { replacingPlannedID = exercise.id; showExercisePicker = true }
                                    if let index = template.exercises.firstIndex(where: { $0.id == exercise.id }) {
                                        if index > 0 { Button("Move up", systemImage: "arrow.up") { movePlannedExercise(exercise.id, by: -1) } }
                                        if index + 1 < template.exercises.count { Button("Move down", systemImage: "arrow.down") { movePlannedExercise(exercise.id, by: 1) } }
                                    }
                                    Button("Remove exercise", systemImage: "trash", role: .destructive) { pendingPlannedRemoval = exercise }
                                } label: { Image(systemName: "ellipsis.circle").frame(width: 44, height: 44) }
                                .buttonStyle(.borderless).accessibilityLabel("Actions for \(exercise.name)")
                                .accessibilityIdentifier("planned-exercise-actions-\(exercise.id.uuidString)")
                                }


                                if expandedExerciseIDs.contains(exercise.id) {
                                    Menu {
                                        ForEach(ExerciseTrackingMode.allCases) { mode in
                                            Button {
                                                store.configurePlannedExercise(templateID: templateID, exerciseID: exercise.id, setCount: exercise.sets.count, reps: exercise.sets.first?.reps ?? 8, restSeconds: exercise.restSeconds, trackingMode: mode)
                                            } label: {
                                                if mode == (exercise.trackingMode ?? .weightAndReps) { Label(mode.title, systemImage: "checkmark") }
                                                else { Text(mode.title) }
                                            }
                                        }
                                    } label: {
                                        HStack {
                                            Text("Tracking mode").foregroundStyle(store.state.home.theme.palette.textColor)
                                            Spacer()
                                            Text((exercise.trackingMode ?? .weightAndReps).title)
                                            Image(systemName: "chevron.up.chevron.down").font(.caption)
                                        }.frame(maxWidth: .infinity, minHeight: 44).contentShape(Rectangle())
                                    }
                                    .accessibilityIdentifier("planned-exercise-tracking-\(exercise.id.uuidString)")
                                    .accessibilityValue((exercise.trackingMode ?? .weightAndReps).title)
                                    Stepper("Sets · \(exercise.sets.count)", value: Binding(
                                        get: { exercise.sets.count },
                                        set: { store.configurePlannedExercise(templateID: templateID, exerciseID: exercise.id, setCount: $0, reps: exercise.sets.first?.reps ?? 8, restSeconds: exercise.restSeconds) }
                                    ), in: 1...30)
                                    .accessibilityIdentifier("planned-exercise-sets-\(exercise.id.uuidString)")
                                    Stepper("Reps · \(exercise.sets.first?.reps ?? 8)", value: Binding(
                                        get: { exercise.sets.first?.reps ?? 8 },
                                        set: { store.configurePlannedExercise(templateID: templateID, exerciseID: exercise.id, setCount: exercise.sets.count, reps: $0, restSeconds: exercise.restSeconds) }
                                    ), in: 1...100)
                                    .accessibilityIdentifier("planned-exercise-reps-\(exercise.id.uuidString)")
                                    Stepper("Rest · \(exercise.restSeconds.map { "\($0)s" } ?? "90s default")", value: Binding(
                                        get: { exercise.restSeconds ?? 90 },
                                        set: { store.configurePlannedExercise(templateID: templateID, exerciseID: exercise.id, setCount: exercise.sets.count, reps: exercise.sets.first?.reps ?? 8, restSeconds: $0) }
                                    ), in: 15...600, step: 15)
                                    .accessibilityIdentifier("planned-exercise-rest-\(exercise.id.uuidString)")
                                    if exercise.restSeconds != nil {
                                        Button("Use workout default rest") {
                                            store.configurePlannedExercise(templateID: templateID, exerciseID: exercise.id, setCount: exercise.sets.count, reps: exercise.sets.first?.reps ?? 8, restSeconds: nil)
                                        }
                                    }
                                }
                            }
                            .logbookCardRow(store.state.home.theme.palette)
                            .swipeActions {
                                Button("Remove", role: .destructive) { pendingPlannedRemoval = exercise }
                            }
                            .contextMenu {
                                if let index = template.exercises.firstIndex(where: { $0.id == exercise.id }), index > 0 {
                                    let previous = template.exercises[index - 1]
                                    Button("Superset with \(previous.name)", systemImage: "link") {
                                        store.setSuperset(templateID: templateID, exerciseIDs: [previous.id, exercise.id])
                                    }
                                }
                                if exercise.supersetID != nil {
                                    Button("Remove from superset", systemImage: "link.slash") {
                                        store.ungroupExercise(templateID: templateID, exerciseID: exercise.id)
                                    }
                                }
                            }
                        }
                        .onMove { sources, destination in
                            var orderedIDs = template.exercises.map(\.id)
                            let moving = sources.map { orderedIDs[$0] }
                            orderedIDs.remove(atOffsets: sources)
                            let adjustedDestination = destination - sources.filter { $0 < destination }.count
                            orderedIDs.insert(contentsOf: moving, at: adjustedDestination)
                            store.reorderTemplateExercises(templateID: templateID, orderedIDs: orderedIDs)
                        }
                    } header: { Text("Exercise plan") }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                    Section("Plan") {
                        Button("Rename workout", systemImage: "pencil") { nameDraft = template.name; editingName = true }.buttonStyle(.bordered).frame(minHeight: 44)
                        Text("Editing this plan creates a new version. Workouts already saved keep their original exercise and set details.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                }
                .navigationTitle(template.name)
        .logbookPageStyle(.training)
                .toolbar {
                    ToolbarItemGroup(placement: .topBarTrailing) {
                        Button { replacingPlannedID = nil; showExercisePicker = true } label: {
                            Label("Add exercise", systemImage: "plus")
                        }
                        .labelStyle(.iconOnly)
                        .accessibilityIdentifier("workout-template-add-exercise")
                        EditButton()
                    }
                }
            } else {
                ContentUnavailableView("Workout plan unavailable", systemImage: "dumbbell")
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showExercisePicker) {
            ExercisePickerScreen { exercise in addExercise(exercise) }
                .presentationDetents([.large]).presentationDragIndicator(.visible)
        }
        .sheet(isPresented: $startSession) {
            Group {
                if let template { ActiveWorkoutScreen(onStart: { store.startWorkout(template) }) }
            }
            .presentationDetents([.large]).presentationDragIndicator(.visible)
        }
        .confirmationDialog("Remove planned exercise?", isPresented: Binding(get: { pendingPlannedRemoval != nil }, set: { if !$0 { pendingPlannedRemoval = nil } }), titleVisibility: .visible) {
            if let exercise = pendingPlannedRemoval {
                Button("Remove \(exercise.name)", role: .destructive) { store.removeExercise(exercise.id, fromTemplate: templateID); pendingPlannedRemoval = nil }
            }
            Button("Cancel", role: .cancel) { pendingPlannedRemoval = nil }
        } message: { Text("Changes this future plan only. Saved workouts, the active session, logged sets, the exercise library and training-cycle position are preserved.") }
        .alert("Rename workout", isPresented: $editingName) {
            TextField("Workout name", text: $nameDraft)
            Button("Save") { store.renameTemplate(templateID, name: nameDraft) }
            Button("Cancel", role: .cancel) { }
        }
    }

    private func movePlannedExercise(_ id: UUID, by offset: Int) {
        guard let template, let index = template.exercises.firstIndex(where: { $0.id == id }), template.exercises.indices.contains(index + offset) else { return }
        var ids = template.exercises.map(\.id)
        ids.swapAt(index, index + offset)
        store.reorderTemplateExercises(templateID: templateID, orderedIDs: ids)
    }

    private func addExercise(_ exercise: ExerciseDefinition) {
        if let replacingPlannedID {
            _ = store.replacePlannedExercise(replacingPlannedID, inTemplate: templateID, with: exercise)
            self.replacingPlannedID = nil
            return
        }
        store.appendExercise(exercise, toTemplate: templateID)
        if let addedID = store.state.training.templates
            .first(where: { $0.id == templateID })?.exercises.last?.id {
            expandedExerciseIDs.insert(addedID)
        }
    }
    private func previousPerformance(_ exercise: PlannedExercise) -> String? {
        let sessions = store.state.training.visibleCompletedSessions.sorted { ($0.finishedAt ?? $0.startedAt) > ($1.finishedAt ?? $1.startedAt) }
        guard let row = sessions.lazy.compactMap({ $0.exercises.first { $0.exerciseID == exercise.exerciseID } }).first,
              let set = row.sets.first(where: \.completed) else { return nil }
        let unit = store.state.home.preferredWeightUnit
        func weightText(_ value: Double) -> String {
            "\((unit == "lb" ? value * 2.2046226218 : value).formatted(.number.precision(.fractionLength(0...1)))) \(unit)"
        }
        switch row.trackingMode ?? exercise.trackingMode ?? .weightAndReps {
        case .weightAndReps:
            guard let weight = set.weightKg else { return nil }
            return "\(weightText(weight)) × \(set.reps)"
        case .repsOnly: return "\(set.reps) reps"
        case .duration: return set.durationSeconds.map { "\($0)s" }
        case .weightAndDistance:
            guard let weight = set.weightKg, let meters = set.distanceMeters else { return nil }
            return "\(weightText(weight)) · \(meters.formatted(.number.precision(.fractionLength(0...1)))) m"
        }
    }

}

struct ExercisePickerScreen: View {
    @Environment(\.dismiss) private var dismiss
    let select: (ExerciseDefinition) -> Void

    var body: some View {
        NavigationStack {
            ExerciseCatalogList { exercise in select(exercise); dismiss() }
                .navigationTitle("Choose exercise")
                .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } } }
        }
    }
}

struct ExerciseLibraryScreen: View {
    var body: some View { ExerciseCatalogList(select: nil).navigationTitle("Exercise Library") }
}

/// Both plan add/replace and the standalone library share filtering and details.
private struct ExerciseCatalogList: View {
    @EnvironmentObject private var store: LogbookStore
    let select: ((ExerciseDefinition) -> Void)?
    @State private var search = ""
    @State private var muscle = "All muscles"
    @State private var equipment = "All equipment"
    @State private var showCustom = false
    @State private var detail: ExerciseDefinition?

    private var filtered: [ExerciseDefinition] {
        store.state.training.exercises.filter {
            $0.matches(query: search, muscle: muscle == "All muscles" ? nil : muscle,
                       equipment: equipment == "All equipment" ? nil : equipment)
        }.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
    private var muscles: [String] { Array(Set(store.state.training.exercises.flatMap(\.primaryMuscleLabels))).sorted() }
    private var equipmentOptions: [String] { Array(Set(store.state.training.exercises.map(\.equipment))).sorted() }

    var body: some View {
        List {
            Section {
                Button { showCustom = true } label: { Label("Create custom exercise", systemImage: "plus.circle") }
                    .accessibilityIdentifier("exercise-picker-create-custom")
                Picker("Muscle", selection: $muscle) {
                    Text("All muscles").tag("All muscles")
                    ForEach(muscles, id: \.self) { Text($0).tag($0) }
                }.accessibilityIdentifier("exercise-library-muscle-filter")
                Picker("Equipment", selection: $equipment) {
                    Text("All equipment").tag("All equipment")
                    ForEach(equipmentOptions, id: \.self) { Text($0).tag($0) }
                }.accessibilityIdentifier("exercise-library-equipment-filter")
            }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
            Section("Exercises · \(filtered.count)") {
                if filtered.isEmpty {
                    ContentUnavailableView.search(text: search)
                }
                ForEach(filtered) { exercise in
                    if let select {
                        HStack(spacing: 8) {
                            Button { select(exercise) } label: { ExerciseCatalogRow(exercise: exercise) }
                                .buttonStyle(.borderless).foregroundStyle(.primary)
                                .accessibilityIdentifier("exercise-picker-result-\(exercise.id)")
                            Button { detail = exercise } label: {
                                Image(systemName: "info.circle").frame(width: 44, height: 44)
                            }.buttonStyle(.borderless).accessibilityLabel("Technique and history for \(exercise.name)")
                                .accessibilityIdentifier("exercise-library-info-\(exercise.id)")
                        }
                    } else {
                        NavigationLink(destination: ExerciseCatalogDetail(exercise: exercise, select: nil)) {
                            ExerciseCatalogRow(exercise: exercise)
                        }.accessibilityIdentifier("exercise-library-result-\(exercise.id)")
                    }
                }
            }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
        }
        .logbookPageStyle(.training).navigationBarTitleDisplayMode(.inline)
        .searchable(text: $search, prompt: "Name, alias, muscle, or equipment")
        .sheet(item: $detail) { exercise in
            NavigationStack {
                ExerciseCatalogDetail(exercise: exercise, select: select)
                    .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close") { detail = nil } } }
            }
        }
        .sheet(isPresented: $showCustom) {
            CustomExerciseScreen { item in
                if let select { select(item) }
            }.presentationDetents([.medium, .large]).presentationDragIndicator(.visible)
        }
    }
}

private struct ExerciseCatalogRow: View {
    let exercise: ExerciseDefinition
    var body: some View {
        HStack(spacing: 12) {
            if let asset = exercise.demonstrationAsset {
                Image(asset).resizable().scaledToFit().frame(width: 64, height: 64).background(.white, in: RoundedRectangle(cornerRadius: 8))
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(exercise.name).font(.headline)
                Text("\(exercise.primaryMuscleLabels.joined(separator: " · ")) · \(exercise.equipment)")
                    .font(.caption).foregroundStyle(.secondary)
                if exercise.isCustom { Text("Custom exercise").font(.caption2).foregroundStyle(.secondary) }
            }.frame(maxWidth: .infinity, minHeight: 44, alignment: .leading).contentShape(Rectangle())
        }
    }
}

private struct ExerciseCatalogDetail: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    let exercise: ExerciseDefinition
    let select: ((ExerciseDefinition) -> Void)?
    @State private var addedTo: String?
    private var history: [WorkoutSession] {
        store.state.training.visibleCompletedSessions.filter {
            $0.exercises.contains { $0.exerciseID == exercise.id }
        }.sorted { $0.startedAt > $1.startedAt }
    }
    var body: some View {
        List {
            Section("Technique") {
                if let assets = exercise.demonstrationAssets, !assets.isEmpty {
                    HStack {
                        ForEach(assets, id: \.self) { asset in Image(asset).resizable().scaledToFit().frame(maxWidth: .infinity, maxHeight: 280) }
                    }.padding(8).background(.white, in: RoundedRectangle(cornerRadius: 12))
                        .accessibilityElement(children: .ignore).accessibilityLabel("Demonstration positions for \(exercise.name)")
                        .accessibilityAddTraits(.isImage).accessibilityIdentifier("exercise-library-demonstration")
                } else if let asset = exercise.demonstrationAsset {
                    Image(asset).resizable().scaledToFit().frame(maxWidth: .infinity, maxHeight: 280)
                        .padding(8).background(.white, in: RoundedRectangle(cornerRadius: 12))
                        .accessibilityLabel("Demonstration of \(exercise.name)")
                } else {
                    Text("Demonstration image unavailable for this exercise.").font(.footnote).foregroundStyle(.secondary)
                }
                LabeledContent("Primary", value: exercise.primaryMuscleLabels.joined(separator: " · "))
                    .accessibilityElement(children: .ignore).accessibilityLabel("Primary muscles")
                    .accessibilityValue(exercise.primaryMuscleLabels.joined(separator: " · "))
                    .accessibilityIdentifier("exercise-library-primary")
                if !exercise.secondary.isEmpty { LabeledContent("Secondary", value: exercise.secondary.joined(separator: " · ")) }
                LabeledContent("Equipment", value: exercise.equipment)
                LabeledContent("Measurements", value: (exercise.trackingMode ?? .weightAndReps).title)
                if let aliases = exercise.aliases, !aliases.isEmpty { LabeledContent("Also called", value: aliases.joined(separator: " · ")) }
                DisclosureGroup("Full technique notes") {
                    Text(exercise.description.isEmpty ? "No technique notes saved." : exercise.description)
                }
            }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
            Section {
                if let select {
                    Button { select(exercise); dismiss() } label: { Label("Choose this exercise", systemImage: "plus.circle.fill").frame(minHeight: 44) }
                        .accessibilityIdentifier("exercise-library-choose")
                } else {
                    Menu {
                        ForEach(store.state.training.templates) { template in
                            Button(template.name) { store.appendExercise(exercise, toTemplate: template.id); addedTo = template.name }
                        }
                    } label: { Label("Add to Workout", systemImage: "plus.circle.fill").frame(maxWidth: .infinity, minHeight: 44, alignment: .leading).contentShape(Rectangle()) }
                        .buttonStyle(.bordered).disabled(store.state.training.templates.isEmpty).accessibilityIdentifier("exercise-library-add-to-workout")
                    if store.state.training.templates.isEmpty { Text("Create a workout in Manage Program first.").font(.footnote).foregroundStyle(.secondary) }
                    if store.state.training.activeSession != nil {
                        Button("Add to current session", systemImage: "plus") { store.addExerciseToActive(exercise); addedTo = "current session" }
                    }
                    if let addedTo { Label("Added to \(addedTo)", systemImage: "checkmark.circle.fill").foregroundStyle(.green) }
                }
            }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
            Section("Your recorded history · \(history.count)") {
                if history.isEmpty { Text("No completed sessions for this exercise yet.").foregroundStyle(.secondary) }
                ForEach(history) { session in
                    NavigationLink(destination: WorkoutHistoryDetailScreen(sessionID: session.id)) {
                        VStack(alignment: .leading) {
                            Text(session.templateName)
                            Text(session.localDate).font(.caption).foregroundStyle(.secondary)
                            let completed = session.exercises.filter { $0.exerciseID == exercise.id }.flatMap(\.sets).filter(\.completed)
                            Text("\(completed.count) completed sets").font(.caption)
                        }
                    }
                }
            }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
            if let credit = exercise.attribution {
                Section("Sources and licenses") {
                    if let source = URL(string: credit.sourceURL) { Link("Exercise source · \(credit.author)", destination: source) }
                    if let license = URL(string: credit.licenseURL) { Link(credit.license, destination: license) }
                    if let author = credit.imageAuthor { Text("Demonstration: \(author)").font(.footnote) }
                    if let license = credit.imageLicense, let url = credit.imageLicenseURL, let destination = URL(string: url) { Link(license, destination: destination) }
                    if let url = credit.imageSourceURL, let destination = URL(string: url) { Link("Original demonstration source", destination: destination) }
                }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
            }
        }.navigationTitle(exercise.name).navigationBarTitleDisplayMode(.inline).logbookPageStyle(.training)
    }
}

struct CustomExerciseScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    let onCreate: (ExerciseDefinition) -> Void
    @State private var name = ""
    @State private var muscle = "Other"
    @State private var equipment = ""
    @State private var instructions = ""
    @State private var trackingMode: ExerciseTrackingMode = .weightAndReps

    var body: some View {
        NavigationStack {
            Form {
                TextField("Exercise name", text: $name).accessibilityIdentifier("custom-exercise-name")
                TextField("Primary muscle", text: $muscle).accessibilityIdentifier("custom-exercise-muscle")
                TextField("Equipment", text: $equipment).accessibilityIdentifier("custom-exercise-equipment")
                Picker("Tracking mode", selection: $trackingMode) {
                    ForEach(ExerciseTrackingMode.allCases) { mode in Text(mode.title).tag(mode) }
                }
                TextField("Optional instructions", text: $instructions, axis: .vertical).lineLimit(2...5)
            }
            .navigationTitle("Custom exercise")
        .logbookPageStyle(.training)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard let item = store.addCustomExercise(name: name, muscle: muscle, equipment: equipment.isEmpty ? "Other" : equipment, instructions: instructions, trackingMode: trackingMode) else { return }
                        onCreate(item); dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .accessibilityIdentifier("custom-exercise-save")
                }
            }
        }
    }
}

struct ActiveWorkoutScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    @State private var setError: String?
    @State private var showExercisePicker = false
    @State private var replacingExerciseID: UUID?
    @State private var showFinishConfirmation = false
    @State private var showDiscardConfirmation = false
    @State private var incompleteCount = 0
    @State private var expandedExerciseID: UUID?
    @State private var showCompletionSummary = false
    @State private var completedSessionForSummary: WorkoutSession?
    var onStart: (() -> Void)?

    private var session: WorkoutSession? { store.state.training.activeSession }
    private var completedSetCount: Int { session?.exercises.flatMap(\.sets).filter(\.completed).count ?? 0 }
    private var focusedExerciseID: UUID? { session?.currentExerciseID }

    var body: some View {
        NavigationStack {
            Group {
                if let session {
                    VStack(spacing: 0) {
                        restTimerCard(for: session)
                        List {
                            Section { controlCentre(session) }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                            ForEach(session.exercises) { exercise in
                            let isExpanded = (expandedExerciseID ?? focusedExerciseID) == exercise.id
                            Section {
                                if isExpanded {
                                    setTableHeader(for: exercise)
                                    ForEach(exercise.sets) { set in
                                        WorkoutSetEditor(exercise: exercise, set: set)
                                    }
                                    if let suggestion = suggestedProgression(for: exercise) {
                                        HStack {
                                            Button {
                                                _ = store.acceptProgressionSuggestion(exerciseID: exercise.id, weightKg: suggestion)
                                            } label: {
                                                Label("Accept · \(suggestion.formatted(.number.precision(.fractionLength(0...1)))) kg", systemImage: "arrow.up.right")
                                                    .font(.caption.weight(.semibold))
                                            }
                                            .buttonStyle(.borderless)
                                            .accessibilityIdentifier("accept-progression-suggestion")
                                            Spacer()
                                            Button("Not now") { store.declineProgressionSuggestion(exerciseID: exercise.id) }
                                                .font(.caption)
                                                .buttonStyle(.borderless)
                                                .accessibilityIdentifier("decline-progression-suggestion")
                                        }
                                    }
                                    TextField("Exercise notes", text: Binding(
                                        get: { exercise.notes },
                                        set: { store.updateExerciseNotes($0, exerciseID: exercise.id) }
                                    ), axis: .vertical)
                                        .lineLimit(1...3)
                                        .accessibilityIdentifier("exercise-notes-\(exercise.id.uuidString)")
                                    Button { store.addSet(toExercise: exercise.id) } label: { Label("Add set", systemImage: "plus") }
                                } else {
                                    Button { expandedExerciseID = exercise.id } label: {
                                        HStack {
                                            VStack(alignment: .leading, spacing: 3) {
                                                Text(exercise.name).font(.subheadline.weight(.semibold))
                                                Text("\(exercise.sets.filter(\.completed).count) of \(exercise.sets.count) sets complete")
                                                    .font(.caption).foregroundStyle(.secondary)
                                            }
                                            Spacer()
                                            Image(systemName: "chevron.down").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                                        }
                                        .contentShape(Rectangle())
                                    }
                                    .buttonStyle(.plain)
                                }
                            } header: {
                                Button {
                                    expandedExerciseID = isExpanded ? nil : exercise.id
                                } label: {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 3) {
                                            Text(exercise.name)
                                            Text("\(exercise.muscle) · \(exercise.equipment)")
                                                .font(.caption2).textCase(nil).foregroundStyle(.secondary)
                                        }
                                        Spacer()
                                        Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                                            .font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                                    }
                                }
                                .buttonStyle(.plain)
                                .accessibilityIdentifier("active-exercise-header-\(exercise.id.uuidString)")
                                .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")
                                .contextMenu {
                                    if exercise.hasStarted != true && exercise.sets.allSatisfy({ !$0.completed && $0.weightKg == nil }) {
                                        Button("Replace exercise", systemImage: "arrow.2.squarepath") {
                                            replacingExerciseID = exercise.id
                                            showExercisePicker = true
                                        }
                                    }
                                }
                            }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                        }
                        Section {
                            HStack {
                                Label("\(session.exercises.flatMap(\.sets).filter(\.completed).count) / \(session.exercises.flatMap(\.sets).count) sets", systemImage: "checkmark.circle.fill")
                                Spacer()
                                TimelineView(.periodic(from: .now, by: 1)) { context in
                                    Text(elapsed(session, now: context.date)).monospacedDigit().fontWeight(.semibold)
                                }
                            }
                            HStack {
                                Button { session.pausedAt == nil ? store.pauseWorkout() : store.resumeWorkout() } label: { Label(session.pausedAt == nil ? "Pause" : "Resume", systemImage: session.pausedAt == nil ? "pause.fill" : "play.fill") }
                                Spacer()
                                Button { showExercisePicker = true } label: { Label("Add exercise", systemImage: "plus") }
                            }
                        }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                        Section("Workout notes") {
                            TextField("Notes for this workout", text: Binding(
                                get: { session.notes },
                                set: { store.updateWorkoutNotes($0) }
                            ), axis: .vertical)
                                .lineLimit(2...5)
                                .accessibilityIdentifier("active-workout-notes")
                        }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                        Section {
                            Button("Discard workout", role: .destructive) { showDiscardConfirmation = true }
                                .frame(maxWidth: .infinity, alignment: .center)
                        } footer: {
                            Text("The full plan is saved, including unfinished sets. Only completed sets count toward workout statistics.")
                        }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                        }
                        .safeAreaInset(edge: .bottom, spacing: 0) {
                            ActiveWorkoutSummaryBar(session: session) {
                                let result = store.finishWorkout(confirmIncomplete: false)
                                if result == -1 {
                                    completedSessionForSummary = store.state.training.completedSessions.first { $0.id == session.id }
                                    showCompletionSummary = completedSessionForSummary != nil
                                    if completedSessionForSummary == nil { dismiss() }
                                }
                                else if result > 0 { incompleteCount = result; showFinishConfirmation = true }
                            }
                        }
                    }
                    .navigationTitle(session.templateName)
        .logbookPageStyle(.training)
                } else {
                    ContentUnavailableView("No active workout", systemImage: "dumbbell")
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("Close") { dismiss() } }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                    }
                    .accessibilityIdentifier("keyboard-done")
                }
            }
            .sheet(isPresented: $showExercisePicker) {
                ExercisePickerScreen { exercise in
                    if let replacingExerciseID {
                        _ = store.replaceUnstartedActiveExercise(replacingExerciseID, with: exercise)
                        self.replacingExerciseID = nil
                    } else {
                        store.addExerciseToActive(exercise)
                    }
                }
                    .presentationDetents([.large]).presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $showCompletionSummary, onDismiss: { dismiss() }) {
                if let completedSessionForSummary {
                    WorkoutCompletionSummaryScreen(session: completedSessionForSummary)
                        .presentationDetents([.medium, .large]).presentationDragIndicator(.visible)
                }
            }
            .confirmationDialog("Save this workout with unfinished sets?", isPresented: $showFinishConfirmation, titleVisibility: .visible) {
                Button("Finish & Save", role: .destructive) {
                    let finishingID = session?.id
                    guard store.finishWorkout(confirmIncomplete: true) == -1 else {
                        setError = store.persistenceError ?? "The workout could not be saved. Your active workout is preserved."
                        return
                    }
                    completedSessionForSummary = store.state.training.completedSessions.first { $0.id == finishingID }
                    showCompletionSummary = completedSessionForSummary != nil
                    if completedSessionForSummary == nil { dismiss() }
                }
                .accessibilityIdentifier("confirm-finish-workout")
                Button("Return to workout", role: .cancel) { }
            } message: { Text("\(incompleteCount) planned sets will remain saved as unfinished. Only completed sets count in statistics.") }
            .confirmationDialog("Discard this workout?", isPresented: $showDiscardConfirmation, titleVisibility: .visible) {
                Button("Discard workout", role: .destructive) { store.discardWorkout(); dismiss() }
                Button("Keep working", role: .cancel) { }
            }
            .sensoryFeedback(.success, trigger: completedSetCount) { old, new in new > old }
            .sensoryFeedback(.success, trigger: showCompletionSummary) { _, shown in shown }
            .onAppear {
                if session == nil { onStart?() }
                expandCurrentExerciseIfNeeded()
            }
            .onChange(of: session?.id) { _, _ in
                expandCurrentExerciseIfNeeded()
            }
            .onChange(of: focusedExerciseID) { _, newID in
                if newID != nil { expandedExerciseID = newID }
            }
        }
    }

    private func expandCurrentExerciseIfNeeded() {
        guard expandedExerciseID == nil, let session else { return }
        expandedExerciseID = focusedExerciseID ?? session.exercises.first?.id
    }

    private func controlCentre(_ session: WorkoutSession) -> some View {
        let sets = session.exercises.flatMap(\.sets)
        let current = session.exercises.first { $0.id == (expandedExerciseID ?? focusedExerciseID) } ?? session.exercises.first
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(session.templateName).font(.headline)
                Spacer()
                Text("\(sets.filter(\.completed).count)/\(sets.count) sets").font(.caption.monospacedDigit())
            }
            ProgressView(value: Double(sets.filter(\.completed).count), total: Double(max(1, sets.count)))
                .tint(LogbookArea.training.accent(store.state.home.theme.palette))
            if let current {
                HStack {
                    Button("Previous exercise", systemImage: "chevron.left") { selectExercise(in: session, current: current.id, offset: -1) }.labelStyle(.iconOnly)
                    Spacer()
                    Menu(current.name) {
                        ForEach(session.exercises) { exercise in
                            Button("\(exercise.name) · \(exercise.sets.filter(\.completed).count)/\(exercise.sets.count)") { expandedExerciseID = exercise.id }
                        }
                    }.font(.subheadline.weight(.semibold))
                    Spacer()
                    Button("Next exercise", systemImage: "chevron.right") { selectExercise(in: session, current: current.id, offset: 1) }.labelStyle(.iconOnly)
                }
                if let previous = store.state.training.visibleCompletedSessions.sorted(by: { $0.startedAt > $1.startedAt }).compactMap({ $0.exercises.first { $0.exerciseID == current.exerciseID && ($0.trackingMode ?? .weightAndReps) == (current.trackingMode ?? .weightAndReps) } }).first {
                    Text("Previous: " + previous.sets.filter(\.completed).map { set in
                        switch current.trackingMode ?? .weightAndReps {
                        case .weightAndReps: return "\((set.weightKg ?? 0).formatted()) kg × \(set.reps)"
                        case .repsOnly: return "\(set.reps) reps"
                        case .duration: return "\(set.durationSeconds ?? 0)s"
                        case .weightAndDistance: return "\((set.weightKg ?? 0).formatted()) kg · \((set.distanceMeters ?? 0).formatted()) m"
                        }
                    }.joined(separator: " · ")).font(.caption).foregroundStyle(.secondary).lineLimit(3)
                }
                if let nextSet = current.sets.first(where: { !$0.completed }) {
                    Button("Complete Set", systemImage: "checkmark.circle.fill") {
                        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                        if store.toggleSet(exerciseID: current.id, setID: nextSet.id) { setError = nil; expandedExerciseID = nil }
                        else { setError = store.persistenceError ?? "Enter valid measurements in the set row before completing it." }
                    }.buttonStyle(.borderedProminent).foregroundStyle(LogbookArea.training.onAccent(store.state.home.theme.palette))
                        .accessibilityIdentifier("active-complete-current-set")
                }
                if let setError { Text(setError).font(.caption).foregroundStyle(.secondary) }
            }
        }
    }

    private func selectExercise(in session: WorkoutSession, current: UUID, offset: Int) {
        guard let index = session.exercises.firstIndex(where: { $0.id == current }) else { return }
        let target = min(max(0, index + offset), session.exercises.count - 1)
        guard session.exercises.indices.contains(target) else { return }
        expandedExerciseID = session.exercises[target].id
        setError = nil
    }

    private func restTimerCard(for session: WorkoutSession) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("Rest")
                .font(.caption.weight(.medium))
                .textCase(.uppercase)
                .foregroundStyle(.secondary)
                .padding(.leading, 12)

            TimelineView(.periodic(from: .now, by: 1)) { context in
                let timer = store.state.training.activeSession?.restTimer ?? session.restTimer ?? WorkoutRestTimer()
                let remaining = timer.remainingSeconds(at: context.date)
                VStack(alignment: .leading, spacing: 9) {
                    HStack(alignment: .firstTextBaseline) {
                        Label("Rest timer", systemImage: "timer")
                            .font(.subheadline.weight(.semibold))
                        Spacer()
                        Text(remaining > 0 ? restTime(remaining) : "Ready")
                            .font(.system(.title3, design: store.state.home.theme.palette.typography.displayDesign, weight: .semibold).monospacedDigit())
                            .accessibilityIdentifier("rest-timer-value")
                    }
                    ProgressView(value: timer.baseDurationSeconds > 0
                        ? Double(min(timer.currentDurationSeconds, remaining)) / Double(max(1, timer.currentDurationSeconds))
                        : 0)
                        .tint(Color.blue)
                    HStack(spacing: 8) {
                        Button {
                            if timer.isPaused { store.resumeRestTimer() }
                            else { store.pauseRestTimer() }
                        } label: {
                            Label(timer.isPaused ? "Resume" : "Pause",
                                  systemImage: timer.isPaused ? "play.fill" : "pause.fill")
                        }
                        .disabled(!timer.isPaused && remaining == 0)
                        .accessibilityIdentifier("rest-toggle")
                        .accessibilityLabel(timer.isPaused ? "Resume rest timer" : "Pause rest timer")
                        .accessibilityValue(timer.isPaused ? "Paused" : "Running")
                        Button("−15 sec") { store.subtractFifteenSecondsFromRestTimer() }
                            .disabled(remaining == 0)
                            .accessibilityIdentifier("rest-subtract-15")
                        Button("+15 sec") { store.addFifteenSecondsToRestTimer() }
                            .accessibilityIdentifier("rest-add-15")
                        Button("Skip") { store.skipRestTimer() }
                            .disabled(remaining == 0)
                            .accessibilityIdentifier("rest-skip")
                        Spacer(minLength: 0)
                        Menu("\(timer.baseDurationSeconds)s") {
                            ForEach([60, 90, 120, 150, 180], id: \.self) { seconds in
                                Button("\(seconds) seconds") { store.setWorkoutRestDuration(seconds) }
                            }
                        }
                        .accessibilityLabel("Default rest duration, \(timer.baseDurationSeconds) seconds")
                        .accessibilityIdentifier("rest-duration-menu")
                    }
                    .font(.caption.weight(.medium))
                }
                .padding(12)
                .background(Color.blue.opacity(0.12), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 7)
        .padding(.bottom, 5)
        .frame(maxWidth: .infinity)
        .background(.background)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("active-workout-rest-card")
    }

    @ViewBuilder
    private func setTableHeader(for exercise: WorkoutExercise) -> some View {
        HStack(spacing: 4) {
            Text("Set").frame(width: 20, alignment: .center)
            Text("Previous").frame(width: 55, alignment: .leading)
            switch exercise.trackingMode ?? .weightAndReps {
            case .weightAndReps:
                Text("Weight").frame(maxWidth: .infinity, alignment: .leading)
                Text("Reps").frame(maxWidth: .infinity, alignment: .leading)
            case .repsOnly:
                Text("Reps").frame(maxWidth: .infinity, alignment: .leading)
            case .duration:
                Text("Seconds").frame(maxWidth: .infinity, alignment: .leading)
            case .weightAndDistance:
                Text("Weight").frame(maxWidth: .infinity, alignment: .leading)
                Text("Distance").frame(maxWidth: .infinity, alignment: .leading)
            }
            Text("Done").frame(width: 28, alignment: .center)
        }
        .font(.caption2.weight(.medium))
        .foregroundStyle(.secondary)
        .accessibilityIdentifier("workout-set-table-header")
    }

    private func suggestedProgression(for exercise: WorkoutExercise) -> Double? {
        guard (exercise.trackingMode ?? .weightAndReps) == .weightAndReps,
              session?.declinedProgressionExerciseIDs?.contains(exercise.id) != true,
              exercise.sets.allSatisfy({ !$0.completed && $0.weightKg == nil }),
              let prior = store.state.training.visibleCompletedSessions
                .filter({ $0.finishedAt != nil })
                .sorted(by: { $0.startedAt > $1.startedAt })
                .compactMap({ $0.exercises.first(where: { $0.exerciseID == exercise.exerciseID }) })
                .first,
              let priorBest = prior.sets.filter(\.completed).compactMap(\.weightKg).max(), priorBest > 0 else { return nil }
        return priorBest + 2.5
    }

    private func elapsed(_ session: WorkoutSession, now: Date) -> String {
        let end = session.pausedAt ?? now
        let seconds = max(0, Int(end.timeIntervalSince(session.startedAt) - session.pausedSeconds))
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

    private func restTime(_ seconds: Int) -> String {
        String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}

private struct WorkoutCompletionSummaryScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    let session: WorkoutSession

    private var sets: [WorkoutSet] { session.exercises.flatMap(\.sets) }
    private var completedSets: [WorkoutSet] { sets.filter(\.completed) }
    private var volume: Double {
        completedSets.reduce(0) { $0 + ($1.weightKg ?? 0) * Double($1.reps) }
    }
    private var durationMinutes: Int {
        guard let finishedAt = session.finishedAt else { return 0 }
        return max(0, Int(finishedAt.timeIntervalSince(session.startedAt) - session.pausedSeconds) / 60)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    LabeledContent("Duration", value: "\(durationMinutes) min")
                    LabeledContent("Sets completed", value: "\(completedSets.count) of \(sets.count)")
                    LabeledContent("Exercises", value: "\(session.exercises.count)")
                    if volume > 0 { LabeledContent("Lifting volume", value: "\(Int(volume)) kg") }
                } header: { Text(session.templateName) }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                let records = store.state.training.personalRecordEvents.filter { $0.sessionID == session.id }
                if !records.isEmpty {
                    Section {
                        ForEach(records) { record in
                            PersonalRecordAchievementCard(record: record)
                        }
                    } header: {
                        Text("Personal records").accessibilityIdentifier("workout-summary-pr-section")
                    }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                }
                if let next = store.state.training.scheduledTemplate {
                    Section("Next workout") { Text(next.name).font(.headline); Text("\(next.exercises.count) exercises").font(.caption).foregroundStyle(.secondary) }
                        .listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                }
                if !session.notes.isEmpty { Section("Workout notes") { Text(session.notes) }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity)) }
            }
            .navigationTitle("Workout saved")
        .logbookPageStyle(.training)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() }.accessibilityIdentifier("workout-summary-done") } }
        }
    }
}

private struct ActiveWorkoutSummaryBar: View {
    @EnvironmentObject private var store: LogbookStore
    let session: WorkoutSession
    let finish: () -> Void

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let sets = session.exercises.flatMap(\.sets)
            let completed = sets.filter(\.completed)
            let wallElapsed = max(0, context.date.timeIntervalSince(session.startedAt))
            let pausedNow = session.pausedAt.map { max(0, context.date.timeIntervalSince($0)) } ?? 0
            let activeSeconds = max(0, Int(wallElapsed - session.pausedSeconds - pausedNow))
            let volume = completed.reduce(0.0) { total, set in
                total + ((set.weightKg ?? 0) * Double(set.reps))
            }
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Active \(String(format: "%d:%02d", activeSeconds / 60, activeSeconds % 60))")
                        .font(.caption.weight(.semibold).monospacedDigit())
                    Text("\(completed.count)/\(sets.count) sets · \(Int(volume)) kg")
                        .font(.caption2).foregroundStyle(.secondary).lineLimit(1)
                }
                Spacer(minLength: 4)
                Button(action: finish) {
                    Label("Finish & Save", systemImage: "checkmark.circle.fill")
                        .font(.subheadline.weight(.semibold))
                        .padding(.horizontal, 13)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.borderedProminent).foregroundStyle(LogbookArea.training.onAccent(store.state.home.theme.palette))
                .disabled(session.exercises.isEmpty)
                .accessibilityHint(session.exercises.isEmpty ? "Add an exercise before finishing this freeform workout" : "Saves this workout")
                .accessibilityIdentifier("finish-workout")
            }
            .padding(.horizontal, 16)
            .padding(.top, 9)
            .padding(.bottom, 8)
            .background(.regularMaterial)
            .overlay(alignment: .top) { Rectangle().fill(.quaternary).frame(height: 0.5) }
        }
    }
}

private struct WorkoutSetEditor: View {
    @EnvironmentObject private var store: LogbookStore
    let exercise: WorkoutExercise
    let set: WorkoutSet

    private var setIndex: Int { exercise.sets.firstIndex(of: set) ?? 0 }

    private var previous: String {
        let session = store.state.training.visibleCompletedSessions
            .sorted { $0.startedAt > $1.startedAt }
            .first { candidate in candidate.exercises.contains { $0.exerciseID == exercise.exerciseID } }
        guard let previousExercise = session?.exercises.first(where: { $0.exerciseID == exercise.exerciseID }),
              previousExercise.sets.indices.contains(setIndex) else { return "—" }
        let previousSet = previousExercise.sets[setIndex]
        switch exercise.trackingMode ?? .weightAndReps {
        case .weightAndReps:
            guard let weight = previousSet.weightKg else { return "—" }
            return "\(weight.formatted(.number.precision(.fractionLength(0...1)))) × \(previousSet.reps)"
        case .repsOnly:
            return "\(previousSet.reps) reps"
        case .duration:
            guard let seconds = previousSet.durationSeconds else { return "—" }
            return "\(seconds)s"
        case .weightAndDistance:
            guard let weight = previousSet.weightKg, let distance = previousSet.distanceMeters else { return "—" }
            return "\(Int(weight)) kg · \(Int(distance)) m"
        }
    }

    var body: some View {
        HStack(spacing: 4) {
            Text("\(setIndex + 1)")
                .font(.caption.monospacedDigit().weight(.semibold))
                .frame(width: 20)
            Text(previous)
                .font(.system(size: 9, weight: .regular).monospacedDigit())
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(width: 55, alignment: .leading)
                .accessibilityLabel("Previous: \(previous)")
            trackingInputs
            Button { _ = store.toggleSet(exerciseID: exercise.id, setID: set.id) } label: {
                Image(systemName: set.completed ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24)).foregroundStyle(set.completed ? Color.green : Color.secondary)
            }
            .buttonStyle(.plain)
            .frame(width: 28)
            .accessibilityLabel(set.completed ? "Mark set not done" : "Mark set complete")
        }
    }

    @ViewBuilder
    private var trackingInputs: some View {
        switch exercise.trackingMode ?? .weightAndReps {
        case .weightAndReps:
            weightField
            repsField
        case .repsOnly:
            repsField
        case .duration:
            LogbookNumericField("sec", value: Binding(get: { Double(duration.wrappedValue) }, set: { duration.wrappedValue = Int($0) }), integer: true)
                .keyboardType(.numberPad).textFieldStyle(.roundedBorder).frame(maxWidth: .infinity)
                .accessibilityLabel("Duration in seconds")
        case .weightAndDistance:
            weightField
            LogbookNumericField("m", value: distance, fractionDigits: 1)
                .keyboardType(.decimalPad).textFieldStyle(.roundedBorder).frame(maxWidth: .infinity)
                .accessibilityLabel("Distance in meters")
        }
    }

    private var weightField: some View {
        LogbookNumericField("kg", value: weight)
            .keyboardType(.decimalPad).textFieldStyle(.roundedBorder).frame(maxWidth: .infinity)
            .accessibilityLabel("Weight in kilograms")
            .accessibilityIdentifier("workout-set-weight-\(set.id.uuidString)")
    }

    private var repsField: some View {
        LogbookNumericField("Reps", value: Binding(get: { Double(reps.wrappedValue) }, set: { reps.wrappedValue = Int($0) }), integer: true)
            .keyboardType(.numberPad).textFieldStyle(.roundedBorder).frame(maxWidth: .infinity)
            .accessibilityLabel("Repetitions")
            .accessibilityIdentifier("workout-set-reps-\(set.id.uuidString)")
    }

    private var weight: Binding<Double> {
        Binding(get: { set.weightKg ?? 0 }, set: { store.updateSet(exerciseID: exercise.id, setID: set.id, weightKg: $0 > 0 ? $0 : nil, reps: set.reps) })
    }

    private var reps: Binding<Int> {
        Binding(get: { set.reps }, set: { store.updateSet(exerciseID: exercise.id, setID: set.id, weightKg: set.weightKg, reps: $0) })
    }

    private var duration: Binding<Int> {
        Binding(get: { set.durationSeconds ?? 0 }, set: { store.updateSetDuration(exerciseID: exercise.id, setID: set.id, seconds: $0 > 0 ? $0 : nil) })
    }

    private var distance: Binding<Double> {
        Binding(get: { set.distanceMeters ?? 0 }, set: { store.updateSetDistance(exerciseID: exercise.id, setID: set.id, weightKg: set.weightKg, distanceMeters: $0 > 0 ? $0 : nil) })
    }
}

/// A genuine derived record, never awarded for first-session baselines or imported order.
struct PersonalRecordAchievementCard: View {
    @EnvironmentObject private var store: LogbookStore
    let record: WorkoutPersonalRecord
    var compact = false
    private var palette: ThemePalette { store.state.home.theme.palette }
    private var unit: String { store.state.home.preferredWeightUnit }
    private func amount(_ kg: Double) -> String { (unit == "lb" ? kg * 2.2046226218 : kg).formatted(.number.precision(.fractionLength(1))) }
    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 2 : 7) {
            HStack {
                Image(systemName: "trophy.fill").foregroundStyle(palette.semanticColor(.achievements))
                Text(record.exerciseName).font(compact ? .caption.weight(.semibold) : .headline).foregroundStyle(palette.textColor)
                Spacer(minLength: 0)
            }
            Text("Estimated one-rep maximum").font(compact ? .system(size: 8) : .caption).foregroundStyle(palette.mutedColor)
            HStack(alignment: .firstTextBaseline) {
                Text("\(amount(record.previousBestKg)) → \(amount(record.estimatedOneRepMaxKg)) \(unit)").font(compact ? .system(size: 9, weight: .semibold) : .subheadline.weight(.semibold))
                Spacer(minLength: 0)
                Text("+\(amount(record.estimatedOneRepMaxKg - record.previousBestKg)) \(unit)").font(compact ? .system(size: 8, weight: .semibold) : .caption.weight(.semibold)).foregroundStyle(palette.semanticColor(.achievements))
            }
            Text("\(amount(record.weightKg)) \(unit) × \(record.reps) reps · \(record.date.formatted(date: .abbreviated, time: .omitted))")
                .font(compact ? .system(size: 8) : .caption).foregroundStyle(palette.mutedColor)
        }.foregroundStyle(palette.textColor).padding(.vertical, compact ? 1 : 6).lineLimit(compact ? 1 : 3).minimumScaleFactor(0.7)
    }
}
