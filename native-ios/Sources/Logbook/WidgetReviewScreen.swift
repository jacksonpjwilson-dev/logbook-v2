#if DEBUG
import SwiftUI

/// Read-only synthetic QA surface. Available only with both explicit test flags.
struct WidgetReviewScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @State private var index = 0
    private static let samples = WidgetKind.allCases.map { HomeWidget(kind: $0, size: .small, row: 0, column: 0) }
        + HomeState.defaultPages.flatMap(\.widgets).filter { $0.variant != nil }
    init() {
        let calendar = Self.samples.firstIndex { $0.kind == .calendarHeatmap && $0.variant == "Workout Calendar" }
        let medium = WidgetSize.allCases.firstIndex(of: .medium)
        let requested = ProcessInfo.processInfo.arguments.contains("--qa-calendar-review")
        _index = State(initialValue: requested ? (calendar ?? 0) * WidgetSize.allCases.count + (medium ?? 0) : 0)
    }
    private var total: Int { Self.samples.count * WidgetSize.allCases.count }
    private var size: WidgetSize { WidgetSize.allCases[index % WidgetSize.allCases.count] }
    private var sample: HomeWidget {
        var value = Self.samples[index / WidgetSize.allCases.count]; value.size = size; return value
    }
    private var label: String { "\(sample.kind.rawValue)-\(sample.variant ?? "standard")-\(size.rawValue)" }
    var body: some View {
        GeometryReader { geometry in
            let fullWidth = max(120, geometry.size.width - 28)
            let cellHeight = max(90, min(170, (geometry.size.height - 150) / 4))
            let width = size == .small ? (fullWidth - 9) / 2 : fullWidth
            let height = size == .large ? cellHeight * 2 + 9 : cellHeight
            VStack(spacing: 12) {
                Text(label).font(.caption).lineLimit(2).accessibilityIdentifier("qa-widget-label")
                Text("\(index + 1) / \(total)").font(.caption.monospacedDigit()).accessibilityIdentifier("qa-widget-position")
                SharedHomeWidgetView(widget: sample, width: width, height: height, editing: false)
                    .frame(width: width, height: height)
                    .disabled(true)
                    .allowsHitTesting(false)
                    .accessibilityElement(children: .contain).accessibilityIdentifier("qa-widget-renderer")
                Spacer(minLength: 0)
                HStack {
                    Button { index = max(0, index - 1) } label: {
                        Text("Previous").frame(minHeight: 44).contentShape(Rectangle())
                    }.disabled(index == 0)
                    Spacer()
                    Button { index = min(total - 1, index + 1) } label: {
                        Text("Next preview").frame(minHeight: 44).contentShape(Rectangle())
                    }
                        .disabled(index == total - 1).accessibilityIdentifier("qa-widget-next")
                }.buttonStyle(.bordered).padding(.bottom, 8)
            }.padding(14).frame(maxWidth: .infinity, maxHeight: .infinity)
        }.background(ThemeBackdrop(theme: store.state.home.theme))
            .foregroundStyle(store.state.home.theme.palette.textColor)
            .navigationTitle("Widget QA").navigationBarTitleDisplayMode(.inline)
    }
}
#endif
