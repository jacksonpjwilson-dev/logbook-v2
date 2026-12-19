import ActivityKit
import Foundation

struct WorkoutActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var completedSets: Int
        var plannedSets: Int
        var activeClockStart: Date
        var isPaused: Bool
        var lastUpdated: Date
        var currentExerciseName: String? = nil
        var restEndsAt: Date? = nil
        var pausedRestSeconds: Int? = nil
        var elapsedSeconds: Int? = nil
        var isCompleted: Bool? = nil
    }

    var workoutID: String
    var workoutName: String
}
