import SwiftUI
import WidgetKit

struct IndividualCheckInWidgetView: View {
    let metric: LockScreenCheckInMetric
    let snapshot: DailyCheckInSnapshot
    let date: Date
    @Environment(\.widgetRenderingMode) private var mode
    @Environment(\.redactionReasons) private var redactions
    private var value: LockScreenMetricPresentation { metric.presentation(snapshot: snapshot, date: date) }
    var body: some View {
        Group {
            if redactions.contains(.privacy) { Image(systemName: "lock.fill").unredacted() }
            else {
                VStack(spacing: 2) {
                    HStack(spacing: 2) {
                        Image(systemName: value.complete ? metric.symbol + ".fill" : metric.symbol)
                            .font(.system(size: 14, weight: .semibold))
                        if value.complete { Image(systemName: "checkmark").font(.system(size: 7, weight: .bold)) }
                    }
                    Text(value.value)
                        .font(.system(size: metric == .workout ? 10 : 16, weight: .semibold, design: .rounded))
                        .multilineTextAlignment(.center).lineLimit(metric == .workout ? 3 : 1).minimumScaleFactor(0.65)
                    Text(value.detail).font(.system(size: 8, weight: .medium)).lineLimit(1)
                }
                .foregroundStyle(mode == .fullColor && value.complete ? Color.green : Color.primary)
                .padding(2)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .privacySensitive()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(redactions.contains(.privacy) ? "\(metric.title), private" : "\(metric.title): \(value.value) \(value.detail)\(metric == .workout || value.detail == "None due" ? "" : value.complete ? ", complete" : ", incomplete")")
        .accessibilityIdentifier("lock-checkin-" + metric.rawValue)
        .accessibilityValue(redactions.contains(.privacy) ? "Private" : "Visible")
    }
}
