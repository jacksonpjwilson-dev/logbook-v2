import Foundation

enum SharedStateFile {
    static let appGroup = "group.com.example.logbook"
    static let fileName = "logbook-state-v1.json"

    static func containerURL(fileManager: FileManager = .default) -> URL {
        if let shared = fileManager.containerURL(forSecurityApplicationGroupIdentifier: appGroup) {
            return shared
        }
        let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("Logbook", isDirectory: true)
    }

    static func fileURL(fileManager: FileManager = .default) -> URL {
        containerURL(fileManager: fileManager).appendingPathComponent(fileName)
    }

    static func load(fileManager: FileManager = .default) throws -> LogbookState {
        try LogbookRepository(url: fileURL(fileManager: fileManager), fileManager: fileManager).load()
    }

    static func save(_ state: LogbookState, fileManager: FileManager = .default) throws {
        try LogbookRepository(url: fileURL(fileManager: fileManager), fileManager: fileManager).save(state)
    }
}

struct LogbookRepository {
    let url: URL
    private let fileManager: FileManager

    init(url: URL, fileManager: FileManager = .default) {
        self.url = url
        self.fileManager = fileManager
    }

    static var shared: LogbookRepository { LogbookRepository(url: SharedStateFile.fileURL()) }

    func load() throws -> LogbookState {
        guard fileManager.fileExists(atPath: url.path) else { return .empty }
        let data = try Data(contentsOf: url)
        let state = try JSONDecoder.logbook.decode(LogbookState.self, from: data)
        guard state.schemaVersion == 1 else { throw StoreFileError.unsupportedSchema(state.schemaVersion) }
        return state
    }

    func latestSupplementRepairBackup() -> URL? {
        let directory = url.deletingLastPathComponent().appendingPathComponent("ImportSafetyBackups", isDirectory: true)
        guard let files = try? fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: [.creationDateKey, .isRegularFileKey]) else { return nil }
        return files.filter { $0.lastPathComponent.hasPrefix("Before-Supplement-Repair-") && $0.pathExtension == "json" && (try? $0.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile) == true }
            .max { ((try? $0.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? .distantPast) < ((try? $1.resourceValues(forKeys: [.creationDateKey]).creationDate) ?? .distantPast) }
    }

    func makeSafetyBackup() throws -> URL {
        let data = try Data(contentsOf: url)
        let directory = url.deletingLastPathComponent().appendingPathComponent("ImportSafetyBackups", isDirectory: true)
        try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        let backup = directory.appendingPathComponent("Before-Supplement-Repair-\(UUID().uuidString).json")
        try data.write(to: backup, options: [.atomic, .completeFileProtectionUnlessOpen])
        guard try Data(contentsOf: backup) == data else {
            throw CocoaError(.fileWriteUnknown)
        }
        return backup
    }

    func save(_ state: LogbookState) throws {
        try fileManager.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let data = try JSONEncoder.logbook.encode(state)
        try data.write(to: url, options: [.atomic, .completeFileProtectionUnlessOpen])
    }
}

enum StoreFileError: LocalizedError {
    case unsupportedSchema(Int)

    var errorDescription: String? {
        switch self {
        case .unsupportedSchema(let version): "This Logbook data file uses schema version \(version), which this build cannot safely edit. Export a backup and update the app before continuing."
        }
    }
}

extension JSONEncoder {
    static var logbook: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .custom { date, encoder in
            let formatter = ISO8601DateFormatter()
            formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            var container = encoder.singleValueContainer()
            try container.encode(formatter.string(from: date))
        }
        encoder.outputFormatting = [.sortedKeys]
        return encoder
    }
}

extension JSONDecoder {
    static var logbook: JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let value = try container.decode(String.self)
            let fractionalFormatter = ISO8601DateFormatter()
            fractionalFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = fractionalFormatter.date(from: value) { return date }
            // Keep reading files written by earlier builds with whole-second ISO-8601 dates.
            let legacyFormatter = ISO8601DateFormatter()
            legacyFormatter.formatOptions = [.withInternetDateTime]
            if let date = legacyFormatter.date(from: value) { return date }
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Expected an ISO-8601 date with or without fractional seconds."
            )
        }
        return decoder
    }
}
