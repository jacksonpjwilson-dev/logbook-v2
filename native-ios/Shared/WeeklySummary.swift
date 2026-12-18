import Foundation

/// Local-calendar summary of real records, without filling missing observations.
struct WeeklySummary {
    static let empty = WeeklySummary(state: .empty)
    let workouts: Int
    let foodDays: Int
    let recordedNights: Int
    let averageSleepMinutes: Int?
    let weighInDays: Int
    let weightChangeKilograms: Double?

    init(state: LogbookState, now: Date = .now, calendar: Calendar = .current) {
        let today = calendar.startOfDay(for: now)
        let start = calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        let elapsed = max(0, min(6, calendar.dateComponents([.day], from: start, to: today).day ?? 0))
        let days = (0...elapsed).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
            .map { DayTracking(state: state, date: $0, now: now, calendar: calendar) }
        workouts = days.reduce(0) { $0 + $1.workoutCount }
        foodDays = days.filter(\.food).count
        let nights = days.compactMap(\.sleepMinutes)
        recordedNights = nights.count
        averageSleepMinutes = nights.isEmpty ? nil : Int((Double(nights.reduce(0, +)) / Double(nights.count)).rounded())
        let weights = days.compactMap(\.weightKilograms)
        weighInDays = weights.count
        weightChangeKilograms = weights.count >= 2 ? weights.last! - weights.first! : nil
    }
}

extension HomeState {
    /// Introduce once, only into the former full-width row if still vacant.
    /// Never overwrite a customization, restore a heatmap, or re-add after removal.
    @discardableResult
    mutating func introduceWeeklySummary() -> Bool {
        guard weeklySummaryIntroduced != true else { return false }
        weeklySummaryIntroduced = true
        for index in pages.indices {
            let widgets = pages[index].widgets
            guard widgets.contains(where: { $0.kind == .graph }),
                  widgets.contains(where: { $0.kind == .personalRecords }),
                  widgets.contains(where: { $0.kind == .mealTiming && $0.variant == "Nutrition Adherence" }),
                  !widgets.contains(where: { $0.kind == .weeklySummary }),
                  !widgets.contains(where: { $0.row <= 2 && $0.row + $0.size.rows > 2 }) else { continue }
            pages[index].widgets.append(HomeWidget(kind: .weeklySummary, size: .medium, row: 2, column: 0))
        }
        return true
    }
}
