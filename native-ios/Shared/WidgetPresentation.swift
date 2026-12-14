import Foundation

enum TrackedCategory: String, CaseIterable, Identifiable {
    case workout, food, supplements, weight, sleep
    var id: String { rawValue }
    var title: String {
        switch self { case .workout: "Workout"; case .food: "Food"; case .supplements: "Supplements"; case .weight: "Weight"; case .sleep: "Sleep" }
    }
    var symbol: String {
        switch self { case .workout: "dumbbell.fill"; case .food: "fork.knife"; case .supplements: "pills.fill"; case .weight: "scalemass.fill"; case .sleep: "moon.fill" }
    }
}

extension LogbookState {
    func trackedCategories(on day: String) -> [TrackedCategory] {
        let activeSupplementIDs = Set(checkins.supplements.filter { $0.deletedAt == nil }.map(\.id))
        return TrackedCategory.allCases.filter { category in
            switch category {
            case .workout: return training.visibleCompletedSessions.contains { $0.localDate == day }
            case .food: return nutrition.logs.contains { $0.deletedAt == nil && $0.date == day }
            case .supplements: return checkins.doses.contains { $0.deletedAt == nil && $0.date == day && $0.taken && $0.explicitlyMarked && activeSupplementIDs.contains($0.supplementID) }
            case .weight: return checkins.weights.contains { $0.deletedAt == nil && $0.date == day && $0.kilograms.isFinite && $0.kilograms > 0 }
            case .sleep: return checkins.sleep.contains { $0.deletedAt == nil && $0.wakeDate == day && $0.durationMinutes > 0 }
            }
        }
    }
}

enum WeightChartScale {
    static func domain(values: [Double], unit: String) -> ClosedRange<Double> {
        let valid = values.filter { $0.isFinite && $0 > 0 }
        guard let low = valid.min(), let high = valid.max() else { return 0...1 }
        let minimumSpan = unit == "lb" ? 2.2046226218 : 1.0
        let span = max(high - low, minimumSpan)
        let middle = low + (high - low) / 2
        let padding = span * 0.7
        return max(0, middle - padding)...(middle + padding)
    }
}

struct WidgetNutritionSnapshot {
    let targets: NutritionTargets
    let totals: NutritionTargets
    let waterMilliliters: Int
    let waterGoal: Int?
    init(state: LogbookState, date: Date) {
        let day = LocalDay.string(date)
        targets = state.nutritionTargets(on: day)
        totals = state.nutritionTotals(on: day)
        waterMilliliters = state.nutrition.water.filter { $0.deletedAt == nil && $0.date == day }.reduce(0) { $0 + $1.milliliters }
        waterGoal = state.nutrition.waterGoalMilliliters
    }
    var caloriesRemaining: Double? { targets.calories.map { max(0, $0 - (totals.calories ?? 0)) } }
    func remaining(goal: Double?, eaten: Double?) -> Double? { goal.map { max(0, $0 - (eaten ?? 0)) } }
}
