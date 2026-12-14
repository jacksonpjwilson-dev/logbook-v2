import SwiftUI
import UniformTypeIdentifiers

struct BackupImportScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @State private var chooseFile = false
    @State private var data: Data?
    @State private var weightUnit = ""
    @State private var basis = ""
    @State private var useIncoming = false
    @State private var preview: BackupImportPreview?
    @State private var error: String?
    @State private var confirm = false
    @State private var safetyURL: URL?
    @State private var archiveURL: URL?
    @State private var imported = false

    var body: some View {
        Form {
            Section("Original web-app backup") {
                Text("Choose your original JSON export from Files. Previewing changes nothing. Import merges records with your current data; it never clears your app.")
                #if DEBUG
                if ProcessInfo.processInfo.arguments.contains("--ui-testing") && ProcessInfo.processInfo.arguments.contains("--qa-import-review") {
                    Button("Load synthetic import fixture") {
                        data = Data(Self.syntheticFixture.utf8); weightUnit = "kg"; basis = "perUnit"
                    }.accessibilityIdentifier("import-load-synthetic")
                }
                #endif
                Button("Choose JSON file…") { chooseFile = true }
                if data != nil { Label("File loaded", systemImage: "doc") }
                Picker("Old weight unit", selection: $weightUnit) {
                    Text("Select…").tag(""); Text("Kilograms").tag("kg"); Text("Pounds").tag("lb")
                }
                Picker("Food nutrient values", selection: $basis) {
                    Text("Select…").tag("")
                    Text("Per 1 g/mL").tag("perUnit")
                    Text("Per 100 g/mL").tag("per100")
                    Text("Per declared serving").tag("serving")
                }
                Text("The export does not declare these units. Choose Per 1 g/mL if the stored nutrients describe one gram or millilitre. Choose Per 100 g/mL if they describe 100. Each foods always use nutrients per item. Workout weights use the selected weight unit.")
                    .font(.footnote).foregroundStyle(.secondary)
                Toggle("Use incoming values for conflicting imported records", isOn: $useIncoming)
                Text("Off preserves existing values. On replaces conflicting records with the same imported identity. Deleted records remain deleted. Records without a matching identity are kept separately.")
                    .font(.footnote).foregroundStyle(.secondary)
                Button("Preview import", action: makePreview)
                    .disabled(data == nil || weightUnit.isEmpty || basis.isEmpty || imported)
            }
            if let preview {
                Section("Preview") {
                    if preview.alreadyImported { Text("This exact backup has already been imported. No changes are needed.") }
                    ForEach(preview.counts.keys.sorted(), id: \.self) { key in
                        LabeledContent(key, value: "\(preview.counts[key] ?? 0)")
                    }
                    if !preview.alreadyImported {
                        LabeledContent("Mapped food calories (file total)") {
                            Text(preview.mappedFoodCalories.formatted(.number.precision(.fractionLength(2))) + " kcal")
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("Mapped food calories (file total)")
                        .accessibilityValue("\(preview.mappedFoodCalories) kcal")
                        .accessibilityIdentifier("import-food-calories")
                        Text("This file total excludes archive-only food entries and does not include existing native records.").font(.footnote).foregroundStyle(.secondary)
                    }
                    LabeledContent("Conflicts", value: "\(preview.conflicts)")
                    if !preview.conflictDetails.isEmpty {
                        DisclosureGroup("Review conflicting values") {
                            ForEach(Array(preview.conflictDetails.enumerated()), id: \.offset) { _, detail in
                                Text(detail).font(.caption.monospaced()).textSelection(.enabled)
                            }
                        }
                    }
                    Text(useIncoming ? "Incoming values selected; deleted records are protected." : "Current values selected for conflicts.")
                    ForEach(preview.warnings, id: \.self) { Text($0).font(.footnote) }
                    Button("Import and preserve current data") { confirm = true }
                        .disabled(preview.alreadyImported || imported)
                }
            }
            if imported {
                Section("Import complete") {
                    Label("Records saved on this device", systemImage: "checkmark.circle")
                    Text("Check your imported history and totals. The original file is unchanged. Archive-only records can be recovered below.")
                    if let safetyURL { ShareLink("Share pre-import safety backup", item: safetyURL) }
                }
            }
            if !(store.state.legacyImports ?? []).isEmpty {
                Section("Retained legacy archives") {
                    Text("Includes original non-cloud sections, even fields not represented in native screens. Cloud configuration remains inactive in this device’s Keychain; retain the original backup for portability.").font(.footnote)
                    ForEach(store.state.legacyImports ?? []) { archive in
                        Button("Export archive from \(archive.importedAt.formatted(date: .abbreviated, time: .shortened))") {
                            do {
                                let url = FileManager.default.temporaryDirectory.appendingPathComponent("Logbook-Legacy-\(archive.id.prefix(12)).json")
                                try archive.data.write(to: url, options: [.atomic, .completeFileProtectionUnlessOpen])
                                archiveURL = url
                            } catch { self.error = "The archive could not be exported." }
                        }
                    }
                    if let archiveURL { ShareLink("Share legacy archive", item: archiveURL) }
                }
            }
        }
        .navigationTitle("Import JSON")
        .onChange(of: weightUnit) { _, _ in preview = nil }
        .onChange(of: basis) { _, _ in preview = nil }
        .onChange(of: useIncoming) { _, _ in preview = nil }
        .fileImporter(isPresented: $chooseFile, allowedContentTypes: [.json]) { result in
            do {
                let url = try result.get()
                let scoped = url.startAccessingSecurityScopedResource()
                defer { if scoped { url.stopAccessingSecurityScopedResource() } }
                let size = try url.resourceValues(forKeys: [.fileSizeKey]).fileSize ?? 0
                guard size > 0, size <= 25_000_000 else { throw BackupImportError.invalid("Choose a non-empty JSON file smaller than 25 MB.") }
                data = try Data(contentsOf: url); preview = nil; imported = false
            } catch { self.error = "The file could not be read. Choose an accessible JSON backup smaller than 25 MB." }
        }
        .confirmationDialog("Apply this import?", isPresented: $confirm, titleVisibility: .visible) {
            Button("Create safety backup and import") {
                do {
                    guard let preview else { return }
                    safetyURL = try store.applyBackupImport(preview)
                    imported = true
                } catch { self.error = error.localizedDescription }
            }
        } message: { Text("Your existing data is preserved. Review the counts, conflict choice and archive-only limitations before applying.") }
        .alert("Import could not finish", isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } })) {
            Button("OK", role: .cancel) { error = nil }
        } message: { Text(error ?? "") }
    }
    #if DEBUG
    private static let syntheticFixture = """
    {"weekTemplate":{},"overrides":{},"logs":{},"bodyweight":{"2026-01-01":80},"foods":[{"id":"synthetic-oats","name":"Synthetic import oats","cal":4,"p":0.1,"c":0.6,"f":0.08,"unit":"g","serving":"50 g"}],"foodLogs":{"2026-01-01":[{"id":"synthetic-oats","meal":"breakfast","qty":50}]},"supplements":{},"sleep":{"2026-01-01":{"hours":7.5,"quality":"good"}},"meals":[{"id":"breakfast","label":"Synthetic breakfast"}],"barcodes":{},"pantry":[],"split":[],"exerciseLib":[],"dayPlan":{},"targets":{"cal":2400,"protein":150,"carbs":250,"fat":80},"stamps":{}}
    """
    #endif
    private func makePreview() {
        do {
            guard let data, let unit = BackupImportOptions.WeightUnit(rawValue: weightUnit), let nutrient = BackupImportOptions.NutrientBasis(rawValue: basis) else { return }
            preview = try BackupImporter.preview(data: data, current: store.state, options: .init(weightUnit: unit, nutrientBasis: nutrient), useIncomingConflicts: useIncoming)
        } catch { self.error = error.localizedDescription; preview = nil }
    }
}
