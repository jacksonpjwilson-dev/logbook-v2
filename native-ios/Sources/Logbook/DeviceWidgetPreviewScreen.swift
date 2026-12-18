#if DEBUG
import SwiftUI
import WidgetKit

/// Uses the same content views as the extension; only the water action is
/// redirected to the synthetic test repository instead of the real App Group.
struct DeviceWidgetPreviewScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @State private var selected = 0
    private let families: [WidgetFamily] = [.systemSmall, .systemMedium, .systemLarge]
    private var previewDate: Date { store.state.nutrition.water.first?.createdAt ?? .now }
    var body: some View {
        GeometryReader { geometry in
        ScrollView {
            VStack(spacing: 16) {
                Text("Native widget layouts").font(.headline)
                Text("\(selected + 1) of 6").accessibilityIdentifier("device-widget-preview-index")
                let family = families[selected % 3]
                Group {
                    if selected < 3 {
                        NutritionDeviceWidgetContent(state: store.state, date: previewDate, family: family, previewWaterAction: { store.addWater(250, date: LocalDay.string(previewDate)) })
                    } else {
                        NextWorkoutDeviceWidgetContent(state: store.state, date: previewDate, family: family)
                    }
                }
                .frame(width: family == .systemSmall ? max(1, min(170, (geometry.size.width - 48) / 2)) : max(1, min(350, geometry.size.width - 32)), height: family == .systemLarge ? 365 : family == .systemSmall ? max(1, min(170, (geometry.size.width - 48) / 2)) : 170)
                .background(store.state.home.theme.palette.accented(for: selected < 3 ? .food : .training).surfaceColor, in: RoundedRectangle(cornerRadius: 22))
                Button("Next layout") { selected = (selected + 1) % 6 }.accessibilityIdentifier("device-widget-preview-next")
                Text("Preview only; this is not the SpringBoard widget gallery.").font(.footnote)
            }.padding()
        }
        }
    }
}
#endif
