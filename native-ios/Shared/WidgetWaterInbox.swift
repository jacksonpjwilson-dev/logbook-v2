import Foundation

/// Widget actions are an append-only journal: extensions never overwrite the
/// app's state snapshot. The app merges stable IDs before acknowledging events.
enum WidgetWaterError: LocalizedError {
    case invalidAmount
    var errorDescription: String? { "Water amount must be between 1 and 10000 mL." }
}

struct WidgetWaterInbox {
    struct Pending {
        let url: URL
        let log: WaterLog
    }
    let directory: URL

    static func shared() throws -> WidgetWaterInbox {
        guard let root = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: SharedStateFile.appGroup) else {
            throw CocoaError(.fileWriteNoPermission)
        }
        return WidgetWaterInbox(directory: root.appendingPathComponent("WidgetWaterActions", isDirectory: true))
    }

    @discardableResult
    func enqueue(milliliters: Int, date: Date = .now) throws -> WaterLog {
        guard (1...10_000).contains(milliliters) else { throw WidgetWaterError.invalidAmount }
        let log = WaterLog(date: LocalDay.string(date), milliliters: milliliters, createdAt: date)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try JSONEncoder.logbook.encode(log).write(to: directory.appendingPathComponent("water-\(log.id.uuidString).json"), options: [.atomic, .completeFileProtectionUnlessOpen])
        return log
    }

    func pending() throws -> [Pending] {
        guard FileManager.default.fileExists(atPath: directory.path) else { return [] }
        return try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
            .filter { $0.lastPathComponent.hasPrefix("water-") && $0.pathExtension == "json" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
            .map { url in
                let log = try JSONDecoder.logbook.decode(WaterLog.self, from: Data(contentsOf: url))
                guard (1...10_000).contains(log.milliliters), log.deletedAt == nil,
                      url.lastPathComponent == "water-\(log.id.uuidString).json",
                      let date = LocalDay.formatter.date(from: log.date), LocalDay.string(date) == log.date else {
                    throw CocoaError(.fileReadCorruptFile)
                }
                return Pending(url: url, log: log)
            }
    }

    func acknowledge(_ item: Pending) throws {
        guard item.url.deletingLastPathComponent().standardizedFileURL == directory.standardizedFileURL else { throw CocoaError(.fileWriteNoPermission) }
        try FileManager.default.removeItem(at: item.url)
    }

    static func project(_ pending: [Pending], onto state: LogbookState) -> LogbookState {
        var result = state
        var known = Set(state.nutrition.water.map(\.id)) // Tombstones also prevent replay.
        result.nutrition.water += pending.map(\.log).filter { known.insert($0.id).inserted }
        return result
    }
}
