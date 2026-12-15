import Foundation

/// Derived from existing records; never persists a second set of tracking data.
struct DayTracking {
    static let indicatorNames = ["Food", "Supplements", "Weight", "Sleep"]
    let workoutCount: Int
    let food: Bool
    let dueCount: Int
    let takenCount: Int
    let sleepMinutes: Int?
    let weightKilograms: Double?
    let isFuture: Bool
    var supplementsComplete: Bool { dueCount > 0 && takenCount == dueCount }
    var indicators: [Bool] { [food, supplementsComplete, weightKilograms != nil, sleepMinutes != nil] }
    var accessibilityDescription: String {
        if isFuture { return "Future date, no completion expected" }
        let statuses = [food ? "tracked" : "not tracked", dueCount == 0 ? "not scheduled" : supplementsComplete ? "complete" : "\(takenCount) of \(dueCount) taken", weightKilograms != nil ? "tracked" : "not tracked", sleepMinutes != nil ? "tracked" : "not tracked"]
        return "\(workoutCount) completed workouts, " + zip(Self.indicatorNames, statuses).map { "\($0): \($1)" }.joined(separator: ", ")
    }
    static func key(_ date: Date, calendar: Calendar = .current) -> String {
        let format = DateFormatter(); format.locale = Locale(identifier: "en_US_POSIX"); format.calendar = Calendar(identifier: .gregorian)
        format.timeZone = calendar.timeZone; format.dateFormat = "yyyy-MM-dd"; return format.string(from: date)
    }
    init(state: LogbookState, date: Date, now: Date = .now, calendar: Calendar = .current) {
        let key = Self.key(date, calendar: calendar)
        isFuture = calendar.startOfDay(for: date) > calendar.startOfDay(for: now)
        let due = state.checkins.supplements.filter { $0.deletedAt == nil && ($0.schedule.lowercased() == "daily" || $0.weekdays.contains(calendar.component(.weekday, from: date))) }
        let dueIDs = Set(due.map(\.id))
        dueCount = dueIDs.count
        takenCount = isFuture ? 0 : Set(state.checkins.doses.filter { $0.deletedAt == nil && $0.date == key && $0.taken && $0.explicitlyMarked && dueIDs.contains($0.supplementID) }.map(\.supplementID)).count
        food = !isFuture && state.nutrition.logs.contains { $0.deletedAt == nil && $0.date == key }
        workoutCount = isFuture ? 0 : state.training.visibleCompletedSessions.filter { $0.localDate == key && $0.finishedAt != nil }.count
        let sleep = state.checkins.sleep.filter { $0.deletedAt == nil && !$0.isNap && $0.wakeDate == key && $0.durationMinutes > 0 }.max { $0.wakeTime < $1.wakeTime }
        sleepMinutes = isFuture ? nil : sleep?.durationMinutes
        weightKilograms = isFuture ? nil : state.checkins.weights.last { $0.deletedAt == nil && $0.date == key && $0.kilograms.isFinite && $0.kilograms > 0 }?.kilograms
    }
}

/// Only the fields needed by Daily Check-In cross the widget boundary.
struct DailyCheckInSnapshot: Codable {
    struct Day: Codable {
        var key: String
        var available = true
        var sleepMinutes: Int?
        var weight: Double?
        var unit: String
        var due: Int
        var taken: Int
    }
    var timeZoneIdentifier: String
    var nextWorkout: String?
    var days: [Day]
    static let fileName = "daily-check-in-widget-v1.json"
    static func make(state: LogbookState, now: Date = .now, calendar: Calendar = .current) -> Self {
        let days = (0...1).compactMap { offset -> Day? in
            guard let date = calendar.date(byAdding: .day, value: offset, to: now) else { return nil }
            // Evaluate tomorrow's records at tomorrow, without carrying today's completion.
            let status = DayTracking(state: state, date: date, now: date, calendar: calendar)
            let unit = state.home.preferredWeightUnit
            return Day(key: DayTracking.key(date, calendar: calendar), sleepMinutes: status.sleepMinutes, weight: status.weightKilograms.map { unit == "lb" ? $0 * 2.2046226218 : $0 }, unit: unit, due: status.dueCount, taken: status.takenCount)
        }
        return Self(timeZoneIdentifier: calendar.timeZone.identifier, nextWorkout: state.training.scheduledTemplate?.name, days: days)
    }
    func day(at date: Date, calendar: Calendar = .current) -> Day {
        guard timeZoneIdentifier == calendar.timeZone.identifier, let match = days.first(where: { $0.key == DayTracking.key(date, calendar: calendar) }) else {
            return Day(key: DayTracking.key(date, calendar: calendar), available: false, unit: days.first?.unit ?? "kg", due: 0, taken: 0)
        }
        return match
    }
    static func save(_ snapshot: Self, directory: URL) throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try JSONEncoder.logbook.encode(snapshot).write(to: directory.appendingPathComponent(fileName), options: [.atomic, .completeFileProtectionUnlessOpen])
    }
    static func load(directory: URL) throws -> Self {
        try JSONDecoder.logbook.decode(Self.self, from: Data(contentsOf: directory.appendingPathComponent(fileName)))
    }
}
