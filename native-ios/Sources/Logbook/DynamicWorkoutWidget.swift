import SwiftUI

/// Derived from the same persisted draft, journal intention and completed history.
struct DynamicWorkoutWidget: View {
    @EnvironmentObject private var store: LogbookStore
    let palette: ThemePalette
    let size: WidgetSize
    let openTraining: () -> Void
    @State private var showingSession = false
    var body: some View {
        if store.state.training.activeSession != nil {
            TimelineView(.periodic(from: .now, by: 1)) { context in
                content(DashboardWorkoutSnapshot(state: store.state, now: context.date))
            }
        } else { content(DashboardWorkoutSnapshot(state: store.state)) }
    }
    private func content(_ snapshot: DashboardWorkoutSnapshot) -> some View {
        GeometryReader { geometry in
            let compact = size == .small || geometry.size.height < 150
            VStack(alignment: .leading, spacing: compact ? 4 : 7) {
                DashboardWidgetHeader(title: snapshot.status == .rest ? "Rest day" : snapshot.status == .completed ? "Workout completed" : "Workout in progress", symbol: snapshot.status == .rest ? "moon.stars" : snapshot.status == .completed ? "checkmark.circle.fill" : "dumbbell.fill", palette: palette, section: snapshot.status == .rest ? .sleep : .training, compact: compact, completed: snapshot.status == .completed)
                HStack(alignment: .top, spacing: 8) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(snapshot.status == .rest ? "Recovery today" : snapshot.session?.templateName ?? "Workout")
                            .font(.system(size: compact ? 17 : 23, weight: .bold, design: palette.typography.displayDesign)).lineLimit(2).minimumScaleFactor(0.8)
                        if snapshot.status == .rest {
                            Text(snapshot.next.map { "Next · \($0.name)" } ?? "No upcoming workout").font(.system(size: compact ? 10 : 12)).foregroundStyle(palette.mutedColor).lineLimit(2)
                        } else {
                            Text("\(snapshot.completedExercises) exercises · \(snapshot.completedSets)/\(snapshot.plannedSets) sets")
                                .font(.system(size: compact ? 10 : 12)).foregroundStyle(palette.mutedColor).lineLimit(1).minimumScaleFactor(0.8)
                            Text(duration(snapshot.elapsedSeconds) + (snapshot.session?.pausedAt == nil ? "" : " · Paused"))
                                .font(.system(size: compact ? 12 : 16, weight: .semibold, design: palette.typography.displayDesign)).monospacedDigit()
                                .accessibilityIdentifier("dashboard-workout-elapsed")
                            if snapshot.status == .active {
                                ProgressView(value: WidgetProgress.fraction(Double(snapshot.completedSets), goal: Double(snapshot.plannedSets))).tint(palette.semanticColor(.training))
                            } else if snapshot.personalRecordCount > 0 {
                                Label("\(snapshot.personalRecordCount) personal records", systemImage: "trophy.fill").font(.system(size: compact ? 9 : 11, weight: .semibold)).foregroundStyle(palette.semanticColor(.achievements))
                            }
                        }
                    }
                    Spacer(minLength: 0)
                    if !compact, let session = snapshot.session {
                        MuscleGroupGraphic(muscles: session.targetMuscles.map(\.rawValue), accent: palette.graphicColor(.training), secondaryMuscles: session.secondaryTargets(in: store.state.training.exercises).map(\.rawValue))
                            .frame(width: 86, height: 80).accessibilityHidden(true)
                    } else if snapshot.status == .rest, !compact {
                        Image(systemName: "moon.stars").font(.system(size: 34, weight: .light)).foregroundStyle(palette.semanticColor(.sleep)).padding(7)
                    }
                }.frame(maxHeight: .infinity, alignment: .topLeading)
                if snapshot.status == .completed, geometry.size.height > 195, let next = snapshot.next {
                    Text("Up next · \(next.name)").font(.system(size: 11)).foregroundStyle(palette.mutedColor).lineLimit(1)
                }
                HStack {
                    Button {
                        if snapshot.status == .rest { store.setTrainingIntention(.undecided) }
                        else if snapshot.status == .completed { showingSession = true }
                        else { openTraining() }
                    } label: {
                        Text(snapshot.status == .rest ? "Change Plan" : snapshot.status == .completed ? "View Session" : "Resume Workout")
                            .font(.system(size: compact ? 10 : 12, weight: .semibold)).padding(.horizontal, 11).padding(.vertical, 7)
                            .foregroundStyle(palette.onAccentColor).background(palette.accentColor, in: Capsule())
                    }.buttonStyle(.plain).accessibilityIdentifier("dynamic-workout-primary")
                    Spacer(minLength: 0)
                    if snapshot.status == .rest, !compact {
                        Button("View Workout", action: openTraining).font(.system(size: 11, weight: .semibold)).buttonStyle(.plain).foregroundStyle(palette.semanticColor(.training))
                    }
                }
            }.padding(compact ? 9 : 12).foregroundStyle(palette.textColor)
                .background(LogbookPanel(palette: palette)).clipShape(RoundedRectangle(cornerRadius: 22))
                .accessibilityElement(children: .contain).accessibilityIdentifier("home-widget-next")
                .accessibilityLabel("\(snapshot.status.rawValue) workout, \(snapshot.session?.templateName ?? snapshot.next?.name ?? "Rest day"), \(snapshot.completedSets) completed sets")
                .accessibilityValue(String(format: "%.2f|%.2f", geometry.size.width, geometry.size.height))
                .sheet(isPresented: $showingSession) {
                    if let session = snapshot.session {
                        NavigationStack {
                            WorkoutHistoryDetailScreen(sessionID: session.id)
                                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Done") { showingSession = false } } }
                        }
                    }
                }
        }
    }
    private func duration(_ seconds: Int) -> String {
        seconds >= 3600 ? String(format: "%d:%02d:%02d", seconds / 3600, seconds / 60 % 60, seconds % 60) : String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}
