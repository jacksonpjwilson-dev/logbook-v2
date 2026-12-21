import Charts
import SwiftUI
import UIKit

struct HomeScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @Binding var path: [LogbookRoute]
    @State private var pageIndex = 0
    @State private var isEditing = false
    @State private var showEditor = false
    @State private var foodLoggingRequest: FoodLoggingRequest?

    private var theme: LogbookTheme { store.state.home.theme }
    private var palette: ThemePalette { theme.palette }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                ThemeBackdrop(theme: theme)
                VStack(spacing: 0) {
                    header
                    TabView(selection: $pageIndex) {
                        ForEach(store.state.home.pages.indices, id: \.self) { index in
                            let page = store.state.home.pages[index]
                            HomePageGrid(
                                page: page,
                                revision: store.state.lastModified,
                                editing: isEditing,
                                open: { route in path = [route] },
                                openCheckIn: { section in
                                    store.focusCheckIn(section)
                                    path = [.checkins]
                                },
                                openFoodFocus: { destination in
                                    switch destination {
                                    case .addFood:
                                        foodLoggingRequest = FoodLoggingRequest(meal: store.state.nutrition.meals.first ?? MealSlot(name: "Meal 1"), date: LocalDay.string())
                                    case .meal(let id):
                                        if let meal = store.state.nutrition.meals.first(where: { $0.id == id }) { foodLoggingRequest = FoodLoggingRequest(meal: meal, date: LocalDay.string()) }
                                    default:
                                        store.focusFood(destination)
                                        path = [.food]
                                    }
                                },
                                startWorkout: { template in
                                    store.startWorkout(template)
                                    store.requestActiveWorkoutPresentation()
                                    path = [.training]
                                },
                                remove: { id in store.removeHomeWidget(id, pageID: page.id) }
                            )
                            .equatable()
                            .tag(index)
                            .padding(.horizontal, 14)
                            .padding(.top, 8)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: .never))
                    .frame(maxHeight: .infinity)
                    pageIndicator.padding(.horizontal, 14).padding(.bottom, 4)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(width: LayoutDimension.nonnegative(proxy.size.width), height: LayoutDimension.nonnegative(proxy.size.height))
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            LogbookDock(path: $path, tokens: theme.tokens, isDefault: theme == .defaultTheme)
                .frame(height: 58)
                .padding(.horizontal, 14)
                .padding(.bottom, 8)
        }
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { palette.prepareSectionColours() }
        .onChange(of: theme) { _, _ in palette.prepareSectionColours() }
        .simultaneousGesture(LongPressGesture(minimumDuration: 0.6).onEnded { _ in
            if !isEditing { isEditing = true }
        })
        .alert("Layout kept", isPresented: Binding(get: { store.persistenceError != nil }, set: { if !$0 { store.clearPersistenceError() } })) {
            Button("OK", role: .cancel) { store.clearPersistenceError() }
        } message: { Text(store.persistenceError ?? "") }
        .sheet(item: $foodLoggingRequest) { request in
            FoodQuickLoggingSheet(meal: request.meal, date: request.date)
        }
        .sheet(isPresented: $showEditor) {
            WidgetGalleryScreen(pageID: store.state.home.pages.indices.contains(pageIndex) ? store.state.home.pages[pageIndex].id : nil)
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .onChange(of: store.state.home.pages.count) { _, count in
            pageIndex = min(pageIndex, max(0, count - 1))
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 8) {
                Text(displayDate).font(.system(size: 10, weight: .medium)).tracking(0.6)
                    .foregroundStyle(palette.headerMutedColor).lineLimit(1).minimumScaleFactor(0.8)
                Spacer(minLength: 6)
                if !isEditing, store.state.training.activeSession != nil {
                    Button { path = [.training] } label: {
                        Label("Resume", systemImage: "play.fill")
                            .font(.system(size: 12, weight: .semibold))
                            .padding(.horizontal, 11).padding(.vertical, 8)
                            .background(palette.accentColor.opacity(0.82), in: Capsule())
                            .foregroundStyle(palette.onAccentColor)
                    }
                    .accessibilityLabel("Resume active workout")
                }
                if isEditing {
                    Button { showEditor = true } label: {
                        Label("Add", systemImage: "plus")
                            .font(.system(size: 14, weight: .semibold))
                            .padding(.horizontal, 13).padding(.vertical, 8)
                            .background(.ultraThinMaterial, in: Capsule())
                            .overlay(Capsule().stroke(.white.opacity(0.34), lineWidth: 0.7))
                    }
                    .accessibilityLabel("Add widgets")
                    .foregroundStyle(palette.textColor)
                    Button { isEditing = false } label: {
                        Text("Done")
                            .font(.system(size: 14, weight: .semibold))
                            .padding(.horizontal, 13).padding(.vertical, 8)
                            .background(.ultraThinMaterial, in: Capsule())
                            .overlay(Capsule().stroke(.white.opacity(0.34), lineWidth: 0.7))
                    }
                    .accessibilityLabel("Finish editing Home Screen")
                    .foregroundStyle(palette.textColor)
                } else {
                    Button { isEditing = true } label: {
                        Text("Edit")
                            .font(.system(size: 14, weight: .semibold))
                            .padding(.horizontal, 13).padding(.vertical, 8)
                            .background(.ultraThinMaterial, in: Capsule())
                            .overlay(Capsule().stroke(.white.opacity(0.34), lineWidth: 0.7))
                    }
                    .accessibilityLabel("Edit Home Screen")
                    .foregroundStyle(palette.textColor)
                }
            }
            HStack(spacing: 10) {
                // Scale the complete title together; fixing the suffix's width
                // otherwise truncates the name before the title can shrink.
                Text(store.state.dashboardTitle)
                .font(.system(size: 27, weight: .semibold, design: palette.typography.displayDesign))
                .lineLimit(1).minimumScaleFactor(0.5).allowsTightening(true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(store.state.dashboardTitle)
                .accessibilityIdentifier("home-personalized-title")
                Text(currentPageName).font(.system(size: 13, weight: .medium))
                    .foregroundStyle(palette.headerMutedColor).lineLimit(1).minimumScaleFactor(0.75)
                    .frame(width: 86, alignment: .trailing)
                    .accessibilityIdentifier("home-page-title")
            }.foregroundStyle(palette.headerTextColor)
        }
        .padding(.horizontal, 16).padding(.top, 2).padding(.bottom, 3)
    }

    private var currentPageName: String {
        guard store.state.home.pages.indices.contains(pageIndex) else { return "Daily overview" }
        return store.state.home.pages[pageIndex].name
    }

    private var displayDate: String {
        if ProcessInfo.processInfo.arguments.contains("--ui-testing") { return "WEDNESDAY, NOVEMBER 4" }
        return Date.now.formatted(.dateTime.weekday(.wide).month(.wide).day()).uppercased()
    }

    private var pageIndicator: some View {
        GeometryReader { geometry in
        ScrollViewReader { scroll in
        ScrollView(.horizontal) {
        HStack(spacing: 0) {
            ForEach(store.state.home.pages.indices, id: \.self) { index in
                Button {
                    // Programmatic page selection must finish atomically. Native
                    // swipe transitions remain enabled; spring-driven selection
                    // could leave two pages partially visible under heavy charts.
                    var transaction = Transaction(animation: nil)
                    transaction.disablesAnimations = true
                    withTransaction(transaction) { pageIndex = index }
                } label: {
                    Capsule().fill(index == pageIndex ? palette.footerTextColor : palette.footerMutedColor.opacity(0.45))
                        .frame(width: index == pageIndex ? 17 : 6, height: 6)
                        .frame(width: 30, height: 30).contentShape(Rectangle())
                }
                .id(index)
                .buttonStyle(.plain)
                .accessibilityLabel("\(store.state.home.pages[index].name) page")
                .accessibilityAddTraits(index == pageIndex ? .isSelected : [])
                .accessibilityIdentifier("home-page-\(index)")
                .dropDestination(for: String.self) { items, _ in
                    guard isEditing, let raw = items.first else { return false }
                    let ids = raw.split(separator: ":").compactMap { UUID(uuidString: String($0)) }
                    guard ids.count == 2 else { return false }
                    let moved = store.moveHomeWidget(ids[0], fromPageID: ids[1], toPageID: store.state.home.pages[index].id, row: 0, column: 0)
                    if moved { pageIndex = index }; return moved
                } isTargeted: { targeted in if targeted && isEditing { pageIndex = index } }
            }
        }.frame(minWidth: geometry.size.width)
        }.scrollIndicators(.hidden)
        .onChange(of: pageIndex) { _, index in scroll.scrollTo(index, anchor: .center) }
        }
        }.frame(height: 30)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Home Screen pages")
        .accessibilityIdentifier("home-current-page")
        .accessibilityValue(currentPageName)
    }
}

private struct HomePageGrid: View, Equatable {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .body) private var accessibleRowHeight: CGFloat = 150
    let page: HomePage
    let revision: Date
    let editing: Bool
    let open: (LogbookRoute) -> Void
    let openCheckIn: (CheckInSection) -> Void
    let openFoodFocus: (FoodNavigationFocus) -> Void
    let startWorkout: (WorkoutTemplate) -> Void
    let remove: (UUID) -> Void
    @State private var wigglePhase = false
    @State private var resizingWidgetID: UUID?

    // Index/header changes must not rebuild every chart and widget mid-deceleration.
    // Actual data edits, themes, customization and environment changes remain live.
    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.page == rhs.page && lhs.revision == rhs.revision && lhs.editing == rhs.editing
    }

    private let gap: CGFloat = 9

    var body: some View {
        GeometryReader { proxy in
            if dynamicTypeSize.isAccessibilitySize {
                // Only accessibility text sizes opt into scrolling; normal Home
                // keeps the approved four-row paged geometry above the dock.
                let height = max(proxy.size.height, accessibleRowHeight * 4 + gap * 3)
                ScrollView(.vertical) {
                    gridBody(size: CGSize(width: proxy.size.width, height: height))
                        .frame(height: height)
                }
            } else {
                gridBody(size: proxy.size)
            }
        }
        .task(id: editing && resizingWidgetID == nil && !reduceMotion) {
            guard editing, resizingWidgetID == nil, !reduceMotion else {
                wigglePhase = false
                return
            }
            while !Task.isCancelled {
                withAnimation(.easeInOut(duration: 0.14)) { wigglePhase.toggle() }
                do {
                    try await Task.sleep(for: .milliseconds(140))
                } catch {
                    break
                }
            }
        }
    }

    private func gridBody(size: CGSize) -> some View {
        // November 27 approval: fill the inset width and fit four rows above
        // the dock, allowing rectangular cells instead of extra side margins.
        let cellWidth = max(1, (size.width - gap) / 2)
        let cellHeight = max(1, (size.height - gap * 3) / 4)
        return ZStack(alignment: .topLeading) {
            ForEach(page.widgets) { widget in
                widgetCell(widget, cellWidth: cellWidth, cellHeight: cellHeight)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .animation(editing && !reduceMotion ? .easeInOut(duration: 0.22) : nil, value: page.widgets)
        .dropDestination(for: String.self) { items, location in
            guard editing, let raw = items.first else { return false }
            let ids = raw.split(separator: ":").compactMap { UUID(uuidString: String($0)) }
            guard ids.count == 2 else { return false }
            return store.moveHomeWidget(ids[0], fromPageID: ids[1], toPageID: page.id,
                row: min(3, max(0, Int(location.y / (cellHeight + gap)))),
                column: min(1, max(0, Int(location.x / (cellWidth + gap)))))
        }
        .overlay {
            if page.widgets.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "square.grid.2x2").font(.system(size: 28, weight: .light))
                    Text("This page is ready for your widgets.").font(.system(size: 14, weight: .medium))
                }
                .foregroundStyle(store.state.home.theme.palette.textColor.opacity(0.78))
            }
        }
    }

    private func widgetCell(
        _ widget: HomeWidget,
        cellWidth: CGFloat,
        cellHeight: CGFloat
    ) -> some View {
        let isSmall = widget.size == .small
        let isLarge = widget.size == .large
        let columns: CGFloat = isSmall ? 1 : 2
        let rows: CGFloat = isLarge ? 2 : 1
        let width = cellWidth * columns + gap * (columns - 1)
        let height = cellHeight * rows + gap * (rows - 1)
        let originX = CGFloat(widget.column) * (cellWidth + gap)
        let originY = CGFloat(widget.row) * (cellHeight + gap)
        let angle = (widget.row + widget.column).isMultiple(of: 2) ? -1.0 : 1.0
        let rotation = editing ? angle * (wigglePhase ? 0.6 : -0.6) : 0

        return ZStack(alignment: .topTrailing) {
            widgetContent(for: widget, width: width, height: height)
                .rotationEffect(.degrees(rotation))
            if editing {
                Rectangle().fill(.clear).contentShape(Rectangle())
                    .draggable("\(widget.id.uuidString):\(page.id.uuidString)")
                Button { remove(widget.id) } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(width: 25, height: 25)
                        .background(Color.red, in: Circle())
                        .overlay(Circle().stroke(.white.opacity(0.7), lineWidth: 1))
                }
                .offset(x: -7, y: 7)
                .accessibilityLabel("Remove \(widget.kind.title) widget")
            }
        }
        .frame(width: width, height: height)
        .overlay(alignment: .bottomTrailing) {
            if editing {
                Button { resizingWidgetID = widget.id } label: {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                        .font(.system(size: 11, weight: .bold))
                        .frame(width: 32, height: 32)
                        .background(.regularMaterial, in: Circle())
                }
                .accessibilityLabel("Resize \(widget.variant ?? widget.kind.title) widget")
                .accessibilityIdentifier("resize-home-widget-\(widget.kind.rawValue)")
                .popover(isPresented: Binding(
                    get: { resizingWidgetID == widget.id },
                    set: { if !$0 { resizingWidgetID = nil } }
                )) {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(WidgetSize.allCases) { size in
                            Button(size.title) {
                                resizingWidgetID = nil
                                store.resizeHomeWidget(widget.id, pageID: page.id, size: size)
                            }
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        }
                        if widget.kind == .calories && widget.variant != "Nutrition Today" {
                            Divider()
                            ForEach(NutritionVisualization.allCases) { style in
                                Button(style.title + ((widget.nutritionVisualization ?? .calorieRing) == style ? " ✓" : "")) {
                                    store.setNutritionVisualization(style, widgetID: widget.id, pageID: page.id)
                                    resizingWidgetID = nil
                                }.frame(maxWidth: .infinity, minHeight: 40, alignment: .leading)
                                    .accessibilityIdentifier("nutrition-style-\(style.rawValue)")
                            }
                        }
                        Divider()
                        ForEach(store.state.home.pages.filter { $0.id != page.id }) { destination in
                            Button("Move to \(destination.name)") {
                                resizingWidgetID = nil
                                _ = store.moveHomeWidget(widget.id, fromPageID: page.id, toPageID: destination.id, row: 0, column: 0)
                            }
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                        }
                    }
                    .buttonStyle(.plain)
                    .padding(16)
                    .frame(width: 250)
                    .presentationCompactAdaptation(.popover)
                }
                .padding(7)
            }
        }
        .contentShape(Rectangle())
        .dropDestination(for: String.self) { items, _ in
            guard editing, let raw = items.first else { return false }
            let ids = raw.split(separator: ":").compactMap { UUID(uuidString: String($0)) }
            guard ids.count == 2 else { return false }
            return store.moveHomeWidget(ids[0], fromPageID: ids[1], toPageID: page.id, row: widget.row, column: widget.column)
        }
        .position(x: originX + width / 2, y: originY + height / 2)
        .transaction { transaction in
            if !editing { transaction.animation = nil }
        }
    }

    private func widgetContent(for widget: HomeWidget, width: CGFloat, height: CGFloat) -> some View {
        SharedHomeWidgetView(widget: widget, width: width, height: height, sectionOverride: page.visualSection, editing: editing, open: open, openCheckIn: openCheckIn, openFoodFocus: openFoodFocus, startWorkout: startWorkout)
    }
}

struct SharedHomeWidgetView: View {
    @EnvironmentObject private var store: LogbookStore
    let widget: HomeWidget
    let width: CGFloat
    let height: CGFloat
    var sectionOverride: LogbookSection? = nil
    private var palette: ThemePalette { store.state.home.theme.palette.accented(for: widget.visualSection) }
    var editing = false
    var open: (LogbookRoute) -> Void = { _ in }
    var openCheckIn: (CheckInSection) -> Void = { _ in }
    var openFoodFocus: (FoodNavigationFocus) -> Void = { _ in }
    var startWorkout: (WorkoutTemplate) -> Void = { _ in }
    private func route(for kind: WidgetKind) -> LogbookRoute {
        switch kind.family { case "Training": .training; case "Food": .food; case "Body": .checkins; default: .history }
    }
    @ViewBuilder
    var body: some View {
        if widget.kind == .supplements {
            InteractiveSupplementWidget(size: widget.size, palette: palette, open: { openCheckIn(.supplements) })
                .frame(width: width, height: height).disabled(editing)
        } else if widget.size != .large && (([.graph, .workoutSplit].contains(widget.kind) || (widget.kind == .calendarHeatmap && widget.variant != "Workout Calendar" && widget.size == .small)) || (widget.kind == .calories && widget.variant == "Nutrition Today")) {
            Button { open(route(for: widget.kind)) } label: {
                HomeWidgetCard(widget: widget, palette: palette, state: store.state).frame(width: width, height: height)
            }.buttonStyle(.plain).disabled(editing)
        } else if widget.kind == .nextWorkout || (widget.kind == .trainingStreak && widget.variant == "Habits Streak") || (widget.kind == .vitals && widget.variant == "Daily Check-in") || (widget.kind == .calories && widget.variant != "Nutrition Today") {
            DefaultDailyWidgetView(
                widget: widget,
                palette: palette,
                state: store.state,
                addFood: { openFoodFocus(.addFood) },
                openFood: { open(.food) },
                openTraining: { open(.training) },
                openCheckIn: openCheckIn,
                startWorkout: startWorkout
            )
            .frame(width: width, height: height)
            .disabled(editing)
        } else if widget.kind == .workoutSplit || (widget.kind == .calendarHeatmap && widget.variant == "Workout Calendar") {
            DefaultTrainingWidgetView(
                widget: widget,
                palette: palette,
                state: store.state,
                openTraining: { open(.training) }
            )
            .frame(width: width, height: height)
            .disabled(editing)
        } else if [.meals, .easyNext].contains(widget.kind) || (widget.kind == .calories && widget.variant == "Nutrition Today") || (widget.kind == .fibre && widget.variant == "Nutrition Streak") {
            DefaultFoodHomeWidgetView(
                widget: widget,
                palette: palette,
                state: store.state,
                availableHeight: height,
                openFood: openFoodFocus
            )
            .frame(width: width, height: height)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("home-widget-food-\(widget.kind.rawValue)")
            .accessibilityValue("\(width)|\(height)")
            .disabled(editing)
        } else if [.weeklySummary, .graph, .calendarHeatmap, .personalRecords].contains(widget.kind) || (widget.kind == .mealTiming && widget.variant == "Nutrition Adherence") {
            DefaultProgressHomeWidget(
                widget: widget,
                palette: palette,
                state: store.state,
                availableHeight: height,
                openHistory: { open(.history) },
                openHistoryDate: { open(.historyDate($0)) },
                logMeasurement: { metric in
                    switch metric {
                    case "weight": openCheckIn(.weight)
                    case "sleep": openCheckIn(.sleep)
                    case "strength": open(.training)
                    default: openFoodFocus(.addFood)
                    }
                }
            )
            .frame(width: width, height: height)
            .disabled(editing)
        } else {
            Button {
                guard !editing else { return }
                switch widget.kind {
                case .water: openFoodFocus(.water)
                case .quickLog: openFoodFocus(.addFood)
                case .lastNight, .sleepChart, .sleepConsistency, .bedtimeTarget: openCheckIn(.sleep)
                case .weight, .weightTrend, .measurements: openCheckIn(.weight)
                case .supplements: openCheckIn(.supplements)
                case .restTimer:
                    if store.state.training.activeSession != nil { store.requestActiveWorkoutPresentation() }
                    open(.training)
                default: open(route(for: widget.kind))
                }
            } label: {
                HomeWidgetCard(widget: widget, palette: palette, state: store.state)
                    .frame(width: width, height: height)
            }
            .accessibilityIdentifier("home-widget-\(widget.kind.rawValue)")
            .buttonStyle(WidgetPressStyle())
            .disabled(editing)
        }
    }
}




enum ActivityHeatmapMetrics {
    /// Equal-weight daily activity signal. Training, Food, Sleep and Weight are
    /// always eligible; Supplements counts only on a day with at least one due item.
    static func score(state: LogbookState, on date: String) -> Double {
        guard let dateValue = LocalDay.formatter.date(from: date) else { return 0 }
        let active = [
            state.training.visibleCompletedSessions.contains { $0.localDate == date },
            state.nutrition.logs.contains { $0.date == date && $0.deletedAt == nil },
            state.checkins.sleep.contains { $0.wakeDate == date && $0.deletedAt == nil },
            state.checkins.weights.contains { $0.date == date && $0.deletedAt == nil }
        ]
        var completed = active.filter { $0 }.count
        var eligible = active.count
        let weekday = Calendar.current.component(.weekday, from: dateValue)
        let due = state.checkins.supplements.filter { supplement in
            guard supplement.deletedAt == nil else { return false }
            return supplement.schedule.lowercased() == "daily" || supplement.weekdays.contains(weekday)
        }
        if !due.isEmpty {
            eligible += 1
            let allTaken = due.allSatisfy { supplement in
                state.checkins.doses.contains {
                    $0.deletedAt == nil && $0.supplementID == supplement.id && $0.date == date &&
                        $0.taken && $0.explicitlyMarked
                }
            }
            if allTaken { completed += 1 }
        }
        return eligible == 0 ? 0 : Double(completed) / Double(eligible)
    }
}

private struct ProgressExerciseOption: Identifiable {
    let id: String
    let name: String
}

private enum ProgressMetric: String, CaseIterable, Identifiable {
    case weight, strength, sleep, calories, protein
    var id: String { rawValue }
    var title: String {
        switch self {
        case .weight: "Weight"
        case .strength: "Strength"
        case .sleep: "Sleep"
        case .calories: "Calories"
        case .protein: "Protein"
        }
    }
}

private struct DefaultProgressHomeWidget: View {
    private struct ActivityMonthCell: Identifiable {
        let id: String
        let dateKey: String?
        let dayLabel: String?
    }

    let widget: HomeWidget
    let palette: ThemePalette
    let state: LogbookState
    var availableHeight: CGFloat = 320
    let openHistory: () -> Void
    let openHistoryDate: (String) -> Void
    var logMeasurement: (String) -> Void = { _ in }
    @State private var cachedWeeklySummary: WeeklySummary?
    @State private var summaryDay = ""
    @State private var selectedMetric: ProgressMetric = .weight
    @State private var selectedExerciseID = ""
    @State private var displayedActivityMonth = Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: .now)) ?? .now

    private var cutoff: String {
        LocalDay.string(Calendar.current.date(byAdding: .day, value: -29, to: .now) ?? .now)
    }

    private var exerciseOptions: [ProgressExerciseOption] {
        var names: [String: String] = [:]
        for session in state.training.visibleCompletedSessions {
            for exercise in session.exercises { names[exercise.exerciseID] = exercise.name }
        }
        return names.keys.sorted { (names[$0] ?? $0) < (names[$1] ?? $1) }
            .map { ProgressExerciseOption(id: $0, name: names[$0] ?? $0) }
    }

    private var series: [DailyHistoryPoint] {
        switch selectedMetric {
        case .weight:
            return state.checkins.weights
                .filter { $0.deletedAt == nil && $0.date >= cutoff }
                .map { DailyHistoryPoint(date: $0.date, value: state.home.preferredWeightUnit == "lb" ? $0.kilograms * 2.2046226218 : $0.kilograms) }
                .sorted { $0.date < $1.date }
        case .strength:
            return strengthSeries()
        case .sleep:
            return Dictionary(grouping: state.checkins.sleep.filter { $0.deletedAt == nil && $0.wakeDate >= cutoff }, by: \.wakeDate)
                .map { date, records in DailyHistoryPoint(date: date, value: Double(records.reduce(0) { $0 + $1.durationMinutes }) / 60) }
                .sorted { $0.date < $1.date }
        case .calories:
            return NutritionHistorySeries.calories(from: state.nutrition.logs, since: cutoff)
        case .protein:
            return NutritionHistorySeries.protein(from: state.nutrition.logs, since: cutoff)
        }
    }

    private func strengthSeries() -> [DailyHistoryPoint] {
        var bestByDate: [String: Double] = [:]
        for session in state.training.visibleCompletedSessions where session.localDate >= cutoff {
            for exercise in session.exercises {
                guard exercise.exerciseID == selectedExerciseID,
                      (exercise.trackingMode ?? .weightAndReps) == .weightAndReps else { continue }
                for set in exercise.sets where set.completed && set.reps > 0 {
                    guard let weight = set.weightKg, weight > 0 else { continue }
                    let estimate = weight * (1 + Double(set.reps) / 30)
                    bestByDate[session.localDate] = max(bestByDate[session.localDate] ?? 0, estimate)
                }
            }
        }
        return bestByDate.keys.sorted().compactMap { date in
            guard let value = bestByDate[date] else { return nil }
            return DailyHistoryPoint(date: date, value: value)
        }
    }

    private var unit: String {
        switch selectedMetric {
        case .weight: state.home.preferredWeightUnit
        case .strength: "kg e1RM"
        case .sleep: "hours"
        case .calories: "kcal"
        case .protein: "g"
        }
    }

    private var latestValue: String {
        guard let value = series.last?.value else { return "No data yet" }
        switch selectedMetric {
        case .weight: return "\(value.formatted(.number.precision(.fractionLength(1)))) \(unit)"
        case .strength: return "\(value.formatted(.number.precision(.fractionLength(1)))) kg"
        case .sleep: return "\(value.formatted(.number.precision(.fractionLength(1)))) h"
        case .calories: return "\(Int(value)) kcal"
        case .protein: return "\(Int(value)) g"
        }
    }

    var body: some View {
        Group {
            switch widget.kind {
            case .weeklySummary: weeklySummaryWidget
            case .graph: chartWidget
            case .calendarHeatmap: heatmapWidget
            case .personalRecords: recordsWidget
            case .mealTiming where widget.variant == "Nutrition Adherence": adherenceWidget
            default: HomeWidgetCard(widget: widget, palette: palette, state: state)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DashboardWidgetMaterial(palette: palette, radius: state.home.theme.tokens.cornerRadius))
        .overlay(RoundedRectangle(cornerRadius: state.home.theme.tokens.cornerRadius, style: .continuous).stroke(palette.borderColor.opacity(state.home.theme.tokens.borderOpacity), lineWidth: 0.9))
        .shadow(color: .black.opacity(state.home.theme.tokens.shadowOpacity), radius: state.home.theme.tokens.cardShadowRadius, x: 0, y: 7)
        .accessibilityElement(children: .contain)
        .onAppear {
            if widget.kind == .graph, selectedExerciseID.isEmpty { selectedExerciseID = exerciseOptions.first?.id ?? "" }
            refreshWeeklySummaryIfNeeded()
        }
        .onChange(of: state.nutrition.logs) { _, _ in refreshWeeklySummary() }
        .onChange(of: state.checkins.sleep) { _, _ in refreshWeeklySummary() }
        .onChange(of: state.checkins.weights) { _, _ in refreshWeeklySummary() }
        .onChange(of: state.training.completedSessions) { _, _ in refreshWeeklySummary() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in refreshWeeklySummary() }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in refreshWeeklySummaryIfNeeded() }
    }

    private func refreshWeeklySummaryIfNeeded() {
        if cachedWeeklySummary == nil || summaryDay != LocalDay.string(.now) { refreshWeeklySummary() }
    }
    private func refreshWeeklySummary() {
        guard widget.kind == .weeklySummary else { return }
        cachedWeeklySummary = WeeklySummary(state: state)
        summaryDay = LocalDay.string(.now)
    }

    private var emptyMetricMessage: String {
        switch selectedMetric {
        case .weight: "Log your weight in Check-in to start this trend."
        case .sleep: "Record sleep with a wake date to see your nightly hours."
        case .strength: "Complete weighted sets to see the selected exercise’s estimated one-rep max."
        case .calories: "Log food to see your daily calorie intake."
        case .protein: "Log food to see your daily protein intake."
        }
    }

    private var emptyMetricSymbol: String {
        switch selectedMetric { case .weight: "scalemass"; case .strength: "dumbbell"; case .sleep: "moon.stars"; case .calories: "flame"; case .protein: "fork.knife" }
    }

    private var weeklySummaryWidget: some View {
        let summary = cachedWeeklySummary ?? WeeklySummary.empty
        let compact = widget.size == .small
        let sleep = summary.averageSleepMinutes.map { "\($0 / 60)h \($0 % 60)m" } ?? "Not logged"
        let weight = summary.weightChangeKilograms.map { value in
            let amount = state.home.preferredWeightUnit == "lb" ? value * 2.2046226218 : value
            return (amount > 0 ? "+" : "") + amount.formatted(.number.precision(.fractionLength(1))) + " " + state.home.preferredWeightUnit
        } ?? (summary.weighInDays == 1 ? "1 weigh-in" : "Not logged")
        return Button { openHistory() } label: {
            VStack(alignment: .leading, spacing: compact ? 5 : 10) {
                DashboardWidgetHeader(title: "This week", symbol: "calendar", palette: palette, section: .progress, compact: compact)
                LazyVGrid(columns: [GridItem(.flexible(), alignment: .leading), GridItem(.flexible(), alignment: .leading)], alignment: .leading, spacing: compact ? 6 : 10) {
                    weeklyMetric("Workouts", value: String(summary.workouts), symbol: "dumbbell.fill", section: .training, compact: compact)
                    weeklyMetric("Food", value: summary.foodDays == 0 ? "Not logged" : "\(summary.foodDays) days logged", symbol: "fork.knife", section: .food, compact: compact)
                    weeklyMetric("Sleep", value: sleep, symbol: "moon.fill", section: .sleep, compact: compact)
                    weeklyMetric("Weight", value: weight, symbol: "scalemass.fill", section: .weight, compact: compact)
                }.frame(maxHeight: .infinity)
            }.padding(compact ? 10 : 14).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading).contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityIdentifier("home-weekly-summary")
            .accessibilityLabel("This week: \(summary.workouts) completed workouts. Food: \(summary.foodDays == 0 ? "Not logged" : "\(summary.foodDays) days logged"). Sleep: \(sleep). Weight: \(weight). Open History.")
    }
    private func weeklyMetric(_ title: String, value: String, symbol: String, section: LogbookSection, compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Label { Text(title).foregroundStyle(palette.mutedColor) } icon: { Image(systemName: symbol).foregroundStyle(palette.semanticColor(section)) }.font(.system(size: compact ? 8 : 10, weight: .medium))
            Text(value).font(.system(size: compact ? 11 : widget.size == .large ? 21 : 15, weight: .semibold, design: palette.typography.displayDesign))
                .lineLimit(1).minimumScaleFactor(0.85).foregroundStyle(palette.textColor)
        }
    }

    private var chartWidget: some View {
        VStack(alignment: .leading, spacing: 5) {
            DashboardWidgetHeader(title: "30-day progress", symbol: "chart.xyaxis.line", palette: palette, section: .progress, detail: latestValue)
            Picker("Progress metric", selection: $selectedMetric) {
                ForEach(ProgressMetric.allCases) { metric in Text(metric.title).tag(metric) }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .accessibilityIdentifier("progress-metric-picker")
            if selectedMetric == .strength && exerciseOptions.count > 1 {
                Picker("Exercise", selection: $selectedExerciseID) {
                    ForEach(exerciseOptions) { option in Text(option.name).tag(option.id) }
                }
                .pickerStyle(.menu)
                .accessibilityIdentifier("progress-strength-exercise")
            }
            if series.isEmpty {
                VStack(spacing: availableHeight < 280 ? 6 : 10) {
                    Image(systemName: emptyMetricSymbol).font(.system(size: availableHeight < 280 ? 26 : 38)).foregroundStyle(palette.mutedColor)
                    Text("No \(selectedMetric.title.lowercased()) data").font(.system(size: availableHeight < 280 ? 17 : 22, weight: .semibold))
                    Text(emptyMetricMessage).font(.system(size: availableHeight < 280 ? 11 : 14)).multilineTextAlignment(.center).foregroundStyle(palette.mutedColor)
                    Button(selectedMetric == .weight ? "Log Weight" : selectedMetric == .sleep ? "Log Sleep" : selectedMetric == .strength ? "Open Training" : "Add Food") { logMeasurement(selectedMetric.rawValue) }
                        .font(.caption.weight(.semibold)).accessibilityIdentifier("progress-empty-action")
                }.padding(.horizontal, 8).frame(maxWidth: .infinity, maxHeight: .infinity).accessibilityIdentifier("progress-empty-state")
            } else {
                if selectedMetric == .weight {
                    progressPlot
                        .chartYScale(domain: WeightChartScale.domain(values: series.map(\.value), unit: unit))
                        .chartYAxis {
                            AxisMarks(values: .automatic(desiredCount: 4)) { _ in
                                AxisGridLine(); AxisTick()
                                AxisValueLabel(format: FloatingPointFormatStyle<Double>.number.precision(.fractionLength(0...1)))
                            }
                        }
                        .accessibilityValue("Weight range \(WeightChartScale.domain(values: series.map(\.value), unit: unit).lowerBound) to \(WeightChartScale.domain(values: series.map(\.value), unit: unit).upperBound) \(unit)")
                } else {
                    progressPlot
                }
            }
            Button("View History", action: openHistory)
                .font(.system(size: 10, weight: .semibold))
                .frame(maxWidth: .infinity, alignment: .trailing)
                .accessibilityIdentifier("progress-view-history")
        }
        .padding(10)
    }

    private var progressPlot: some View {
                LogbookTrendChart(points: series.compactMap { point in
                    LocalDay.formatter.date(from: point.date).map { LogbookTrendPoint(date: $0, value: point.value) }
                }, title: selectedMetric.title, unit: unit, section: selectedMetric == .weight ? .weight : selectedMetric == .sleep ? .sleep : selectedMetric == .strength ? .training : .food, preferenceKey: "home-progress", allowsDrag: false, compact: true, filterRange: false)
                .frame(maxHeight: .infinity)
                .accessibilityIdentifier("progress-metric-chart")
    }

    private var activityCalendar: Calendar { .current }

    private var activityMonthStart: Date? {
        activityCalendar.date(from: activityCalendar.dateComponents([.year, .month], from: displayedActivityMonth))
    }

    private var activityMonthDates: [Date?] {
        guard let firstDay = activityMonthStart,
              let days = activityCalendar.range(of: .day, in: .month, for: firstDay) else { return [] }
        let offset = (activityCalendar.component(.weekday, from: firstDay) - activityCalendar.firstWeekday + 7) % 7
        var dates = Array(repeating: nil as Date?, count: offset)
        for day in days {
            dates.append(activityCalendar.date(byAdding: .day, value: day - 1, to: firstDay))
        }
        return dates
    }

    private var activityMonthCells: [ActivityMonthCell] {
        return activityMonthDates.enumerated().map { index, date in
            guard let date else { return ActivityMonthCell(id: "blank-\(index)", dateKey: nil, dayLabel: nil) }
            let day = activityCalendar.component(.day, from: date)
            let key = LocalDay.string(date)
            return ActivityMonthCell(id: "day-\(key)", dateKey: key, dayLabel: String(day))
        }
    }

    private var activityWeekdaySymbols: [String] {
        let symbols = activityCalendar.veryShortStandaloneWeekdaySymbols
        guard !symbols.isEmpty else { return [] }
        let start = max(0, min(symbols.count - 1, activityCalendar.firstWeekday - 1))
        return Array(symbols[start...]) + Array(symbols[..<start])
    }

    private func changeActivityMonth(by amount: Int) {
        guard let firstDay = activityMonthStart,
              let changed = activityCalendar.date(byAdding: .month, value: amount, to: firstDay),
              let monthStart = activityCalendar.date(from: activityCalendar.dateComponents([.year, .month], from: changed)) else { return }
        displayedActivityMonth = monthStart
    }

    private var heatmapWidget: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: 1), count: 7)
        return GeometryReader { geometry in
            let dateHeight = max(10, (geometry.size.height - (widget.size == .large ? 82 : 66)) / CGFloat(max(1, (activityMonthCells.count + 6) / 7)))
            VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 2) {
                Button(action: openHistory) {
                    Label(widget.variant ?? "MONTHLY ACTIVITY", systemImage: "calendar")
                        .font(.system(size: 10, weight: .bold, design: palette.typography.displayDesign)).lineLimit(1)
                }.buttonStyle(.plain).accessibilityLabel("Monthly activity. Training, food, sleep, weight and scheduled supplements. View History.")
                Spacer(minLength: 1)
                Button { changeActivityMonth(by: -1) } label: {
                    Image(systemName: "chevron.left").font(.system(size: 10, weight: .bold)).frame(width: 28, height: 28)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Previous month")
                .accessibilityIdentifier("activity-month-previous")
                Text(displayedActivityMonth.formatted(.dateTime.month(.abbreviated).year()))
                    .font(.system(size: 10, weight: .semibold))
                    .lineLimit(1)
                    .accessibilityIdentifier("activity-month-label")
                Button { changeActivityMonth(by: 1) } label: {
                    Image(systemName: "chevron.right").font(.system(size: 10, weight: .bold)).frame(width: 28, height: 28)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Next month")
                .accessibilityIdentifier("activity-month-next")
            }
            LazyVGrid(columns: columns, spacing: 1) {
                ForEach(Array(activityWeekdaySymbols.enumerated()), id: \.offset) { _, symbol in
                    Text(symbol.uppercased())
                        .font(.system(size: 10, weight: .medium))
                        .frame(maxWidth: .infinity).frame(height: 12)
                        .foregroundStyle(palette.mutedColor)
                }
            }
            LazyVGrid(columns: columns, spacing: 1) {
                // Date identities plus a month-scoped grid prevent a reused cell
                // from retaining a stale action after month navigation.
                ForEach(activityMonthCells) { cell in
                    if let key = cell.dateKey {
                        Button { openHistoryDate(key) } label: {
                            Text(cell.dayLabel ?? "")
                                .font(.system(size: widget.size == .medium ? 9 : 10, weight: .semibold, design: palette.typography.displayDesign))
                                .frame(maxWidth: .infinity).frame(height: dateHeight)
                                .foregroundStyle(palette.textColor)
                                .background(palette.accentColor.opacity(max(0.08, activityScore(on: key))), in: RoundedRectangle(cornerRadius: 2))
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .id("activity-day-button-\(key)")
                        .accessibilityLabel("\(key), activity score \(Int(activityScore(on: key) * 100)) percent")
                        .accessibilityIdentifier("activity-day-\(key)")
                    } else {
                        Color.clear.frame(height: dateHeight)
                    }
                }
            }
            .id("activity-month-grid-\(activityMonthStart.map { "\(activityCalendar.component(.year, from: $0))-\(activityCalendar.component(.month, from: $0))" } ?? "unknown")")
            if widget.size == .large {
            HStack(spacing: 3) {
                Text("Training · Food · Sleep · Weight · due supplements")
                    .font(.system(size: 10, weight: .medium)).lineLimit(1).minimumScaleFactor(0.7)
                Spacer(minLength: 1)
                Button("History", action: openHistory)
                    .font(.system(size: 10, weight: .semibold))
            }
        }
            }
        .foregroundStyle(palette.textColor)
        .padding(8)
        }
    }

    private func activityScore(on date: String) -> Double {
        ActivityHeatmapMetrics.score(state: state, on: date)
    }

    private var recordsWidget: some View {
        let records = state.training.personalRecordEvents.filter { Calendar.current.isDate($0.date, equalTo: .now, toGranularity: .month) }.sorted { $0.date > $1.date }
        return VStack(alignment: .leading, spacing: widget.size == .large ? 12 : 4) {
            HStack {
                DashboardWidgetHeader(title: "Personal records", symbol: "trophy.fill", palette: palette, section: .achievements, compact: widget.size == .small)
                Spacer(minLength: 2)
                Text("\(records.count)").font(.system(size: widget.size == .large ? 44 : 30, weight: .bold, design: palette.typography.displayDesign))
            }
            if widget.size == .large { Text(Date.now.formatted(.dateTime.month(.wide).year())).font(.subheadline).foregroundStyle(palette.mutedColor) }
            if records.isEmpty {
                Text("Complete a workout to set your exercise baselines.").font(.system(size: widget.size == .large ? 17 : 10)).lineLimit(3)
            } else {
                ForEach(records.prefix(widget.size == .large ? 3 : 1)) { record in
                    PersonalRecordAchievementCard(record: record, compact: true)
                }
            }
            Spacer(minLength: 0)
            Button("View PR history", action: openHistory).font(.system(size: widget.size == .large ? 14 : 11, weight: .semibold))
                .frame(minHeight: widget.size == .large ? 44 : 20)
        }.foregroundStyle(palette.textColor).padding(10)
    }

    private var adherenceWidget: some View {
        let dates = (0..<30).compactMap { Calendar.current.date(byAdding: .day, value: -$0, to: Calendar.current.startOfDay(for: .now)) }
        let states = dates.map { state.nutritionAdherence(on: LocalDay.string($0)) }
        let eligible = states.filter { $0 != .unlogged && $0 != .noTargets }
        let onTarget = eligible.filter { $0 == .onTarget }.count
        let percentage = eligible.isEmpty ? 0 : Double(onTarget) / Double(eligible.count)
        return GeometryReader { geometry in
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    DashboardWidgetHeader(title: widget.size == .small ? "Adherence" : "Nutrition adherence", symbol: "target", palette: palette, section: .food, compact: widget.size == .small)
                    Spacer(minLength: 0)
                    Text("±\(Int((state.nutrition.calorieTolerance ?? 0.05) * 100))%").font(.system(size: 10, weight: .medium))
                }
                if widget.size == .large {
                    adherenceRing(percentage, hasData: !eligible.isEmpty, diameter: min(200, max(80, geometry.size.height - 130))).frame(maxWidth: .infinity, maxHeight: .infinity)
                    Text(eligible.isEmpty ? "No recorded target days yet" : "\(onTarget) of \(eligible.count) logged days on target").font(.system(size: 15, weight: .semibold)).frame(maxWidth: .infinity)
                    Text("Last 30 days · calories in range + protein goal").font(.caption).foregroundStyle(palette.mutedColor).frame(maxWidth: .infinity)
                } else {
                    HStack(spacing: 7) {
                        adherenceRing(percentage, hasData: !eligible.isEmpty, diameter: min(widget.size == .small ? 58 : 72, max(30, geometry.size.height - 60)))
                        VStack(alignment: .leading, spacing: 3) {
                            Text(eligible.isEmpty ? "No target days yet" : "\(onTarget) of \(eligible.count) logged days").font(.system(size: 11, weight: .semibold)).lineLimit(2)
                            Text("calories in range + protein goal").font(.system(size: 10)).foregroundStyle(palette.mutedColor).lineLimit(2)
                        }
                    }.frame(maxHeight: .infinity)
                }
                Button("View adherence", action: openHistory).font(.system(size: widget.size == .large ? 14 : 11, weight: .semibold)).frame(minHeight: widget.size == .large ? 30 : 20)
            }.foregroundStyle(palette.textColor).padding(8)
        }
    }
    private func adherenceRing(_ percentage: Double, hasData: Bool, diameter: CGFloat) -> some View {
        ZStack {
            Circle().stroke(palette.trackColor, lineWidth: diameter > 90 ? 10 : 5)
            Circle().trim(from: 0, to: percentage).stroke(palette.accentColor, style: StrokeStyle(lineWidth: diameter > 90 ? 10 : 5, lineCap: .round)).rotationEffect(.degrees(-90)).opacity(percentage > 0 ? 1 : 0)
            Text(hasData ? "\(Int(percentage * 100))%" : "—").font(.system(size: diameter * 0.23, weight: .bold, design: palette.typography.displayDesign))
        }.frame(width: diameter, height: diameter)
    }
}

private struct HomeWidgetCard: View {
    let widget: HomeWidget
    let palette: ThemePalette
    let state: LogbookState

    private var summary: (String, String) {
        let today = LocalDay.string()
        let totals = state.nutritionTotals(on: today)
        let targets = state.nutritionTargets(on: today)
        switch widget.kind {
        case .weeklySummary:
            let week = WeeklySummary(state: state)
            return ("\(week.workouts) workouts", week.foodDays == 0 ? "Food not logged this week" : "\(week.foodDays) days with food logged")
        case .calories:
            if widget.variant == "Nutrition Today" {
                let values = NutritionHistorySeries.calories(from: state.nutrition.logs, since: LocalDay.string(Calendar.current.date(byAdding: .day, value: -6, to: .now) ?? .now))
                return (values.isEmpty ? "No food logged" : "\(Int(values.reduce(0) { $0 + $1.value } / Double(values.count))) kcal", "Daily average · \(values.count) recorded days in the last week")
            }
            if let target = targets.calories {
                let remaining = Int(max(0, target - (totals.calories ?? 0)))
                if widget.variant == "Calories & Protein Remaining" {
                    let proteinLeft = targets.protein.map { Int(max(0, $0 - (totals.protein ?? 0))) }
                    return ("\(remaining) kcal left", proteinLeft.map { "\($0) g protein left" } ?? "Set a protein target")
                }
                return (String(remaining), "calories left · \(Int(totals.calories ?? 0)) eaten")
            }
            if widget.variant == "Calories & Protein Remaining" { return ("Set calorie target", "Set a protein target") }
            return ("Set your target", "Calories update from your food log")
        case .protein:
            if let target = targets.protein { return (String(Int(max(0, target - (totals.protein ?? 0)))) + " g", "protein remaining") }
            return ("No target", "Set a protein goal in Food")
        case .macros:
            return ("\(Int(totals.protein ?? 0)) g protein", "\(Int(totals.carbohydrates ?? 0)) g carbs · \(Int(totals.fat ?? 0)) g fat")
        case .water:
            let amount = state.nutrition.water.filter { $0.date == today && $0.deletedAt == nil }.reduce(0) { $0 + $1.milliliters }
            return ("\(amount) mL", state.nutrition.waterGoalMilliliters.map { "\(max(0, $0 - amount)) mL remaining · \($0) mL goal" } ?? "Water logged today · no goal set")
        case .meals:
            let count = state.nutrition.logs.filter { $0.date == today && $0.deletedAt == nil }.count
            return ("\(count) food entries", "across \(state.nutrition.meals.count) meals")
        case .nextWorkout:
            if let active = state.training.activeSession { return (active.templateName, "Workout in progress · Tap to open Training") }
            if let template = state.training.scheduledTemplate {
                let templates = state.training.activeProgram?.templateIDs.compactMap { id in state.training.templates.first { $0.id == id } } ?? []
                let position = templates.firstIndex { $0.id == template.id }.map { $0 + 1 } ?? 1
                return ("\(position). \(template.name)", "Workout \(position) of \(templates.count) · Tap to open Training")
            }
            return ("No workout planned", "Create a plan in Training")
        case .workoutSplit, .upcomingPlan, .muscleGroups:
            if let active = state.training.activeSession { return (active.templateName, "Workout in progress") }
            if let template = state.training.scheduledTemplate {
                let count = state.training.activeProgram?.templateIDs.count ?? 0
                return (template.name, "Next in \(state.training.activeProgram?.name ?? "Program") · \(count) workout\(count == 1 ? "" : "s")")
            }
            return ("No workout planned", "Create a plan in Training")
        case .volumeTrend:
            let sets = state.training.visibleCompletedSessions.filter { $0.localDate >= weekStart() }.flatMap(\.exercises).filter { ($0.trackingMode ?? .weightAndReps) == .weightAndReps }.flatMap(\.sets).filter(\.completed)
            return ("\(Int(sets.reduce(0) { $0 + ($1.weightKg ?? 0) * Double($1.reps) })) kg", "Completed lifting volume this week")
        case .restTimer:
            guard let active = state.training.activeSession, let timer = active.restTimer else { return ("Ready to train", "Rest timer appears during an active workout") }
            return ("\(timer.remainingSeconds()) sec", timer.isPaused ? "Rest paused · open workout to resume" : "\(active.templateName) · current rest")
        case .thisWeek:
            let sessions = state.training.visibleCompletedSessions.filter { $0.localDate >= weekStart() }
            return ("\(sessions.count) workouts", "completed this week")
        case .lastWorkout:
            if let last = state.training.visibleCompletedSessions.max(by: { ($0.finishedAt ?? .distantPast) < ($1.finishedAt ?? .distantPast) }) {
                return (last.templateName, last.localDate)
            }
            return ("No sessions yet", "Your completed workouts will appear here")
        case .personalRecords:
            let records = state.training.personalRecordEvents.filter { Calendar.current.isDate($0.date, equalTo: .now, toGranularity: .month) }.sorted { $0.date > $1.date }
            if let featured = records.first {
                return ("\(records.count) PR\(records.count == 1 ? "" : "s") this month", "\(featured.exerciseName) · e1RM \(Int(featured.estimatedOneRepMaxKg)) kg")
            }
            return ("No PRs this month", "First completed workout sets your baseline")
        case .lastNight, .sleepChart:
            guard let sleep = state.checkins.sleep.filter { $0.deletedAt == nil && (widget.kind != .lastNight || !$0.isNap) }.max(by: { $0.wakeDate < $1.wakeDate }) else { return ("No sleep logged", "Add a check-in when you wake") }
            return (String(format: "%.1f hours", Double(sleep.durationMinutes) / 60), "last recorded sleep")
        case .sleepConsistency:
            let cutoff = LocalDay.string(Calendar.current.date(byAdding: .day, value: -6, to: .now) ?? .now)
            let nights = state.checkins.sleep.filter { $0.deletedAt == nil && !$0.isNap && $0.wakeDate >= cutoff }
            return ("\(nights.filter { $0.durationMinutes >= state.checkins.sleepGoalMinutes }.count) / \(nights.count) nights", "Recorded overnight sleep reaching your goal this week")
        case .weight, .weightTrend, .measurements:
            guard let weight = state.checkins.weights.filter { $0.deletedAt == nil }.max(by: { $0.date < $1.date }) else { return ("No weight logged", "Add an optional check-in") }
            return (String(format: "%.1f %@", weightValue(weight.kilograms), state.home.preferredWeightUnit), "last recorded · \(weight.date)")
        case .supplements:
            let metrics = DailyHomeMetrics(state: state)
            return ("\(metrics.takenSupplementCount)/\(metrics.dueSupplements.count) taken", metrics.dueSupplements.isEmpty ? "No supplements scheduled today" : "Explicitly recorded doses · due today")
        case .allTimeTotals:
            return ("\(state.training.visibleCompletedSessions.count) workouts", "\(state.nutrition.logs.filter { $0.deletedAt == nil }.count) food entries · \(state.checkins.sleep.filter { $0.deletedAt == nil }.count) sleep records")
        case .monthSummary, .calendarHeatmap:
            let month = String(today.prefix(7))
            let sessions = state.training.visibleCompletedSessions.filter { $0.localDate.hasPrefix(month) }
            if widget.variant == "Workout Calendar" { return ("\(sessions.count) workouts", "Completed this month · view history") }
            return ("\(sessions.count) workouts", "\(state.nutrition.logs.filter { $0.deletedAt == nil && $0.date.hasPrefix(month) }.count) food entries this month")
        case .graph, .compare:
            let records = state.checkins.weights.filter { $0.deletedAt == nil }.sorted { $0.date < $1.date }
            if let latest = records.last { return (String(format: "%.1f %@", weightValue(latest.kilograms), state.home.preferredWeightUnit), "\(records.count) weight check-ins · latest \(latest.date)") }
            return ("No weight data", "Log a weight check-in to begin your trend")
        case .bestWeek:
            let counts = Dictionary(grouping: state.training.visibleCompletedSessions) { session in
                Calendar.current.dateInterval(of: .weekOfYear, for: session.startedAt)?.start ?? session.startedAt
            }
            let best = counts.max { $0.value.count < $1.value.count }
            return (best.map { "\($0.value.count) workouts" } ?? "No completed workouts", best.map { "Week of \(LocalDay.string($0.key))" } ?? "Complete a workout to begin")
        case .milestones:
            return ("\(state.training.personalRecordEvents.count) personal records", "Earned from completed training · no estimates for unlogged sets")
        case .journal:
            return ("Your training notes", "Open a completed workout in History to read its notes")
        case .trainingStreak:
            let dates = Set(state.training.visibleCompletedSessions.map(\.localDate))
            var count = 0
            var day = Calendar.current.startOfDay(for: .now)
            if !dates.contains(LocalDay.string(day)) { day = Calendar.current.date(byAdding: .day, value: -1, to: day) ?? day }
            while dates.contains(LocalDay.string(day)) && count < dates.count {
                count += 1; day = Calendar.current.date(byAdding: .day, value: -1, to: day) ?? day
            }
            return ("\(count) days", "Consecutive days with a completed workout")
        case .vitals:
            return ("Apple Health is off", "Steps and resting heart rate are unavailable while access is disabled")
        case .weeklyCalories:
            let values = NutritionHistorySeries.calories(from: state.nutrition.logs, since: weekStart())
            return (values.isEmpty ? "No food logged" : "\(Int(values.reduce(0) { $0 + $1.value } / Double(values.count))) kcal", "Daily average · \(values.count) logged days this week")
        case .fibre: return ("Fibre not tracked", "Food logs currently record calories, protein, carbs and fat")
        case .mealTiming: return ("\(state.nutrition.meals.count) meal slots", state.nutrition.meals.map(\.name).joined(separator: " · "))
        case .quickLog: return ("Log a meal", "Search, scan or use recent foods")
        case .bedtimeTarget: return ("\(state.checkins.sleepGoalMinutes / 60)h \(state.checkins.sleepGoalMinutes % 60)m", "Nightly sleep goal · record bedtime and wake time in Check-in")
        case .today: return ("\(DailyHomeMetrics(state: state).completedCount)/\(DailyHomeMetrics(state: state).eligibleCount) complete", "Sleep · Weight · Scheduled supplements")
        case .easyNext: return ("Review your nutrition", "Open Food for today’s meals and targets")
        }
    }

    @ViewBuilder var body: some View {
        if widget.kind == .restTimer {
            TimelineView(.periodic(from: .now, by: 1)) { _ in card }
        } else { card }
    }
    private var card: some View {
        VStack(alignment: .leading, spacing: widget.size == .small ? 6 : 8) {
            DashboardWidgetHeader(title: visibleHeaderTitle.prefix(1).uppercased() + visibleHeaderTitle.dropFirst().lowercased(), symbol: widget.kind.icon, palette: palette, section: widget.visualSection, compact: widget.size == .small)
            if widget.size == .medium {
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) { summaryValue; summaryDetail }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    detailVisual.frame(maxWidth: .infinity, maxHeight: .infinity)
                }.frame(maxHeight: .infinity)
            } else {
                summaryValue
                summaryDetail
                if widget.size == .large { detailVisual.frame(maxHeight: .infinity) }
            }
        }
        .padding(widget.size == .large ? 15 : widget.size == .small ? 10 : 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        // The selected theme owns material, edges and neutral typography.
        .background(DashboardWidgetMaterial(palette: palette, radius: themeTokens.cornerRadius, style: cardCornerStyle))
        .overlay(RoundedRectangle(cornerRadius: themeTokens.cornerRadius, style: cardCornerStyle).stroke(palette.borderColor.opacity(themeTokens.borderOpacity), lineWidth: 0.9))
        .shadow(color: .black.opacity(themeTokens.shadowOpacity), radius: themeTokens.cardShadowRadius, x: 0, y: 7)
        .contentShape(RoundedRectangle(cornerRadius: themeTokens.cornerRadius, style: cardCornerStyle))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(widget.variant ?? widget.kind.title), \(summary.0), \(summary.1). Open details.")
    }

    private var summaryValue: some View {
        Text(summary.0)
            .font(.system(size: widget.size == .small ? 19 : widget.size == .large ? 32 : 22, weight: .bold, design: palette.typography.displayDesign))
            .lineLimit(2).minimumScaleFactor(0.78).foregroundStyle(palette.textColor)
    }
    private var summaryDetail: some View {
        Text(summary.1).font(.system(size: widget.size == .small ? 10 : widget.size == .large ? 14 : 11, weight: .medium, design: palette.typography.displayDesign))
            .lineLimit(widget.size == .large ? 3 : 2).foregroundStyle(palette.mutedColor)
    }

    private var themeTokens: ThemeTokens { state.home.theme.tokens }
    private var cardCornerStyle: RoundedCornerStyle { state.home.theme == .defaultTheme ? .continuous : .circular }

    private var visibleHeaderTitle: String {
        if widget.variant == "Nutrition Today" { return "7-DAY CALORIES" }
        guard state.home.theme == .defaultTheme, widget.size == .small else {
            return widget.variant ?? widget.kind.title.uppercased()
        }
        if widget.variant == "Habits Streak" { return "HABITS" }
        if widget.variant == "Daily Check-in" { return "CHECK-IN" }
        return widget.variant ?? widget.kind.title.uppercased()
    }

    private var recordedSeries: [DailyHistoryPoint] {
        let cutoff = LocalDay.string(Calendar.current.date(byAdding: .day, value: [.sleepChart, .sleepConsistency].contains(widget.kind) ? -6 : -29, to: .now) ?? .now)
        switch widget.kind {
        case .sleepChart, .sleepConsistency, .lastNight:
            return Dictionary(grouping: state.checkins.sleep.filter { $0.deletedAt == nil && $0.wakeDate >= cutoff && (widget.kind == .sleepChart || !$0.isNap) }, by: \.wakeDate).map { DailyHistoryPoint(date: $0.key, value: Double($0.value.reduce(0) { $0 + $1.durationMinutes }) / 60) }.sorted { $0.date < $1.date }
        case .weight, .weightTrend, .graph, .compare:
            return state.checkins.weights.filter { $0.deletedAt == nil && $0.date >= cutoff }.map { DailyHistoryPoint(date: $0.date, value: weightValue($0.kilograms)) }.sorted { $0.date < $1.date }
        case .volumeTrend:
            return state.training.visibleCompletedSessions.filter { $0.localDate >= cutoff }.reduce(into: [String: Double]()) { totals, session in
                totals[session.localDate, default: 0] += session.exercises.filter { ($0.trackingMode ?? .weightAndReps) == .weightAndReps }.flatMap(\.sets).filter(\.completed).reduce(0) { $0 + ($1.weightKg ?? 0) * Double($1.reps) }
            }.map { DailyHistoryPoint(date: $0.key, value: $0.value) }.sorted { $0.date < $1.date }
        case .thisWeek, .trainingStreak:
            return Dictionary(grouping: state.training.visibleCompletedSessions.filter { $0.localDate >= weekStart() }, by: \.localDate).map { DailyHistoryPoint(date: $0.key, value: Double($0.value.count)) }.sorted { $0.date < $1.date }
        case .weeklyCalories: return NutritionHistorySeries.calories(from: state.nutrition.logs, since: weekStart())
        case .calories where widget.variant == "Nutrition Today": return NutritionHistorySeries.calories(from: state.nutrition.logs, since: LocalDay.string(Calendar.current.date(byAdding: .day, value: -6, to: .now) ?? .now))
        default: return []
        }
    }

    @ViewBuilder private var detailVisual: some View {
        if widget.kind == .lastNight, let record = state.checkins.sleep.filter({ $0.deletedAt == nil && !$0.isNap }).max(by: { $0.wakeDate < $1.wakeDate }) {
            VStack(spacing: 18) {
                HStack {
                    VStack(alignment: .leading, spacing: 7) { Label("Bedtime", systemImage: "moon"); Text(record.importedDurationOnly == true ? "Not recorded" : record.bedtime.formatted(date: .omitted, time: .shortened)).fontWeight(.semibold) }
                    Spacer()
                    VStack(alignment: .trailing, spacing: 7) { Label("Wake", systemImage: "sun.max"); Text(record.importedDurationOnly == true ? "Not recorded" : record.wakeTime.formatted(date: .omitted, time: .shortened)).fontWeight(.semibold) }
                }
                if let quality = record.qualityRating { Text("Quality · \(quality) / 5").foregroundStyle(palette.mutedColor) }
            }.font(.system(size: widget.size == .large ? 20 : 10)).frame(maxHeight: .infinity)
        } else if widget.kind == .water {
            let amount = state.nutrition.water.filter { $0.deletedAt == nil && $0.date == LocalDay.string() }.reduce(0) { $0 + $1.milliliters }
            let goal = state.nutrition.waterGoalMilliliters
            HStack(spacing: 20) {
                ZStack {
                    Circle().stroke(palette.trackColor, lineWidth: 9)
                    Circle().trim(from: 0, to: WidgetProgress.fraction(Double(amount), goal: goal.map(Double.init))).stroke(LogbookArea.hydration.accent(palette), style: StrokeStyle(lineWidth: 9, lineCap: .round)).rotationEffect(.degrees(-90)).opacity(amount > 0 && (goal ?? 0) > 0 ? 1 : 0)
                    Image(systemName: "drop.fill").font(.system(size: widget.size == .large ? 44 : 24)).foregroundStyle(LogbookArea.hydration.accent(palette))
                }.frame(width: widget.size == .large ? 130 : 54, height: widget.size == .large ? 130 : 54)
                Text(goal.map { "Daily goal\n\($0.formatted()) mL" } ?? "Set a hydration goal in Food").font(.system(size: widget.size == .large ? 18 : 11, weight: .semibold))
            }.frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if widget.kind == .macros || widget.kind == .protein {
            let totals = state.nutritionTotals(on: LocalDay.string())
            let goals = state.nutritionTargets(on: LocalDay.string())
            VStack(spacing: widget.size == .large ? 20 : 6) {
                nutritionProgressRow(title: "Protein", consumed: totals.protein ?? 0, goal: goals.protein, unit: "g", color: LogbookArea.food.accent(palette))
                if widget.kind == .macros {
                    nutritionProgressRow(title: "Carbs", consumed: totals.carbohydrates ?? 0, goal: goals.carbohydrates, unit: "g", color: LogbookArea.hydration.accent(palette))
                    nutritionProgressRow(title: "Fat", consumed: totals.fat ?? 0, goal: goals.fat, unit: "g", color: LogbookArea.recovery.accent(palette))
                }
            }.frame(maxHeight: .infinity)
        } else if widget.kind == .upcomingPlan || widget.kind == .workoutSplit {
            let ids = state.training.activeProgram?.templateIDs ?? []
            let cursor = state.training.activeProgram?.rotationIndex ?? 0
            VStack(alignment: .leading, spacing: 12) {
                ForEach(Array((0..<min(widget.size == .large ? 4 : 2, ids.count)).enumerated()), id: \.offset) { _, offset in
                    let id = ids[(cursor + offset) % ids.count]
                    if let workout = state.training.templates.first(where: { $0.id == id }) {
                        HStack { Text("\(((cursor + offset) % ids.count) + 1)").fontWeight(.bold).foregroundStyle(palette.accentColor); Text(workout.name).lineLimit(1); Spacer(); Text("\(workout.exercises.count) exercises").font(.caption).foregroundStyle(palette.mutedColor) }.font(.system(size: widget.size == .large ? 15 : 10))
                    }
                }
            }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        } else if widget.kind == .supplements {
            let metrics = DailyHomeMetrics(state: state)
            VStack(alignment: .leading, spacing: 10) {
                ForEach(metrics.dueSupplements.prefix(widget.size == .large ? 4 : 2)) { supplement in
                    let taken = state.checkins.doses.contains { $0.deletedAt == nil && $0.date == LocalDay.string() && $0.supplementID == supplement.id && $0.taken && $0.explicitlyMarked }
                    Label(supplement.name, systemImage: taken ? "checkmark.circle.fill" : "circle").foregroundStyle(taken ? LogbookArea.food.accent(palette) : palette.mutedColor).lineLimit(1)
                }
            }.font(.system(size: widget.size == .large ? 17 : 11)).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        } else if !recordedSeries.isEmpty {
            LogbookTrendChart(points: recordedSeries.compactMap { point in LocalDay.formatter.date(from: point.date).map { LogbookTrendPoint(date: $0, value: point.value) } }, title: widget.variant ?? widget.kind.title, unit: "", section: widget.visualSection, preferenceKey: "widget-\(widget.kind.rawValue)", allowsDrag: false, compact: true, filterRange: false)
                .chartXAxis(.hidden).chartYAxis(.hidden).accessibilityLabel("\(recordedSeries.count) recorded data points")
        } else if widget.kind == .muscleGroups {
            MuscleGroupGraphic(muscles: state.training.scheduledTemplate?.targetMuscles.map(\.rawValue) ?? [], accent: palette.graphicColor(.training))
        } else if widget.variant == "Calories & Protein Remaining", state.home.theme == .defaultTheme {
            CaloriesMacroVisual(state: state, palette: palette)
        } else if widget.variant == "Calories & Protein Remaining" {
            let totals = state.nutritionTotals(on: LocalDay.string())
            VStack(alignment: .leading, spacing: 9) {
                nutritionProgressRow(title: "Calories", consumed: totals.calories ?? 0, goal: state.nutrition.targets.calories, unit: "kcal", color: palette.accentColor)
                nutritionProgressRow(title: "Protein", consumed: totals.protein ?? 0, goal: state.nutrition.targets.protein, unit: "g", color: LogbookArea.food.accent(palette))
            }
        } else if widget.kind == .calories || widget.kind == .protein || widget.kind == .macros {
            let totals = state.nutritionTotals(on: LocalDay.string())
            HStack(alignment: .bottom, spacing: 7) {
                macroPill("Protein", value: totals.protein ?? 0, color: LogbookArea.food.accent(palette))
                macroPill("Carbs", value: totals.carbohydrates ?? 0, color: LogbookArea.hydration.accent(palette))
                macroPill("Fat", value: totals.fat ?? 0, color: LogbookArea.recovery.accent(palette))
            }
        } else { additionalDetailVisual }
    }

    @ViewBuilder private var additionalDetailVisual: some View {
        if widget.kind == .journal {
            let notes = state.training.visibleCompletedSessions.filter { !$0.notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.sorted { ($0.finishedAt ?? $0.startedAt) > ($1.finishedAt ?? $1.startedAt) }
            if let latest = notes.first {
                VStack(alignment: .leading, spacing: 10) {
                    Label(latest.templateName, systemImage: "quote.bubble").fontWeight(.semibold)
                    Text(latest.notes).lineLimit(widget.size == .large ? 6 : 2)
                }.font(.system(size: widget.size == .large ? 18 : 11)).foregroundStyle(palette.textColor)
            } else { openingIllustration(symbol: "text.bubble", action: "Open workout history") }
        } else if widget.kind == .lastWorkout, let last = state.training.visibleCompletedSessions.max(by: { ($0.finishedAt ?? $0.startedAt) < ($1.finishedAt ?? $1.startedAt) }) {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(last.exercises.prefix(widget.size == .large ? 4 : 2)) { exercise in
                    HStack { Text(exercise.name).lineLimit(1); Spacer(); Text("\(exercise.sets.filter(\.completed).count) sets").foregroundStyle(palette.mutedColor) }
                }
            }.font(.system(size: widget.size == .large ? 17 : 10)).foregroundStyle(palette.textColor)
        } else if widget.kind == .allTimeTotals {
            VStack(spacing: widget.size == .large ? 22 : 6) {
                detailMetric("Completed sets", value: "\(state.training.visibleCompletedSessions.flatMap(\.exercises).flatMap(\.sets).filter(\.completed).count)")
                detailMetric("Days with food logs", value: "\(Set(state.nutrition.logs.filter { $0.deletedAt == nil }.map(\.date)).count)")
                detailMetric("Weight check-ins", value: "\(state.checkins.weights.filter { $0.deletedAt == nil }.count)")
            }
        } else if widget.kind == .monthSummary || widget.kind == .mealTiming || widget.kind == .quickLog {
            VStack(spacing: widget.size == .large ? 18 : 6) {
                ForEach(state.nutrition.meals.prefix(widget.size == .large ? 5 : 2)) { meal in
                    let entries = state.nutrition.logs.filter { $0.deletedAt == nil && $0.mealID == meal.id && (widget.kind == .monthSummary ? $0.date.hasPrefix(String(LocalDay.string().prefix(7))) : $0.date == LocalDay.string()) }
                    detailMetric(meal.name, value: "\(entries.count) entries")
                }
            }
        } else if widget.kind == .today {
            let metrics = DailyHomeMetrics(state: state)
            VStack(alignment: .leading, spacing: widget.size == .large ? 22 : 6) {
                Label("Sleep", systemImage: metrics.sleep == nil ? "circle" : "checkmark.circle.fill")
                Label("Weight", systemImage: metrics.weight == nil ? "circle" : "checkmark.circle.fill")
                Label(metrics.dueSupplements.isEmpty ? "No supplements due" : "Supplements · \(metrics.takenSupplementCount)/\(metrics.dueSupplements.count)", systemImage: "pills")
            }.font(.system(size: widget.size == .large ? 20 : 11)).foregroundStyle(palette.textColor)
        } else if widget.kind == .milestones, let record = state.training.personalRecordEvents.max(by: { $0.date < $1.date }) {
            VStack(spacing: 12) {
                Image(systemName: "trophy.fill").font(.system(size: widget.size == .large ? 64 : 26)).foregroundStyle(palette.accentColor)
                Text(record.exerciseName).font(.system(size: widget.size == .large ? 22 : 12, weight: .semibold)).lineLimit(2)
                Text(record.date.formatted(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(palette.mutedColor)
            }
        } else if widget.kind == .workoutSplit || widget.kind == .calendarHeatmap {
            HStack(spacing: 6) {
                ForEach(0..<7, id: \.self) { index in
                    let done = hasWorkout(on: index - 6)
                    RoundedRectangle(cornerRadius: 4).fill(done ? palette.accentColor : palette.textColor.opacity(0.16)).frame(height: 9)
                }
            }
        } else {
            openingIllustration(symbol: widget.kind == .vitals ? "heart.slash" : widget.kind.icon, action: widget.kind.family == "Food" ? "Open Food" : widget.kind.family == "Body" ? "Open check-in" : widget.kind.family == "Training" ? "Open Training" : "Open history")
        }
    }

    private func detailMetric(_ title: String, value: String) -> some View {
        HStack {
            Text(title).lineLimit(1); Spacer(minLength: 4); Text(value).fontWeight(.semibold).lineLimit(1)
        }.font(.system(size: widget.size == .large ? 17 : 10)).foregroundStyle(palette.textColor)
    }
    private func openingIllustration(symbol: String, action: String) -> some View {
        VStack(spacing: widget.size == .large ? 18 : 6) {
            Image(systemName: symbol).font(.system(size: widget.size == .large ? 72 : 30, weight: .light)).foregroundStyle(palette.accentColor)
            Label(action, systemImage: "arrow.up.right").font(.system(size: widget.size == .large ? 15 : 10, weight: .semibold)).foregroundStyle(palette.textColor)
        }.frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func nutritionProgressRow(title: String, consumed: Double, goal: Double?, unit: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title).font(.system(size: widget.size == .large ? 17 : 11, weight: .semibold, design: palette.typography.displayDesign))
                Spacer(minLength: 4)
                if let goal {
                    Text("\(Int(consumed)) / \(Int(goal)) \(unit) · \(Int(max(0, goal - consumed))) left")
                        .font(.system(size: widget.size == .large ? 14 : 10, weight: .medium, design: palette.typography.displayDesign))
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                } else {
                    Text("Set target").font(.system(size: widget.size == .large ? 14 : 10, weight: .medium, design: palette.typography.displayDesign))
                }
            }
            .foregroundStyle(palette.textColor)
            if let goal, goal > 0 {
                ProgressView(value: min(1, consumed / goal)).tint(color)
            }
        }
    }

    private func macroPill(_ title: String, value: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Capsule().fill(color.opacity(0.9)).frame(height: 4)
            Text("\(Int(value)) g").font(.system(size: 11, weight: .bold, design: palette.typography.displayDesign)).foregroundStyle(palette.textColor)
            Text(title).font(.system(size: 9, weight: .medium)).foregroundStyle(palette.mutedColor)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func weekStart() -> String {
        let components = Calendar.current.dateComponents([.yearForWeekOfYear, .weekOfYear], from: .now)
        return LocalDay.string(Calendar.current.date(from: components) ?? .now)
    }

    private func hasWorkout(on offset: Int) -> Bool {
        guard let date = Calendar.current.date(byAdding: .day, value: offset, to: .now) else { return false }
        let day = LocalDay.string(date)
        return state.training.visibleCompletedSessions.contains { $0.localDate == day }
    }

    private func weightValue(_ kg: Double) -> Double { state.home.preferredWeightUnit == "lb" ? kg * 2.2046226218 : kg }
}

private enum FoodHomeTrend: String, CaseIterable, Identifiable {
    case calories, protein, carbs, fats
    var id: String { rawValue }
    var title: String {
        switch self {
        case .calories: "Calories"
        case .protein: "Protein"
        case .carbs: "Carbs"
        case .fats: "Fats"
        }
    }
    var unit: String { self == .calories ? "kcal" : "g" }
    func value(_ totals: NutritionTargets) -> Double? {
        switch self {
        case .calories: totals.calories
        case .protein: totals.protein
        case .carbs: totals.carbohydrates
        case .fats: totals.fat
        }
    }
}

private struct FoodHomeDay: Identifiable {
    var date: Date
    var key: String
    var value: NutritionTargets
    var targets: NutritionTargets
    var id: String { key }
}

private struct DefaultFoodHomeWidgetView: View {
    let widget: HomeWidget
    let palette: ThemePalette
    let state: LogbookState
    var availableHeight: CGFloat = 160
    let openFood: (FoodNavigationFocus) -> Void
    @EnvironmentObject private var store: LogbookStore
    @State private var trend: FoodHomeTrend = .calories

    private var today: String { LocalDay.string() }
    private var todayLogs: [FoodLog] { state.nutrition.logs.filter { $0.date == today && $0.deletedAt == nil } }
    private var todayWater: Int { state.nutrition.water.filter { $0.date == today && $0.deletedAt == nil }.reduce(0) { $0 + $1.milliliters } }
    private var todayTargets: NutritionTargets { state.nutritionTargets(on: today) }
    private var todayTotals: NutritionTargets { state.nutritionTotals(on: today) }
    private var waterGoal: Int? { state.nutrition.waterGoalMilliliters }
    private var days: [FoodHomeDay] {
        (0..<7).compactMap { offset in
            guard let date = Calendar.current.date(byAdding: .day, value: offset - 6, to: .now) else { return nil }
            let key = LocalDay.string(date)
            let dayLogs = state.nutrition.logs.filter { $0.date == key && $0.deletedAt == nil }
            let raw = state.nutritionTotals(on: key)
            let totals = NutritionTargets(
                calories: dayLogs.isEmpty ? nil : raw.calories,
                protein: dayLogs.isEmpty ? nil : raw.protein,
                carbohydrates: dayLogs.isEmpty ? nil : raw.carbohydrates,
                fat: dayLogs.isEmpty ? nil : raw.fat
            )
            return FoodHomeDay(date: date, key: key, value: totals, targets: state.nutritionTargets(on: key))
        }
    }
    private var trendDays: [FoodHomeDay] { days.filter { trend.value($0.value) != nil } }
    private var calorieAverage: Double? { average(days.compactMap { $0.value.calories }) }
    private var proteinAverage: Double? { average(days.compactMap { $0.value.protein }) }
    private var nutritionStreak: Int {
        state.nutritionOnTargetStreak()
    }
    private var easyNext: (title: String, reason: String, focus: FoodNavigationFocus?) {
        if todayTargets.calories == nil || todayTargets.protein == nil {
            return ("Set nutrition goals", "Choose calorie and protein targets", .targets)
        }
        if todayLogs.isEmpty { return ("Log your first meal", "Nothing has been recorded today", .addFood) }
        let proteinLeft = max(0, (todayTargets.protein ?? 0) - (todayTotals.protein ?? 0))
        if proteinLeft > 0 {
            return ("Add a protein source", "\(Int(proteinLeft)) g protein remaining", .addFood)
        }
        if let goal = todayTargets.carbohydrates, (todayTotals.carbohydrates ?? 0) < goal {
            return ("Log a balanced meal", "\(Int(goal - (todayTotals.carbohydrates ?? 0))) g carbs remaining", .addFood)
        }
        if let goal = todayTargets.fat, (todayTotals.fat ?? 0) < goal {
            return ("Log a balanced meal", "\(Int(goal - (todayTotals.fat ?? 0))) g fat remaining", .addFood)
        }
        if let goal = waterGoal, todayWater < goal {
            return ("Log water", "\(goal - todayWater) mL to your daily goal", .water)
        }
        if waterGoal == nil, todayWater == 0, Calendar.current.component(.hour, from: .now) >= 12 {
            return ("Log some water", "No water has been recorded today", .water)
        }
        if let calorieGoal = todayTargets.calories, (todayTotals.calories ?? 0) < calorieGoal * 0.95 {
            return ("Log a meal", "\(Int(calorieGoal - (todayTotals.calories ?? 0))) kcal to your target", .addFood)
        }
        if let calorieGoal = todayTargets.calories, (todayTotals.calories ?? 0) > calorieGoal * 1.05 {
            return ("Review today’s intake", "You are above the calorie target", .adherence)
        }
        return ("All caught up", "Your recorded goals are on track", nil)
    }

    var body: some View {
        Group {
            switch widget.kind {
            case .calories: trendsCard
            case .meals: mealsCard
            case .fibre: streakCard
            case .easyNext: easyNextCard
            default: EmptyView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(DashboardWidgetMaterial(palette: palette, radius: state.home.theme.tokens.cornerRadius))
        .overlay(RoundedRectangle(cornerRadius: state.home.theme.tokens.cornerRadius, style: .continuous).stroke(palette.borderColor.opacity(state.home.theme.tokens.borderOpacity), lineWidth: 0.9))
        .shadow(color: .black.opacity(state.home.theme.tokens.shadowOpacity), radius: state.home.theme.tokens.cardShadowRadius, x: 0, y: 7)
    }

    private var trendsCard: some View {
        VStack(alignment: .leading, spacing: 5) {
            header("7-DAY NUTRITION TRENDS", icon: "chart.bar.fill")
            Picker("Food trend metric", selection: $trend) {
                ForEach(FoodHomeTrend.allCases) { item in Text(item.title).tag(item) }
            }
            .pickerStyle(.segmented)
            .controlSize(.regular)
            .font(.system(size: 11, weight: .medium))
            .accessibilityIdentifier("food-home-trend-picker")
            trendChart.frame(maxHeight: .infinity).accessibilityIdentifier("food-home-seven-day-chart")
            HStack(spacing: 5) {
                Text("Avg \(average(trendDays.compactMap { trend.value($0.value) }).map { String(Int($0)) } ?? "—") \(trend == .calories ? "kcal" : "g")")
                Spacer(minLength: 1)
                Text("\(trend.title) · 7 days")
            }
            .font(.system(size: 11, weight: .medium))
            .foregroundStyle(palette.mutedColor)
            Divider().overlay(palette.mutedColor.opacity(0.25))
            HStack(spacing: 5) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("WATER · \(todayWater) / \(waterGoal.map { String($0) } ?? "—") mL")
                        .font(.system(size: 11, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.7)
                    if let waterGoal, waterGoal > 0 {
                        ProgressView(value: min(1, Double(todayWater) / Double(waterGoal))).tint(palette.semanticColor(.hydration))
                    }
                }
                Button {
                    store.addWater(250, date: today)
                } label: { Text("+250") }
                    .font(.system(size: 11, weight: .semibold))
                    .buttonStyle(.bordered).controlSize(.regular)
                    .accessibilityIdentifier("food-home-water-250")
                Button("Full log") { openFood(.water) }
                    .font(.system(size: 11, weight: .medium))
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("food-home-water-log")
            }
        }
        .padding(12)
    }

    @ViewBuilder private var trendChart: some View {
        if trendDays.isEmpty {
            VStack(spacing: 8) {
                Image(systemName: "chart.bar").font(.system(size: availableHeight < 280 ? 26 : 36))
                Text("No \(trend.title.lowercased()) recorded").font(.headline)
                Text("Log food to start your seven-day trend.").font(.caption)
                if let goal = trend.value(todayTargets) { Text("Daily target · \(Int(goal)) \(trend == .calories ? "kcal" : "g")").font(.caption.weight(.medium)) }
            }.foregroundStyle(palette.mutedColor).frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            LogbookTrendChart(points: days.compactMap { day in
                trend.value(day.value).map { LogbookTrendPoint(date: day.date, value: $0, goal: trend.value(day.targets)) }
            }, title: trend.title, unit: trend == .calories ? "kcal" : "g", section: trend == .carbs ? .training : trend == .fats ? .achievements : .food, preferenceKey: "home-nutrition", allowsDrag: false, compact: true, bars: true, filterRange: false)
            .accessibilityLabel("\(trend.title), last seven days. Dashed segments show each date’s saved target.")
        }
    }

    private var mealsCard: some View {
        VStack(alignment: .leading, spacing: availableHeight < 135 ? 3 : 6) {
            HStack {
                header("TODAY’S MEALS", icon: "fork.knife")
                Spacer(minLength: 2)
                Button("All") { openFood(.meals) }
                    .font(.system(size: 11, weight: .medium)).buttonStyle(.plain)
                    .accessibilityIdentifier("food-home-all-meals")
                Button { openFood(.addFood) } label: { Image(systemName: "plus.circle.fill").font(.system(size: 15)) }
                    .buttonStyle(.plain).accessibilityLabel("Add Food").accessibilityIdentifier("food-home-add")
            }
            ForEach(Array(state.nutrition.meals.prefix(widget.size == .large ? 5 : widget.size == .small ? 2 : 3).enumerated()), id: \.element.id) { index, meal in
                let entries = todayLogs.filter { $0.mealID == meal.id || $0.mealName == meal.name }
                Button { openFood(.meal(meal.id)) } label: {
                    HStack(spacing: 4) {
                        Text(meal.name.isEmpty ? "Meal \(index + 1)" : meal.name).lineLimit(1)
                        Spacer(minLength: 2)
                        Text("\(Int(entries.reduce(0) { $0 + $1.calories })) kcal · \(Int(entries.reduce(0) { $0 + $1.protein })) g P")
                            .lineLimit(1).minimumScaleFactor(0.75)
                        Image(systemName: "chevron.right").font(.system(size: 11, weight: .semibold))
                    }
                    .font(.system(size: widget.size == .large ? 16 : availableHeight < 135 ? 10 : 12, weight: .medium))
                    .frame(maxHeight: .infinity)
                    .foregroundStyle(palette.textColor)
                    .padding(.vertical, availableHeight < 135 ? 1 : 4)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("food-home-meal-\(meal.id.uuidString)")
                if index < min(2, state.nutrition.meals.count - 1) { Divider().overlay(palette.mutedColor.opacity(0.18)) }
            }
        }
        .padding(availableHeight < 135 ? 10 : 12)
    }

    private var streakCard: some View {
        Button { openFood(.adherence) } label: {
            VStack(alignment: .leading, spacing: 6) {
                header("NUTRITION STREAK", icon: "flame.fill")
                Text("\(nutritionStreak) day\(nutritionStreak == 1 ? "" : "s")")
                    .font(.system(size: widget.size == .large ? 44 : 28, weight: .semibold, design: palette.typography.displayDesign)).foregroundStyle(palette.textColor).lineLimit(1).minimumScaleFactor(0.7)
                HStack(spacing: 5) {
                    ForEach(days) { day in
                        VStack(spacing: 2) {
                            Circle().fill(adherenceColor(state.nutritionAdherence(on: day.key))).frame(maxWidth: .infinity).frame(height: widget.size == .large ? 28 : 14)
                                .overlay(Circle().stroke(palette.mutedColor.opacity(0.2), lineWidth: 0.5))
                            Text(day.date.formatted(.dateTime.weekday(.narrow)))
                                .font(.system(size: 11, weight: .medium)).foregroundStyle(palette.mutedColor)
                        }
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("\(day.date.formatted(.dateTime.weekday(.wide))), \(adherenceText(state.nutritionAdherence(on: day.key)))")
                    }
                }
                if widget.size == .large {
                    Text("The last seven days").font(.headline).foregroundStyle(palette.textColor)
                    Text("Unlogged days and days without targets are neutral. Recorded days reflect your saved calorie and protein goals.").font(.subheadline).foregroundStyle(palette.mutedColor)
                }
                Text("View adherence history")
                    .font(.system(size: 11, weight: .medium)).foregroundStyle(palette.mutedColor).lineLimit(1).minimumScaleFactor(0.75)
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .padding(11)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("food-home-nutrition-streak")
    }

    private var easyNextCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            header("EASY NEXT", icon: "sparkles")
            if widget.size == .large { Image(systemName: easyNext.focus == .water ? "drop.fill" : easyNext.focus == nil ? "checkmark.circle" : "fork.knife").font(.system(size: 46)).foregroundStyle(LogbookArea.food.accent(palette)).padding(.vertical, 8) }
            Text(easyNext.title)
                .font(.system(size: widget.size == .large ? 26 : widget.size == .medium ? 20 : 15, weight: .semibold, design: palette.typography.displayDesign)).foregroundStyle(palette.textColor).lineLimit(2).minimumScaleFactor(0.75)
            Text(easyNext.reason)
                .font(.system(size: widget.size == .large ? 16 : 11, weight: .medium)).foregroundStyle(palette.mutedColor).lineLimit(2).minimumScaleFactor(0.75)
            Spacer(minLength: 0)
            if let destination = easyNext.focus {
                Button {
                    if destination == .water { store.addWater(250, date: today) }
                    else { openFood(destination) }
                } label: {
                    Label(destination == .water ? "Log +250 mL" : (destination == .targets ? "Set targets" : (destination == .adherence ? "Review" : "Add Food")), systemImage: destination == .water ? "drop.fill" : "arrow.right")
                        .font(.system(size: 11, weight: .semibold))
                        .lineLimit(1).minimumScaleFactor(0.7)
                }
                .buttonStyle(.plain)
                .frame(minHeight: widget.size == .large ? 44 : 24)
                .accessibilityIdentifier("food-home-easy-next-action")
            }
        }
        .padding(11)
        .accessibilityElement(children: .contain)
    }

    private func header(_ title: String, icon: String) -> some View {
        DashboardWidgetHeader(title: title.prefix(1).uppercased() + title.dropFirst().lowercased(), symbol: icon, palette: palette, section: widget.visualSection, compact: widget.size == .small)
    }

    private func average(_ values: [Double]) -> Double? {
        guard !values.isEmpty else { return nil }
        return values.reduce(0, +) / Double(values.count)
    }

    private func adherenceColor(_ status: LogbookState.NutritionAdherence) -> Color {
        switch status {
        case .onTarget: .green
        case .belowGoal: .orange
        case .aboveGoal: .red
        case .unlogged, .noTargets: palette.mutedColor.opacity(0.35)
        }
    }

    private func adherenceText(_ status: LogbookState.NutritionAdherence) -> String {
        switch status {
        case .onTarget: "On target"
        case .belowGoal: "Below target"
        case .aboveGoal: "Above target"
        case .unlogged: "Unlogged"
        case .noTargets: "No targets"
        }
    }
}

private struct CaloriesMacroVisual: View {
    let state: LogbookState
    let palette: ThemePalette

    private var totals: NutritionTargets { state.nutritionTotals(on: LocalDay.string()) }
    private var calorieGoal: Double? { state.nutrition.targets.calories }
    private var calorieCount: Double { totals.calories ?? 0 }
    private var caloriesLeft: Int { Int(max(0, (calorieGoal ?? 0) - calorieCount)) }

    var body: some View {
        HStack(spacing: 10) {
            VStack(spacing: 3) {
                ZStack {
                    Circle().stroke(palette.trackColor, lineWidth: 6)
                    Circle()
                        .trim(from: 0, to: calorieGoal.map { $0 > 0 ? min(1, calorieCount / $0) : 0 } ?? 0)
                        .stroke(palette.accentColor, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                        .rotationEffect(.degrees(-90)).opacity(WidgetProgress.fraction(calorieCount, goal: calorieGoal) > 0 ? 1 : 0)
                    VStack(spacing: 0) {
                        Text(calorieGoal == nil ? "—" : "\(caloriesLeft)")
                            .font(.system(size: 12, weight: .bold, design: palette.typography.displayDesign))
                            .lineLimit(1).minimumScaleFactor(0.65)
                        Text("kcal left").font(.system(size: 7, weight: .medium, design: palette.typography.displayDesign))
                    }
                    .foregroundStyle(palette.textColor)
                }
                .frame(width: 82, height: 82)
                Text(calorieGoal.map { "\(Int(calorieCount))/\(Int($0)) kcal" } ?? "Set calorie goal")
                    .font(.system(size: 7.5, weight: .medium, design: palette.typography.displayDesign))
                    .foregroundStyle(palette.mutedColor)
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
            VStack(spacing: 6) {
                macroRow("Protein", consumed: totals.protein ?? 0, goal: state.nutrition.targets.protein, unit: "g", color: LogbookArea.food.accent(palette))
                macroRow("Carbs", consumed: totals.carbohydrates ?? 0, goal: state.nutrition.targets.carbohydrates, unit: "g", color: LogbookArea.hydration.accent(palette))
                macroRow("Fat", consumed: totals.fat ?? 0, goal: state.nutrition.targets.fat, unit: "g", color: LogbookArea.recovery.accent(palette))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottomTrailing) {
            Label("View Food", systemImage: "chevron.right")
                .font(.system(size: 11, weight: .semibold, design: palette.typography.displayDesign))
                .foregroundStyle(palette.accentColor)
                .padding(.top, 2)
                .accessibilityLabel("View Food")
        }
    }

    private func macroRow(_ name: String, consumed: Double, goal: Double?, unit: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 2) {
                Text(name).font(.system(size: 11, weight: .semibold, design: palette.typography.displayDesign))
                Spacer(minLength: 1)
                Text(goal.map { "\(Int(consumed))/\(Int($0)) \(unit) · \(Int(max(0, $0 - consumed))) left" } ?? "\(Int(consumed)) \(unit) · Set goal")
                    .font(.system(size: 7.5, weight: .medium, design: palette.typography.displayDesign))
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
            .foregroundStyle(palette.textColor)
            ProgressView(value: goal.flatMap { $0 > 0 ? min(1, consumed / $0) : nil } ?? 0)
                .tint(color)
                .accessibilityLabel("\(name), \(Int(consumed)) of \(Int(goal ?? 0)) \(unit)")
        }
    }
}

private struct WidgetPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.scaleEffect(configuration.isPressed ? 0.975 : 1).animation(.spring(response: 0.22, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

struct ThemeBackdrop: View {
    let theme: LogbookTheme
    var body: some View {
        let tokens = theme.tokens
        GeometryReader { proxy in
            ZStack {
                tokens.backgroundBase
                if theme == .midnightGlass { MidnightGlassWallpaper() }
                else { Image(tokens.backgroundAsset)
                    .resizable()
                    .scaledToFill()
                    .frame(width: LayoutDimension.nonnegative(proxy.size.width), height: LayoutDimension.nonnegative(proxy.size.height))
                    .clipped()
                    .overlay(alignment: .top) {
                        if theme.palette.surfaceTreatment.isCinematic {
                            let headerShade: Color = theme.palette.light && !theme.palette.usesLightWallpaperHeader ? .white : .black
                            let shade = theme.collection == .performance ? 0.30 : theme.palette.surfaceTreatment.headerShadeOpacity
                            LinearGradient(stops: [
                                .init(color: headerShade.opacity(0.15), location: 0),
                                .init(color: headerShade.opacity(shade), location: 0.075),
                                .init(color: headerShade.opacity(shade), location: 0.16),
                                .init(color: .clear, location: 0.30)
                            ], startPoint: .top, endPoint: .bottom)
                        }
                    }
                    .overlay {
                        LinearGradient(
                            colors: [Color.black.opacity(theme == .defaultTheme ? 0.02 : theme.palette.light ? 0.04 : 0.06), Color.black.opacity(theme == .defaultTheme ? 0.08 : theme.palette.light ? 0.10 : 0.16)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }
                }
                }
                .overlay {
                    if theme.palette.needsWallpaperControlProtection {
                        LinearGradient(stops: [
                            .init(color: Color(hex: theme.palette.surface).opacity(0.65), location: 0),
                            .init(color: Color(hex: theme.palette.surface).opacity(0.58), location: 0.035),
                            .init(color: .clear, location: 0.075)
                        ], startPoint: .top, endPoint: .bottom)
                    }
                }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }
}

struct LogbookDock: View {
    @EnvironmentObject private var store: LogbookStore
    @Binding var path: [LogbookRoute]
    let tokens: ThemeTokens
    let isDefault: Bool
    private let items: [(LogbookRoute, String, String)] = [
        (.training, "Training", "dumbbell.fill"), (.food, "Food", "fork.knife"), (.history, "History", "chart.bar.fill"), (.checkins, "Sleep", "moon.fill"), (.settings, "Settings", "gearshape.fill")
    ]
    private func selected(_ route: LogbookRoute) -> Bool {
        guard let first = path.first else { return false }
        if case .historyDate = first { return route == .history }
        return first == route
    }
    private func accent(_ route: LogbookRoute) -> Color {
        let palette = store.state.home.theme.palette
        switch route {
        case .training: return palette.semanticColor(.training)
        case .food: return palette.semanticColor(.food)
        case .history, .historyDate: return palette.semanticColor(.progress)
        case .checkins: return palette.semanticColor(.sleep)
        case .settings: return palette.accentColor
        }
    }
    var body: some View {
        HStack(spacing: 0) {
            ForEach(items, id: \.0) { item in
                Button {
                    if selected(item.0) { path = [] }
                    else {
                        if item.0 == .checkins { store.focusCheckIn(.sleep) }
                        path = [item.0]
                    }
                } label: {
                    let selected = selected(item.0)
                    VStack(spacing: 4) {
                        Image(systemName: item.2).font(.system(size: 16, weight: .semibold)).frame(height: 18)
                        Text(item.1).font(.system(size: 9, weight: .semibold, design: store.state.home.theme.palette.typography.bodyDesign)).lineLimit(1)
                    }
                    .foregroundStyle(selected ? accent(item.0) : store.state.home.theme.palette.mutedColor)
                    .frame(maxWidth: .infinity).padding(.vertical, isDefault ? 7 : 9)
                    .background {
                        if selected {
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(accent(item.0).opacity(0.14))
                                .padding(.horizontal, 2)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(item.1) tab")
                .accessibilityAddTraits(selected(item.0) ? .isSelected : [])
                .accessibilityHint(selected(item.0) ? "Return to Home" : "Open \(item.1)")
            }
        }
        .padding(.horizontal, 5)
        .background(tokens.surfaceTint.opacity(tokens.cardOpacity), in: Capsule())
        .overlay(Capsule().stroke(.white.opacity(0.38), lineWidth: 0.8))
        .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 6)
    }
}

struct HomeEditorScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    @State private var selectedPageID: UUID?
    @State private var showGallery = false
    @State private var newPageName = ""
    @State private var showTidyConfirmation = false
    @State private var tidyPages: [HomePage] = []
    @State private var tidyMoveCount = 0

    var body: some View {
        NavigationStack {
            List {
                Section("Pages") {
                    ForEach(store.state.home.pages) { page in
                        HStack {
                            TextField("Page name", text: Binding(
                                get: { page.name },
                                set: { store.renameHomePage(page.id, name: $0) }
                            ))
                            .textInputAutocapitalization(.words)
                            .onTapGesture { selectedPageID = page.id }
                            Spacer()
                            if selectedPageID == page.id { Image(systemName: "checkmark.circle.fill").foregroundStyle(.blue) }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture { selectedPageID = page.id }
                        .logbookCardRow(store.state.home.theme.palette)
                    }
                    .onMove { source, destination in
                        var pages = store.state.home.pages
                        pages.move(fromOffsets: source, toOffset: destination)
                        store.setHomePages(pages)
                    }
                    HStack {
                        TextField("New page name", text: $newPageName)
                            .submitLabel(.done).onSubmit(addPage)
                        Button("Add", action: addPage)
                        .buttonStyle(.borderless)
                        .disabled(store.state.home.pages.count >= 40)
                    }
                    if let page = selectedPage {
                        Button("Remove \(page.name) page", role: .destructive) { store.deleteHomePage(page.id); selectedPageID = store.state.home.pages.first?.id }
                            .disabled(store.state.home.pages.count <= 1)
                    }
                }
                Section("Layout") {
                    Text("Four rows, two columns. Large widgets take two rows. Empty space is kept until you move or remove a widget.")
                        .font(.footnote).foregroundStyle(.secondary)
                    Button("Preview Smart Tidy") { previewSmartTidy() }
                    Button("Undo last layout change") { store.undoHomeLayout() }
                        .disabled(store.state.home.undoPages == nil)
                }
            }
            .environment(\.editMode, .constant(.active))
            .navigationTitle("Manage Pages")
            .logbookPageStyle(.progress)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } } }
            .sheet(isPresented: $showGallery) {
                WidgetGalleryScreen(pageID: selectedPageID)
                    .presentationDetents([.large]).presentationDragIndicator(.visible)
            }
            .confirmationDialog("Apply Smart Tidy?", isPresented: $showTidyConfirmation, titleVisibility: .visible) {
                Button("Apply Smart Tidy") { store.setHomePages(tidyPages) }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("This will move \(tidyMoveCount) widget\(tidyMoveCount == 1 ? "" : "s") to fill open positions. You can undo the layout afterward.")
            }
            .onAppear { selectedPageID = selectedPageID ?? store.state.home.pages.first?.id }
        }
    }

    private func addPage() {
        guard store.state.home.pages.count < 40 else { return }
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        store.addHomePage(name: newPageName.isEmpty ? "New Page" : newPageName)
        selectedPageID = store.state.home.pages.last?.id
        newPageName = ""
    }

    private var selectedPage: HomePage? { store.state.home.pages.first(where: { $0.id == selectedPageID }) }

    private func previewSmartTidy() {
        guard let page = selectedPage else { return }
        let ordered = page.widgets.sorted { $0.row == $1.row ? $0.column < $1.column : $0.row < $1.row }
        var packedPages = [HomePage(id: page.id, name: page.name, widgets: [])]
        for original in ordered {
            var item = original
            let columns = item.size == .small ? 1 : 2
            let rows = item.size == .large ? 2 : 1
            var didPlace = false
            for pageIndex in packedPages.indices where !didPlace {
                for row in 0...(4 - rows) {
                    for column in 0...(2 - columns) {
                        if fits(item, row: row, column: column, beside: packedPages[pageIndex].widgets) {
                            item.row = row
                            item.column = column
                            packedPages[pageIndex].widgets.append(item)
                            didPlace = true
                            break
                        }
                    }
                    if didPlace { break }
                }
            }
            if !didPlace {
                var overflow = HomePage(name: "\(page.name) \(packedPages.count + 1)", widgets: [])
                for row in 0...(4 - rows) {
                    for column in 0...(2 - columns) {
                        if fits(item, row: row, column: column, beside: overflow.widgets) {
                            item.row = row
                            item.column = column
                            overflow.widgets.append(item)
                            didPlace = true
                            break
                        }
                    }
                    if didPlace { break }
                }
                guard didPlace else { return }
                packedPages.append(overflow)
            }
        }
        var pages = store.state.home.pages
        guard let index = pages.firstIndex(where: { $0.id == page.id }) else { return }
        let originalPositions = Dictionary(uniqueKeysWithValues: page.widgets.map { ($0.id, ($0.row, $0.column)) })
        let packedWidgets = packedPages.flatMap(\.widgets)
        tidyMoveCount = packedWidgets.filter { item in
            guard let old = originalPositions[item.id] else { return true }
            let pageChanged = packedPages.first(where: { $0.widgets.contains(where: { $0.id == item.id }) })?.id != page.id
            return old.0 != item.row || old.1 != item.column || pageChanged
        }.count
        pages[index] = packedPages[0]
        if packedPages.count > 1 { pages.insert(contentsOf: packedPages.dropFirst(), at: index + 1) }
        tidyPages = pages
        showTidyConfirmation = true
    }

    private func fits(_ item: HomeWidget, row: Int, column: Int, beside existing: [HomeWidget]) -> Bool {
        let width = item.size == .small ? 1 : 2
        let height = item.size == .large ? 2 : 1
        for r in row..<(row + height) {
            for c in column..<(column + width) {
                if existing.contains(where: { other in
                    let otherWidth = other.size == .small ? 1 : 2
                    let otherHeight = other.size == .large ? 2 : 1
                    return r >= other.row && r < other.row + otherHeight && c >= other.column && c < other.column + otherWidth
                }) { return false }
            }
        }
        return true
    }
}

struct WidgetGalleryScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    let pageID: UUID?
    @State private var search = ""
    @State private var family = "All"
    @State private var selection: WidgetKind?
    @State private var selectedVariant: String?
    @State private var nutritionVisualization: NutritionVisualization = .calorieRing
    @State private var size: WidgetSize = .medium
    @State private var errorMessage: String?
    private var matches: [WidgetKind] {
        WidgetKind.allCases.filter { $0 != .calendarHeatmap && (family == "All" || $0.family == family) && (search.isEmpty || $0.title.localizedCaseInsensitiveContains(search)) }
    }
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    LogbookSearchControl(text: $search, placeholder: "Find a widget")
                    if search.isEmpty {
                        Text("Choose your widgets").font(.largeTitle.bold())
                        Text("Live widgets from your Logbook. Adding a widget never changes its underlying records.").foregroundStyle(.secondary)
                        Picker("Category", selection: $family) { ForEach(["All", "Food", "Training", "Body", "History", "Home"], id: \.self) { Text($0).tag($0) } }.pickerStyle(.menu)
                    }
                    if family == "All" || family == "Home" {
                        Text("Dashboard favourites").font(.title2.bold())
                        ForEach(HomeState.defaultPages.flatMap(\.widgets).filter { $0.variant != nil && (search.isEmpty || ($0.variant ?? "").localizedCaseInsensitiveContains(search)) }) { preset in
                            Button {
                                selectedVariant = preset.variant; size = preset.size; selection = preset.kind
                            } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: preset.kind.icon).font(.title2)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(preset.variant == "Nutrition Today" ? "7-Day Nutrition Trends" : preset.variant ?? preset.kind.title).font(.headline)
                                        Text("\(preset.kind.family) · Live dashboard layout").font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer(); Image(systemName: "chevron.right")
                                }.padding(16).background(LogbookPanel(palette: store.state.home.theme.palette))
                            }.buttonStyle(.plain).accessibilityIdentifier("gallery-preset-\(preset.variant ?? preset.kind.rawValue)")
                        }
                    }
                    Text("All widgets").font(.title2.bold())
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        ForEach(matches) { kind in
                            Button { selectedVariant = nil; selection = kind } label: {
                                VStack(alignment: .leading, spacing: 10) {
                                    Image(systemName: kind.icon).font(.system(size: 32)).foregroundStyle(store.state.home.theme.palette.accentColor).frame(height: 46)
                                    Text(kind.title).font(.headline).multilineTextAlignment(.leading)
                                    Text("\(kind.family) · Live summary").font(.caption).foregroundStyle(.secondary)
                                }.padding(16).frame(maxWidth: .infinity, minHeight: 142, alignment: .topLeading).background(LogbookPanel(palette: store.state.home.theme.palette))
                            }.buttonStyle(.plain).accessibilityIdentifier("gallery-\(kind.rawValue)")
                        }
                    }
                }.padding(20)
            }
            .logbookPageStyle(.progress)
            .navigationTitle("Widget Gallery").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } }
                ToolbarItem(placement: .topBarLeading) { NavigationLink("Pages & Layout", destination: HomeEditorScreen()) }
            }
            .sheet(item: $selection) { kind in
                NavigationStack {
                    GeometryReader { geometry in
                        ScrollView {
                            VStack(spacing: 18) {
                                Text(selectedVariant == "Nutrition Today" ? "7-Day Nutrition Trends" : selectedVariant ?? kind.title).font(.title.bold())
                                Text("\(kind.family) summary from your current records. Swipe to compare sizes.").font(.subheadline).foregroundStyle(.secondary)
                                if kind == .calories && selectedVariant != "Nutrition Today" {
                                    Picker("Nutrition visualization", selection: $nutritionVisualization) { ForEach(NutritionVisualization.allCases) { Text($0.title).tag($0) } }.pickerStyle(.menu)
                                }
                                TabView(selection: $size) {
                                    ForEach(WidgetSize.allCases) { previewSize in
                                        let width = previewSize == .small ? min(185, (geometry.size.width - 49) / 2) : geometry.size.width - 40
                                        let height: CGFloat = previewSize == .large ? 340 : 166
                                        VStack(spacing: 12) {
                                            SharedHomeWidgetView(widget: HomeWidget(kind: kind, size: previewSize, row: 0, column: 0, variant: selectedVariant, nutritionVisualization: nutritionVisualization), width: width, height: height, editing: false)
                                                .frame(width: width, height: height).allowsHitTesting(false).accessibilityHidden(true)
                                            Text(previewSize.title).font(.headline)
                                        }.frame(maxWidth: .infinity, maxHeight: .infinity).tag(previewSize)
                                    }
                                }.tabViewStyle(.page).frame(height: 405).accessibilityIdentifier("gallery-size-previews")
                            }.padding(20)
                        }
                    }
                    .safeAreaInset(edge: .bottom) {
                        VStack(spacing: 10) {
                            Text("Add to \(store.state.home.pages.first(where: { $0.id == pageID })?.name ?? "selected page")").font(.subheadline)
                            Button { add(kind) } label: { Label("Add Widget", systemImage: "plus").font(.headline).frame(maxWidth: .infinity).padding(16) }
                                .buttonStyle(.borderedProminent).foregroundStyle(LogbookArea.progress.onAccent(store.state.home.theme.palette)).disabled(pageID == nil).accessibilityIdentifier("gallery-add-widget")
                        }.padding(16).background(.ultraThinMaterial)
                    }.logbookPageStyle(.progress)
                    .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Back") { selection = nil } } }
                    .alert("Not enough room", isPresented: Binding(get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) { Button("OK", role: .cancel) { errorMessage = nil } } message: { Text(errorMessage ?? "") }
                }
            }
        }
    }
    private func add(_ kind: WidgetKind) {
        guard let pageID else { return }
        guard store.addHomeWidget(kind, size: size, pageID: pageID, variant: selectedVariant, nutritionVisualization: nutritionVisualization) else {
            errorMessage = "This page has no open position for a \(size.title.lowercased()) widget. Choose a smaller size or make space in Home editing mode. Your widgets were kept."
            return
        }
        dismiss()
    }
}
