#if DEBUG
import SwiftUI

/// Read-only synthetic review surface; it never changes a saved workout.
struct AnatomyReviewScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @State private var index = 0
    private let titles = ["Back and Hamstrings", "Chest and Shoulders", "Back and Biceps", "Shoulders and Triceps", "Quads and Hamstrings", "Arms and Calves", "Custom workout"]
    var body: some View {
        let targets = MuscleRegion.targets(name: titles[index], exerciseMuscles: [])
        VStack(spacing: 16) {
            Text(titles[index]).font(.title2.bold()).accessibilityIdentifier("anatomy-review-title")
            MuscleGroupGraphic(muscles: targets.map(\.rawValue), accent: LogbookArea.training.accent(store.state.home.theme.palette))
                .frame(maxHeight: 440)
            Text(targets.isEmpty ? "No targets configured" : targets.map(\.title).sorted().joined(separator: " · "))
                .accessibilityIdentifier("anatomy-review-targets")
            Button("Next map") { index = (index + 1) % titles.count }
                .buttonStyle(.borderedProminent).foregroundStyle(LogbookArea.training.onAccent(store.state.home.theme.palette)).accessibilityIdentifier("anatomy-review-next")
        }.padding(20).background(LogbookPanel(palette: store.state.home.theme.palette))
        .logbookPageStyle(.training).navigationTitle("Anatomy review")
    }
}
#endif
