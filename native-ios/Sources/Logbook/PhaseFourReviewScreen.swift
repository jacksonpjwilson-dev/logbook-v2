#if DEBUG
import SwiftUI

struct PhaseFourReviewScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @State private var index = 0
    @State private var privacy = false
    private var theme: LogbookTheme { LogbookTheme.selectable[index] }
    private var dates: [Date?] {
        let c = Calendar.current
        let start = c.date(from: c.dateComponents([.year, .month], from: .now))!
        let offset = (c.component(.weekday, from: start) - c.firstWeekday + 7) % 7
        return Array(repeating: nil, count: offset) + c.range(of: .day, in: .month, for: start)!.map { c.date(byAdding: .day, value: $0-1, to: start) }
    }
    @ViewBuilder var body: some View {
        if ProcessInfo.processInfo.arguments.contains("--qa-individual-checkins") { IndividualCheckInReviewScreen() }
        else { calendarReview }
    }
    private var calendarReview: some View {
        VStack(spacing: 12) {
            Text("\(index+1) / \(LogbookTheme.selectable.count): \(theme.rawValue)").accessibilityIdentifier("phase4-theme-index")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 3), count: 7), spacing: 3) {
                ForEach(Array(dates.enumerated()), id: \.offset) { _, date in
                    if let date {
                        let status = DayTracking(state: store.state, date: date)
                        TrackingCalendarCell(date: date, status: status, palette: theme.palette, height: 44)
                    } else { Color.clear.frame(height: 44) }
                }
            }
            .padding(8).background(theme.palette.surfaceColor.opacity(theme.palette.cardOpacity), in: RoundedRectangle(cornerRadius: 14))
            DailyCheckInWidgetView(snapshot: .make(state: store.state), date: .now)
                .frame(width: 170, height: 76)
                .padding(8).background(theme.palette.surfaceColor, in: RoundedRectangle(cornerRadius: 12))
                .redacted(reason: privacy ? .privacy : [])
            Toggle("Privacy preview", isOn: $privacy).accessibilityIdentifier("phase4-privacy-toggle")
            Button("Next theme") { index = (index+1) % LogbookTheme.selectable.count }.accessibilityIdentifier("phase4-next-theme")
            Text("Shared component review; native Lock Screen gallery and rendering require separate verification.").font(.caption2)
            Spacer(minLength: 0)
        }.padding(16).foregroundStyle(theme.palette.textColor)
            .background(ThemeBackdrop(theme: theme))
    }
}
struct IndividualCheckInReviewScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @State private var privacy = false
    private var snapshot: DailyCheckInSnapshot {
        var state = store.state
        if ProcessInfo.processInfo.arguments.contains("--qa-checkins-pounds") { state.home.preferredWeightUnit = "lb" }
        if ProcessInfo.processInfo.arguments.contains("--qa-individual-yesterday") {
            let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date.now)!
            state.checkins.weights = [WeightLog(date: LocalDay.string(yesterday), kilograms: 82)]
            state.checkins.sleep = [SleepLog(wakeDate: LocalDay.string(yesterday), bedtime: yesterday.addingTimeInterval(-8*3600), wakeTime: yesterday)]
        }
        return .make(state: state)
    }
    var body: some View {
        VStack(spacing: 24) {
            Text("Four small Lock Screen widgets").font(.headline)
            HStack(spacing: 10) {
                ForEach(LockScreenCheckInMetric.allCases) { metric in
                    IndividualCheckInWidgetView(metric: metric, snapshot: snapshot, date: .now)
                        .frame(width: 64, height: 64)
                        .background(Color.primary.opacity(0.08), in: Circle())
                        .redacted(reason: privacy ? .privacy : [])
                }
            }
            Toggle("Privacy", isOn: $privacy).accessibilityIdentifier("individual-checkins-private")
            Text("Read-only shared-view preview; each circle is a separate native widget.").font(.caption)
        }.padding(20)
    }
}
#endif
