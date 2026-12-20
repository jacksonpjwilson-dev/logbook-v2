import SwiftUI
import WidgetKit

@main
struct LogbookApp: App {
    @StateObject private var store = Self.makeStore()
    @State private var path = NavigationPath()
    @State private var isKeyboardVisible = false
    @State private var selectedHomeRoutes: [LogbookRoute] = []
    @State private var showLaunchScreen = !Self.isUITesting || ProcessInfo.processInfo.arguments.contains("--qa-launch-video")
    @State private var showSetup = false
    @State private var showDailyCheckIn = false
    @Environment(\.scenePhase) private var scenePhase

    private static var isUITesting: Bool {
        ProcessInfo.processInfo.arguments.contains("--ui-testing")
            || ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
            || NSClassFromString("XCTestCase") != nil
    }

    private static func makeStore() -> LogbookStore {
        guard isUITesting else { return LogbookStore() }

        let storageID = ProcessInfo.processInfo.arguments
            .first(where: { $0.hasPrefix("--qa-storage-id=") })
            .map { String($0.dropFirst("--qa-storage-id=".count)) }
            ?? UUID().uuidString
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("Logbook-QA-\(storageID).json")
        let shouldSeedFixture = !FileManager.default.fileExists(atPath: url.path)
        #if DEBUG
        if shouldSeedFixture && ProcessInfo.processInfo.arguments.contains("--qa-legacy-supplements") {
            var fixture = LogbookState.empty
            fixture.nutrition.targets = NutritionTargets(calories: 2500, protein: 150, carbohydrates: 250, fat: 80)
            for (key, name) in [("creatine", "Creatine"), ("vitd", "Vitamin D"), ("omega", "Omega")] {
                fixture.checkins.supplements.append(Supplement(id: BackupImporter.identity("supplement:" + key), name: name, schedule: "weekdays"))
                var deletedOriginal = Supplement(name: name); deletedOriginal.deletedAt = .now
                fixture.checkins.supplements.append(deletedOriginal)
            }
            fixture.checkins.supplements.append(Supplement(name: "Vitamin C"))
            let archive = Data("{\"supplements\":{\"2026-01-01\":{\"creatine\":false,\"vitd\":false,\"omega\":false}}}".utf8)
            fixture.legacyImports = [LegacyImportArchive(id: "synthetic-legacy-supplements", importedAt: .now, data: archive, notes: [])]
            try? LogbookRepository(url: url).save(fixture)
        }
        #endif
        let store = LogbookStore(repository: LogbookRepository(url: url))
        guard shouldSeedFixture else { return store }
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--qa-legacy-supplements") { return store }
        #endif
        if let themeArgument = ProcessInfo.processInfo.arguments.first(where: { $0.hasPrefix("--qa-theme=") }),
           let theme = LogbookTheme(rawValue: String(themeArgument.dropFirst("--qa-theme=".count))) {
            store.setTheme(theme)
        }
        if ProcessInfo.processInfo.arguments.contains("--qa-daily-first-open") { { var progress = SetupProgress.existing(store.state); progress.completed = true; store.saveSetupProgress(progress) }() }
        if ProcessInfo.processInfo.arguments.contains("--qa-empty-home") { return store }
        store.setNutritionTargets(calories: 2_000, protein: 150, carbohydrates: 220, fat: 65)
        if let meal = store.state.nutrition.meals.first {
            let fixture = FoodDefinition(
                id: "qa-breakfast",
                name: "QA breakfast",
                basisAmount: 1,
                basisUnit: "serving",
                calories: 450,
                protein: 35,
                carbohydrates: 50,
                fat: 12,
                source: "Synthetic QA fixture"
            )
            store.addFoodDefinition(fixture)
            _ = store.logFood(fixture, meal: meal, quantity: 1, unit: "serving", confirmed: true)
        }
        #if DEBUG
        store.installDefaultDailyQAFixture()
        if let argument = ProcessInfo.processInfo.arguments.first(where: { $0.hasPrefix("--qa-dashboard-state=") }),
           let value = DashboardWorkoutStatus(rawValue: String(argument.dropFirst("--qa-dashboard-state=".count))) {
            store.installDashboardStateQAFixture(value)
        }
        if ProcessInfo.processInfo.arguments.contains("--qa-empty-chest-shoulders") { store.installEmptyTargetQAFixture() }
        if ProcessInfo.processInfo.arguments.contains("--qa-usability") { store.installUsabilityQAFixture() }
        if ProcessInfo.processInfo.arguments.contains("--qa-nutrition-empty") {
            for log in store.state.nutrition.logs where log.deletedAt == nil { store.deleteFoodLog(log.id) }
        }
        if let argument = ProcessInfo.processInfo.arguments.first(where: { $0.hasPrefix("--qa-profile-name=") }) {
            store.updateProfileName(String(argument.dropFirst("--qa-profile-name=".count)))
        }
        #else
        _ = store.addTemplate(name: "Upper Body")
        #endif
        return store
    }

    /// Home controls select a root route; the actual stack can also contain
    /// view destinations and calendar session IDs without typed-path collisions.
    private var homeRouteBinding: Binding<[LogbookRoute]> {
        Binding(get: { selectedHomeRoutes }, set: { routes in
            selectedHomeRoutes = routes
            path = NavigationPath(routes)
        })
    }

    private func presentDailyIfNeeded() {
        guard !showLaunchScreen, !showSetup, !showDailyCheckIn, store.state.setup?.completed == true,
              (!Self.isUITesting || ProcessInfo.processInfo.arguments.contains("--qa-daily-first-open")), store.shouldPresentDailyCheckIn() else { return }
        store.beginDailyCheckIn()
        guard store.persistenceError == nil else { return }
        showDailyCheckIn = true
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                NavigationStack(path: $path) {
                    Group {
                        #if DEBUG
                        if Self.isUITesting, let argument = ProcessInfo.processInfo.arguments.first(where: { $0.hasPrefix("--qa-phase5-page=") }) { PhaseFiveReviewScreen(page: String(argument.dropFirst("--qa-phase5-page=".count))) }
                        else if Self.isUITesting && ProcessInfo.processInfo.arguments.contains("--qa-anatomy-review") { AnatomyReviewScreen() }
                        else if Self.isUITesting && ProcessInfo.processInfo.arguments.contains("--qa-phase4-review") { PhaseFourReviewScreen() }
                        else if Self.isUITesting && ProcessInfo.processInfo.arguments.contains("--qa-device-widgets") { DeviceWidgetPreviewScreen() }
                        else if Self.isUITesting && ProcessInfo.processInfo.arguments.contains("--qa-import-review") { BackupImportScreen() }
                        else if Self.isUITesting && ProcessInfo.processInfo.arguments.contains("--qa-widget-review") { WidgetReviewScreen() }
                        else { HomeScreen(path: homeRouteBinding) }
                        #else
                        HomeScreen(path: homeRouteBinding)
                        #endif
                    }
                        .navigationDestination(for: LogbookRoute.self) { route in
                            Group {
                                switch route {
                                case .training: TrainingScreen()
                                case .food: FoodScreen()
                                case .history: HistoryScreen()
                                case .historyDate(let date): HistoryScreen(initialDate: date)
                                case .checkins: CheckInScreen()
                                case .settings: SettingsScreen()
                                }
                            }
                            .safeAreaInset(edge: .bottom, spacing: 0) {
                                if !isKeyboardVisible {
                                    LogbookDock(path: homeRouteBinding, tokens: store.state.home.theme.tokens, isDefault: store.state.home.theme == .defaultTheme)
                                        .frame(height: 58).padding(.horizontal, 14).padding(.bottom, 8)
                                }
                            }
                        }
                }
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.keyboardWillShowNotification)) { _ in isKeyboardVisible = true }
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.keyboardWillHideNotification)) { _ in isKeyboardVisible = false }
                .onChange(of: path.count) { _, count in if count == 0 { selectedHomeRoutes = [] } }
                .environmentObject(store)
                .font(.system(.body, design: store.state.home.theme.palette.typography.bodyDesign))
                .preferredColorScheme(store.state.home.theme.palette.light ? .light : .dark)
                .tint(store.state.home.theme.palette.accentColor)
                .task {
                    presentDailyIfNeeded()
                    // Synthetic UI repositories must never publish their records to a real Watch or Live Activity.
                    guard !Self.isUITesting else { return }
                    WidgetCenter.shared.reloadAllTimelines()
                    WatchBridge.shared.activate()
                    WatchBridge.shared.send(state: store.state)
                    if let active = store.state.training.activeSession {
                        WorkoutActivityController.shared.start(session: active)
                    }
                    WatchBridge.shared.onAction = { [weak store] message in
                        guard let action = message["action"] as? String else { return }
                        switch action {
                        case "startWorkout": store?.startQuickWorkout()
                        case "finishWorkout": _ = store?.finishWorkout(confirmIncomplete: true)
                        default: break
                        }
                    }
                }
                #if DEBUG
                .overlay(alignment: .top) {
                    if Self.isUITesting && ProcessInfo.processInfo.arguments.contains("--qa-external-audio") { ExternalAudioObservationView() }
                }
                #endif
                .onOpenURL { url in
                    guard url.scheme == "logbook" else { return }
                    switch url.host {
                    case "training": homeRouteBinding.wrappedValue = [.training]
                    case "food": homeRouteBinding.wrappedValue = [.food]
                    case "history": homeRouteBinding.wrappedValue = [.history]
                    case "checkins":
                        if let section = CheckInSection(rawValue: String(url.path.dropFirst())) { store.focusCheckIn(section) }
                        homeRouteBinding.wrappedValue = [.checkins]
                    case "settings": homeRouteBinding.wrappedValue = [.settings]
                    default: break
                    }
                }
                .alert("Data needs attention", isPresented: Binding(
                    get: { store.persistenceError != nil },
                    set: { if !$0 { store.clearPersistenceError() } }
                )) {
                    Button("OK", role: .cancel) { store.clearPersistenceError() }
                } message: {
                    Text(store.persistenceError ?? "")
                }

                if showLaunchScreen {
                    LaunchSplashView {
                        withAnimation(.easeOut(duration: 0.35)) { showLaunchScreen = false }
                    }
                        .transition(.opacity)
                        .zIndex(1)
                }
            }
            .task {
                if Self.isUITesting && ProcessInfo.processInfo.arguments.contains("--qa-show-setup") && store.state.setup?.completed != true {
                    showSetup = true
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in store.publishDailyCheckInSnapshot(); presentDailyIfNeeded() }
            .onChange(of: scenePhase) { _, phase in if phase == .active { store.consumeWidgetWaterActions(); store.publishDailyCheckInSnapshot(); presentDailyIfNeeded() } }
            .onChange(of: showLaunchScreen) { _, showing in
                if !showing && !Self.isUITesting && store.state.setup?.completed != true {
                    showSetup = true
                } else if !showing { presentDailyIfNeeded() }
            }
            .onChange(of: showSetup) { _, showing in if !showing { presentDailyIfNeeded() } }
            .fullScreenCover(isPresented: $showDailyCheckIn) { DailyFirstOpenScreen().environmentObject(store) }
            .sheet(isPresented: $showSetup) {
                SetupScreen(progress: store.state.setup ?? SetupProgress.existing(store.state))
                    .environmentObject(store)
            }
        }
    }
}
