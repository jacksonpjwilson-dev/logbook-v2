#if DEBUG
import SwiftUI

/// Real production screens, isolated synthetic repository; no mock chart data.
struct PhaseFiveReviewScreen: View {
    let page: String
    var body: some View {
        switch page {
        case "food": FoodScreen()
        case "training": TrainingScreen()
        case "sleep": SleepJournalScreen()
        case "weight": WeightJournalScreen()
        case "supplements": SupplementJournalScreen()
        case "hydration": HydrationJournalScreen()
        case "history": HistoryScreen()
        default: CheckInScreen()
        }
    }
}
#endif
