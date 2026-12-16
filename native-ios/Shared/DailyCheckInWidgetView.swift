import SwiftUI
import WidgetKit

struct DailyCheckInWidgetView: View {
    let snapshot: DailyCheckInSnapshot
    let date: Date
    @Environment(\.widgetRenderingMode) private var renderingMode
    @Environment(\.redactionReasons) private var redactions
    private var day: DailyCheckInSnapshot.Day { snapshot.day(at: date) }
    var body: some View {
        Group {
            if redactions.contains(.privacy) {
                Label("Daily Check-In", systemImage: "lock.fill").font(.caption).unredacted()
            } else { content }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .privacySensitive()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("native-daily-check-in")
        .accessibilityValue(redactions.contains(.privacy) ? "Private" : "Visible")
    }
    private var content: some View {
        VStack(spacing: 4) {
            HStack(alignment: .top, spacing: 3) {
                metric("Sleep", symbol: "moon", value: day.sleepMinutes.map { "\($0 / 60)h \($0 % 60)m" } ?? "—", complete: day.sleepMinutes != nil)
                metric("Weight", symbol: "scalemass", value: day.weight.map { "\($0.formatted(.number.precision(.fractionLength(1)))) \(day.unit)" } ?? "—", complete: day.weight != nil)
                metric("Supplements", symbol: "pills", value: !day.available ? "—" : day.due == 0 ? "None due" : day.taken == day.due ? "Taken" : day.taken == 0 ? "Pending" : "\(day.taken)/\(day.due)", complete: day.due > 0 && day.taken == day.due)
            }
            Divider()
            Label(snapshot.nextWorkout.map { "\(day.trainingIntention == .rest ? "Rest · Next" : day.trainingIntention == .training ? "Planned" : "Next"): \($0)" } ?? "No workout planned", systemImage: "dumbbell.fill")
                .font(.system(size: 12, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.65)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    private func metric(_ title: String, symbol: String, value: String, complete: Bool) -> some View {
        VStack(spacing: 2) {
            HStack(spacing: 2) {
                Image(systemName: complete ? symbol + ".fill" : symbol)
                if complete { Image(systemName: "checkmark").font(.system(size: 8, weight: .bold)) }
            }.font(.system(size: 16))
            Text(value).font(.system(size: 12, weight: complete ? .semibold : .regular)).lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .foregroundStyle(renderingMode == .fullColor ? (complete ? Color.green : Color.gray) : Color.primary)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title): \(value), \(complete ? "complete" : "incomplete")")
    }
}
