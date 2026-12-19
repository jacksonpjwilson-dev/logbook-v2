import ActivityKit
import SwiftUI
import WidgetKit

private struct LogbookEntry: TimelineEntry {
    var date: Date
    var state: LogbookState
}

private struct LogbookProvider: TimelineProvider {
    func placeholder(in context: Context) -> LogbookEntry { LogbookEntry(date: .now, state: .empty) }

    func getSnapshot(in context: Context, completion: @escaping (LogbookEntry) -> Void) {
        completion(LogbookEntry(date: .now, state: loadState()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LogbookEntry>) -> Void) {
        let now = Date.now
        let state = loadState()
        var entries = [LogbookEntry(date: now, state: state)]
        if let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: now)) {
            entries.append(LogbookEntry(date: tomorrow, state: state))
        }
        completion(Timeline(entries: entries, policy: .after(now.addingTimeInterval(15 * 60))))
    }

    private func loadState() -> LogbookState {
        let state = (try? SharedStateFile.load()) ?? .empty
        guard let inbox = try? WidgetWaterInbox.shared(), let pending = try? inbox.pending() else { return state }
        return WidgetWaterInbox.project(pending, onto: state)
    }
}

private struct NutritionWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: LogbookEntry
    private var snapshot: WidgetNutritionSnapshot { WidgetNutritionSnapshot(state: entry.state, date: entry.date) }
    var body: some View {
        Group {
            switch family {
            case .accessoryInline:
                Label(snapshot.caloriesRemaining.map { "\(Int($0)) kcal left" } ?? "Set nutrition goal", systemImage: "flame.fill")
            case .accessoryCircular:
                Gauge(value: progress) { Image(systemName: "flame.fill") } currentValueLabel: {
                    Text(snapshot.caloriesRemaining.map { String(Int($0)) } ?? "—").font(.caption2)
                }.gaugeStyle(.accessoryCircularCapacity)
            case .accessoryRectangular:
                VStack(alignment: .leading, spacing: 3) {
                    Text(snapshot.caloriesRemaining.map { "\(Int($0)) kcal left" } ?? "Set calorie goal").font(.headline)
                    Text("P \(snapshot.remaining(goal: snapshot.targets.protein, eaten: snapshot.totals.protein).map { String(Int($0)) } ?? "—") g left · \(snapshot.waterMilliliters) mL").font(.caption2)
                }
            default:
                NutritionDeviceWidgetContent(state: entry.state, date: entry.date, family: family)
            }
        }
        .containerBackground(for: .widget) { entry.state.home.theme.palette.accented(for: .food).surfaceColor }
        .widgetURL(URL(string: "logbook://food"))
    }
    private var progress: Double {
        guard let goal = snapshot.targets.calories, goal > 0 else { return 0 }
        return min(1, max(0, (snapshot.totals.calories ?? 0) / goal))
    }
}

private struct TrainingWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: LogbookEntry
    private var title: String { entry.state.training.activeSession?.templateName ?? entry.state.training.scheduledTemplate?.name ?? "No workout planned" }
    var body: some View {
        Group {
            switch family {
            case .accessoryInline: Label(title, systemImage: "dumbbell.fill")
            case .accessoryCircular:
                VStack(spacing: 2) { Image(systemName: "dumbbell.fill"); Text("Next").font(.caption2) }
            case .accessoryRectangular:
                VStack(alignment: .leading, spacing: 3) { Label("Next workout", systemImage: "dumbbell.fill").font(.caption); Text(title).font(.headline).lineLimit(2) }
            default: NextWorkoutDeviceWidgetContent(state: entry.state, date: entry.date, family: family)
            }
        }
        .containerBackground(for: .widget) { entry.state.home.theme.palette.accented(for: .training).surfaceColor }
        .widgetURL(URL(string: "logbook://training"))
    }
}

struct LogbookNutritionWidget: Widget {
    let kind = "LogbookNutritionWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LogbookProvider()) { entry in NutritionWidgetView(entry: entry) }
            .configurationDisplayName("Calories & Macros")
            .description("Calories and macros remaining, with a quick 250 mL water button.")
            .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryCircular, .accessoryRectangular, .accessoryInline])
            .contentMarginsDisabled()
    }
}

struct LogbookTrainingWidget: Widget {
    let kind = "LogbookTrainingWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: LogbookProvider()) { entry in TrainingWidgetView(entry: entry) }
            .configurationDisplayName("Next Workout")
            .description("Your next planned workout, exercises and sets, or your active session.")
            .supportedFamilies([.systemSmall, .systemMedium, .systemLarge, .accessoryCircular, .accessoryRectangular, .accessoryInline])
            .contentMarginsDisabled()
    }
}

private struct DailyCheckInEntry: TimelineEntry {
    let date: Date
    let snapshot: DailyCheckInSnapshot
}

private struct DailyCheckInProvider: TimelineProvider {
    private func load() -> DailyCheckInSnapshot {
        // No full state, food logs, IDs or historical record collections are read.
        (try? DailyCheckInSnapshot.load(directory: SharedStateFile.containerURL())) ?? DailyCheckInSnapshot(timeZoneIdentifier: TimeZone.current.identifier, days: [])
    }
    func placeholder(in context: Context) -> DailyCheckInEntry { DailyCheckInEntry(date: .now, snapshot: DailyCheckInSnapshot(timeZoneIdentifier: TimeZone.current.identifier, days: [])) }
    func getSnapshot(in context: Context, completion: @escaping (DailyCheckInEntry) -> Void) { completion(DailyCheckInEntry(date: .now, snapshot: load())) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<DailyCheckInEntry>) -> Void) {
        let now = Date.now, snapshot = load()
        var entries = [DailyCheckInEntry(date: now, snapshot: snapshot)]
        if let midnight = Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.startOfDay(for: now)) { entries.append(DailyCheckInEntry(date: midnight, snapshot: snapshot)) }
        completion(Timeline(entries: entries, policy: .after(now.addingTimeInterval(15 * 60))))
    }
}

struct LogbookDailyCheckInWidget: Widget {
    let kind = "LogbookDailyCheckInWidget"
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: DailyCheckInProvider()) { entry in
            DailyCheckInWidgetView(snapshot: entry.snapshot, date: entry.date)
                .containerBackground(.clear, for: .widget)
                .widgetURL(URL(string: "logbook://checkins"))
        }
        .contentMarginsDisabled()
        .configurationDisplayName("Daily Check-In")
        .description("Today's sleep, weight and supplement routine, plus your next workout.")
        .supportedFamilies([.accessoryRectangular])
    }
}

private func individualCheckInConfiguration(_ metric: LockScreenCheckInMetric) -> some WidgetConfiguration {
    StaticConfiguration(kind: metric.widgetKind, provider: DailyCheckInProvider()) { entry in
        IndividualCheckInWidgetView(metric: metric, snapshot: entry.snapshot, date: entry.date)
            .containerBackground(.clear, for: .widget)
            .widgetURL(metric.deepLink)
    }
    .configurationDisplayName(Text(metric.title))
    .description(Text(metric == .workout ? "The next workout in your current training cycle." : "Today's recorded " + metric.rawValue + "."))
    .supportedFamilies([.accessoryCircular])
    .contentMarginsDisabled()
}
struct LogbookSleepCheckInWidget: Widget {
    var body: some WidgetConfiguration { individualCheckInConfiguration(.sleep) }
}
struct LogbookWeightCheckInWidget: Widget {
    var body: some WidgetConfiguration { individualCheckInConfiguration(.weight) }
}
struct LogbookSupplementCheckInWidget: Widget {
    var body: some WidgetConfiguration { individualCheckInConfiguration(.supplements) }
}
struct LogbookNextWorkoutCheckInWidget: Widget {
    var body: some WidgetConfiguration { individualCheckInConfiguration(.workout) }
}

@main
struct LogbookWidgetsBundle: WidgetBundle {
    var body: some Widget {
        LogbookSleepCheckInWidget()
        LogbookWeightCheckInWidget()
        LogbookSupplementCheckInWidget()
        LogbookNextWorkoutCheckInWidget()
        LogbookDailyCheckInWidget()
        LogbookNutritionWidget()
        LogbookTrainingWidget()
        WorkoutLiveActivityWidget()
    }
}

struct WorkoutLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: WorkoutActivityAttributes.self) { context in
            LiveWorkoutLockScreen(context: context)
                .widgetURL(URL(string: "logbook://training"))
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) { Label("Workout", systemImage: "dumbbell.fill") }
                DynamicIslandExpandedRegion(.trailing) { Text("\(context.state.completedSets)/\(context.state.plannedSets) sets").font(.caption.bold()) }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack { Text(context.attributes.workoutName).lineLimit(1); Spacer(); workoutElapsed(context.state) }
                }
            } compactLeading: {
                Image(systemName: "dumbbell.fill")
            } compactTrailing: {
                if context.state.restEndsAt != nil || context.state.pausedRestSeconds != nil {
                    workoutElapsed(context.state).frame(width: 58)
                } else { Text("\(context.state.completedSets)/\(context.state.plannedSets)").font(.caption2.monospacedDigit()) }
            } minimal: {
                Image(systemName: "dumbbell.fill")
            }
            .widgetURL(URL(string: "logbook://training"))
            .keylineTint(Color.cyan)
        }
    }
}

private struct LiveWorkoutLockScreen: View {
    let context: ActivityViewContext<WorkoutActivityAttributes>
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "dumbbell.fill").font(.title2).foregroundStyle(.cyan)
            VStack(alignment: .leading, spacing: 4) {
                Text(context.attributes.workoutName).font(.headline).lineLimit(1).privacySensitive()
                if let exercise = context.state.currentExerciseName { Text(exercise).font(.caption).lineLimit(1).privacySensitive() }
                workoutElapsed(context.state).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(context.state.completedSets)/\(context.state.plannedSets)").font(.title3.bold().monospacedDigit())
                Text("sets").font(.caption2).foregroundStyle(.secondary)
            }
        }
        .padding()
        .activityBackgroundTint(Color(red: 0.08, green: 0.15, blue: 0.22))
        .activitySystemActionForegroundColor(.white)
    }
}

private func workoutElapsed(_ state: WorkoutActivityAttributes.ContentState) -> some View {
    Group {
        if state.isCompleted == true { Text("Workout saved") }
        else if let seconds = state.pausedRestSeconds { Text("Rest paused · \(seconds)s") }
        else if let end = state.restEndsAt, end > state.lastUpdated {
            Label { Text(timerInterval: state.lastUpdated...end, countsDown: true).monospacedDigit() } icon: { Image(systemName: "timer") }
        }
        else if state.isPaused { Text("Paused · \((state.elapsedSeconds ?? 0) / 60) min") }
        else { Text(timerInterval: state.activeClockStart...Date.distantFuture, countsDown: false).monospacedDigit() }
    }
    .font(.caption.monospacedDigit())
}
