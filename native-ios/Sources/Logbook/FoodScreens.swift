import Charts
import SwiftUI

private enum FoodEntryMode: String { case search, recent, personal, scan, manual }
private enum FoodPresentedSheet: Identifiable {
    case addFood(mode: FoodEntryMode, meal: MealSlot, date: String)
    case quickLogging(meal: MealSlot, date: String)
    case quantity(food: FoodDefinition, meal: MealSlot, date: String)
    case library(meal: MealSlot, date: String)
    case manageMeals
    case targets(date: String)
    case copyMeals(date: String)
    case recipeBuilder
    case editRecipe(FoodRecipe)
    case waterGoal
    case waterEntry(date: String)

    var id: String {
        switch self {
        case .addFood(let mode, let meal, let date): "add-\(mode.rawValue)-\(meal.id)-\(date)"
        case .quickLogging(let meal, let date): "quick-\(meal.id)-\(date)"
        case .quantity(let food, let meal, let date): "quantity-\(food.id)-\(meal.id)-\(date)"
        case .library(let meal, let date): "library-\(meal.id)-\(date)"
        case .manageMeals: "manage-meals"
        case .targets(let date): "targets-\(date)"
        case .copyMeals(let date): "copy-\(date)"
        case .recipeBuilder: "recipe-builder"
        case .editRecipe(let recipe): "edit-recipe-\(recipe.id)"
        case .waterGoal: "water-goal"
        case .waterEntry(let date): "water-entry-\(date)"
        }
    }
}
private enum FoodTrendMetric: String, CaseIterable, Identifiable, Hashable {
    case calories, protein, carbohydrates, fat
    var id: String { rawValue }
    var title: String {
        switch self {
        case .calories: "Calories"
        case .protein: "Protein"
        case .carbohydrates: "Carbs"
        case .fat: "Fats"
        }
    }
    var unit: String { self == .calories ? "kcal" : "g" }
    func value(in totals: NutritionTargets) -> Double? {
        switch self {
        case .calories: totals.calories
        case .protein: totals.protein
        case .carbohydrates: totals.carbohydrates
        case .fat: totals.fat
        }
    }
}

struct FoodScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @State private var selectedDate = Calendar.current.startOfDay(for: .now)
    @State private var selectedMealID: UUID?
    @State private var expandedMealIDs = Set<UUID>()
    @State private var trendMetric: FoodTrendMetric = .calories
    @State private var addFoodMenu = false
    @State private var presentedSheet: FoodPresentedSheet?
    @State private var renameMealID: UUID?
    @State private var showingFoodHistory = false
    @State private var showingHydration = false
    @State private var mealNameDraft = ""
    @State private var undoFoodID: UUID?
    @State private var deletionReceipt: LogbookStore.FoodDeletionReceipt?
    @State private var pendingMealDeletion: MealSlot?
    @State private var restoredFoodIDs = Set<UUID>()
    @State private var showTools = false
    @State private var quickQuery = ""

    init(initialDate: Date = .now) {
        _selectedDate = State(initialValue: Calendar.current.startOfDay(for: initialDate))
    }

    private var dateKey: String { LocalDay.string(selectedDate) }
    private var selectedDateBinding: Binding<Date> {
        Binding(
            get: { selectedDate },
            set: { selectedDate = Calendar.current.startOfDay(for: $0) }
        )
    }
    private var logs: [FoodLog] { store.state.nutrition.logs.filter { $0.date == dateKey && $0.deletedAt == nil } }
    private var totals: NutritionTargets { store.state.nutritionTotals(on: dateKey) }
    private var targets: NutritionTargets { store.state.nutritionTargets(on: dateKey) }
    private var waterLogs: [WaterLog] { store.state.nutrition.water.filter { $0.date == dateKey && $0.deletedAt == nil }.sorted { $0.createdAt > $1.createdAt } }
    private var waterTotal: Int { waterLogs.reduce(0) { $0 + $1.milliliters } }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Image("nutrition-journal").resizable().scaledToFill().frame(height: 112).clipped().clipShape(RoundedRectangle(cornerRadius: 22)).accessibilityHidden(true)
                    nutritionSummarySection
                    HStack { Image(systemName: "magnifyingglass"); TextField("Find a saved food", text: $quickQuery).textInputAutocapitalization(.never).autocorrectionDisabled().accessibilityIdentifier("nutrition-quick-search") }.padding(14).background(LogbookPanel(palette: store.state.home.theme.palette, radius: 14))
                    quickLogSection
                    mealsSection
                    removedMealFoodSection
                    VStack(alignment: .leading, spacing: 18) {
                        hydrationSection
                    }.padding(16).background(LogbookPanel(palette: store.state.home.theme.palette, radius: 20))
                    VStack(alignment: .leading, spacing: 14) {
                        nutritionTrendsSection
                        Button { showingFoodHistory = true } label: {
                            HStack { Label("Food history", systemImage: "clock.arrow.circlepath"); Spacer(); Image(systemName: "chevron.right") }.frame(minHeight: 44)
                        }.accessibilityIdentifier("food-history-link")
                    }.padding(16).background(LogbookPanel(palette: store.state.home.theme.palette, radius: 20))
                    Button { presentedSheet = .library(meal: currentMeal, date: dateKey) } label: {
                        HStack {
                            Label("Food Library", systemImage: "books.vertical")
                            Spacer()
                            Image(systemName: "chevron.right")
                        }.font(.headline).frame(maxWidth: .infinity, minHeight: 44).padding(16).contentShape(Rectangle())
                    }.buttonStyle(.plain).background(LogbookPanel(palette: store.state.home.theme.palette, radius: 20))
                        .accessibilityIdentifier("food-full-library")
                    foodToolsSection.padding(16).background(LogbookPanel(palette: store.state.home.theme.palette, radius: 20))
                }.padding(16)
            }
            .navigationTitle("Nutrition")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Menu {
                Button("Nutrition targets") { presentedSheet = .targets(date: dateKey) }.accessibilityIdentifier("food-targets")
                Button("Manage meals") { presentedSheet = .manageMeals }
                Button("Copy previous meals") { presentedSheet = .copyMeals(date: dateKey) }
                Button("My Foods") { presentFoodEntry(.personal) }.accessibilityIdentifier("food-library-personal")
                Button("Create custom food") { presentFoodEntry(.manual) }
            } label: { Image(systemName: "ellipsis.circle") }.accessibilityLabel("Nutrition options") } }
            .onChange(of: store.state.nutrition.logs.filter { $0.deletedAt == nil }.map(\.id)) { old, new in
                let added = Set(new).subtracting(old).subtracting(restoredFoodIDs)
                restoredFoodIDs = []
                if let log = logs.filter({ added.contains($0.id) }).max(by: { $0.confirmedAt < $1.confirmedAt }) { undoFoodID = log.id }
            }
            .onChange(of: selectedDate) { _, _ in undoFoodID = nil; deletionReceipt = nil }
            .task(id: undoFoodID) {
                guard let id = undoFoodID else { return }
                do { try await Task.sleep(for: .seconds(8)) } catch { return }
                if undoFoodID == id { undoFoodID = nil }
            }
            .safeAreaInset(edge: .bottom) {
                if let receipt = deletionReceipt {
                    HStack {
                        Text("\(receipt.logs.count) food entries deleted")
                        Spacer()
                        Button("Undo") {
                            restoredFoodIDs = Set(receipt.logs.map(\.id))
                            if store.undoFoodDeletion(receipt) { deletionReceipt = nil }
                            else { restoredFoodIDs = [] }
                        }
                        Button("Dismiss", systemImage: "xmark") { deletionReceipt = nil }.labelStyle(.iconOnly)
                    }.padding().background(.regularMaterial)
                } else if let id = undoFoodID {
                    HStack { Text("Food added"); Spacer(); Button("Undo") { store.deleteFoodLog(id); undoFoodID = nil }; Button("Dismiss", systemImage: "xmark") { undoFoodID = nil }.labelStyle(.iconOnly) }.padding().background(.regularMaterial)
                }
            }

        .logbookPageStyle(.food)
            .navigationDestination(isPresented: $showingFoodHistory) { FoodHistoryScreen() }
            .navigationDestination(isPresented: $showingHydration) { HydrationJournalScreen() }
            .onAppear { expandedMealIDs.formUnion(store.state.nutrition.meals.map(\.id)); applyPendingFoodFocus(using: proxy) }
            .onChange(of: store.foodNavigationFocus) { _, _ in applyPendingFoodFocus(using: proxy) }
        }
        .confirmationDialog("Delete logged meal?", isPresented: Binding(get: { pendingMealDeletion != nil }, set: { if !$0 { pendingMealDeletion = nil } }), titleVisibility: .visible) {
            if let meal = pendingMealDeletion {
                Button("Delete food in \(meal.name)", role: .destructive) {
                    deletionReceipt = store.deleteLoggedMeal(meal.id, on: dateKey)
                    undoFoodID = nil
                    pendingMealDeletion = nil
                }
            }
            Button("Cancel", role: .cancel) { pendingMealDeletion = nil }
        } message: { Text("Removes this meal’s food entries for \(dateKey) and recalculates totals. Other dates and your meal template are preserved. You can undo this deletion.") }
        .confirmationDialog("Add Food", isPresented: $addFoodMenu, titleVisibility: .visible) {
                Button("Search Foods") { presentFoodEntry(.search) }
                    .accessibilityIdentifier("food-option-search")
                Button("Scan Barcode") { presentFoodEntry(.scan) }
                    .accessibilityIdentifier("food-option-scan")
                Button("Manual Entry") { presentFoodEntry(.manual) }
                    .accessibilityIdentifier("food-option-manual")
                Button("Recent Foods") { presentFoodEntry(.recent) }
                    .accessibilityIdentifier("food-option-recent")
                Button("Cancel", role: .cancel) {}
            } message: { Text("Search Foods, Scan Barcode, Manual Entry, or Recent Foods") }
            .sheet(item: $presentedSheet) { sheet in
                Group {
                    switch sheet {
                    case .addFood(let mode, let meal, let date):
                        FoodAddFlowScreen(mode: mode, meal: meal, date: date).presentationDetents([.large])
                    case .quickLogging(let meal, let date): FoodQuickLoggingSheet(meal: meal, date: date)
                    case .quantity(let food, let meal, let date): FoodQuantityConfirmationScreen(food: food, meal: meal, date: date).presentationDetents([.medium, .large])
                    case .library(let meal, let date): FoodLibraryScreen(meal: meal, date: date)
                    case .manageMeals: MealManagementScreen()
                    case .targets(let date):
                        NutritionTargetsScreen(effectiveDate: date).presentationDetents([.medium, .large])
                    case .copyMeals(let date):
                        CopyMealsScreen(destinationDate: date).presentationDetents([.medium, .large])
                    case .recipeBuilder:
                        RecipeEditorScreen().presentationDetents([.large])
                    case .editRecipe(let recipe):
                        RecipeEditorScreen(recipe: recipe).presentationDetents([.large])
                    case .waterGoal:
                        WaterGoalScreen().presentationDetents([.medium])
                    case .waterEntry(let date):
                        WaterEntryScreen(date: date).presentationDetents([.medium, .large])
                    }
                }
                .presentationDragIndicator(.visible)
            }
            .alert("Rename meal", isPresented: Binding(get: { renameMealID != nil }, set: { if !$0 { renameMealID = nil } })) {
                TextField("Meal name", text: $mealNameDraft)
                Button("Save") { if let renameMealID { store.renameMeal(renameMealID, name: mealNameDraft) }; renameMealID = nil }
                Button("Cancel", role: .cancel) { renameMealID = nil }
            } message: { Text("Past food entries keep the meal name recorded when they were logged.") }
    }

    private func applyPendingFoodFocus(using proxy: ScrollViewProxy) {
        guard let focus = store.consumeFoodNavigationFocus() else { return }
        switch focus {
        case .meal(let id):
            selectedDate = Calendar.current.startOfDay(for: .now)
            selectedMealID = id
            expandedMealIDs.insert(id)
            DispatchQueue.main.async { withAnimation { proxy.scrollTo("food-meal-\(id.uuidString)", anchor: .center) } }
        case .meals:
            selectedDate = Calendar.current.startOfDay(for: .now)
            DispatchQueue.main.async { withAnimation { proxy.scrollTo("food-meals", anchor: .center) } }
        case .addFood:
            selectedDate = Calendar.current.startOfDay(for: .now)
            selectedMealID = suggestedMealID
            presentedSheet = .quickLogging(meal: currentMeal, date: dateKey)
        case .water:
            selectedDate = Calendar.current.startOfDay(for: .now)
            showingHydration = true
        case .adherence:
            showTools = true
            DispatchQueue.main.async { withAnimation { proxy.scrollTo("food-trends", anchor: .center) } }
        case .targets:
            selectedDate = Calendar.current.startOfDay(for: .now)
            presentedSheet = .targets(date: dateKey)
        }
    }

    private var nutritionSummarySection: some View {
        let palette = store.state.home.theme.palette
        return Section {
            VStack(spacing: 18) {
                HStack(spacing: 18) {
                    Button { shiftDay(-1) } label: {
                        Image(systemName: "chevron.left").frame(width: 44, height: 44).contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityLabel("Previous food day").accessibilityIdentifier("food-day-previous")
                    DatePicker("Choose Food Log date", selection: selectedDateBinding, displayedComponents: .date)
                        .datePickerStyle(.compact).labelsHidden().accessibilityIdentifier("food-day-picker")
                    Button { shiftDay(1) } label: {
                        Image(systemName: "chevron.right").frame(width: 44, height: 44).contentShape(Rectangle())
                    }.buttonStyle(.plain).accessibilityLabel("Next food day").accessibilityIdentifier("food-day-next")
                }.frame(maxWidth: .infinity)
                HStack(spacing: 18) {
                    VStack(spacing: 8) {
                        ZStack {
                            Circle().stroke(palette.trackColor, lineWidth: 9)
                            Circle().trim(from: 0, to: ratio(totals.calories, targets.calories))
                                .stroke(LogbookArea.food.accent(palette), style: StrokeStyle(lineWidth: 9, lineCap: .round))
                                .rotationEffect(.degrees(-90))
                            VStack(spacing: 3) {
                                Text("\(Int(totals.calories ?? 0))").font(.system(size: 26, weight: .bold, design: store.state.home.theme.palette.typography.displayDesign)).minimumScaleFactor(0.7)
                                    .accessibilityIdentifier("food-calories-total")
                                Text(targets.calories.map { "/ \(Int($0)) kcal" } ?? "kcal logged").font(.caption2)
                            }.padding(10).accessibilityElement(children: .contain)
                        }.accessibilityElement(children: .contain).frame(width: 106, height: 106)
                        Text(targets.calories.map { "\(remaining($0, totals.calories)) kcal left" } ?? "No calorie target")
                            .font(.caption2).foregroundStyle(palette.mutedColor)
                    }
                    VStack(spacing: 10) {
                        MacroTile(name: "Protein", value: totals.protein ?? 0, goal: targets.protein, color: LogbookArea.food.accent(palette))
                        MacroTile(name: "Carbs", value: totals.carbohydrates ?? 0, goal: targets.carbohydrates, color: LogbookArea.hydration.accent(palette))
                        MacroTile(name: "Fat", value: totals.fat ?? 0, goal: targets.fat, color: LogbookArea.recovery.accent(palette))
                    }
                    .accessibilityElement(children: .contain)
                    .accessibilityIdentifier("food-macro-swipe-area")
                }
                .contentShape(Rectangle())
                .simultaneousGesture(DragGesture(minimumDistance: 24).onEnded { value in
                    guard abs(value.translation.width) > abs(value.translation.height) * 1.4 else { return }
                    shiftDay(value.translation.width < 0 ? 1 : -1)
                })
                Text(dateKey).font(.caption).foregroundStyle(palette.mutedColor)
                    .id("food-date-key-\(dateKey)").accessibilityIdentifier("food-date-key")
            }.logbookCardRow(palette)
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) { quickFoodActions }
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) { quickFoodActions }
            }.listRowBackground(Color.clear).listRowSeparator(.hidden)
            Button { presentFoodEntry(.manual) } label: {
                Label("Create custom food", systemImage: "square.and.pencil")
                    .font(.headline).frame(maxWidth: .infinity, minHeight: 44)
            }.buttonStyle(.bordered).accessibilityIdentifier("food-create-custom")
        } header: {
            HStack {
                Text(selectedDate.formatted(date: .complete, time: .omitted))

            }
        }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity)).id("food-nutrition-summary-\(dateKey)")
    }

    @ViewBuilder private var quickFoodActions: some View {
        quickAction("Add Food", symbol: "plus", mode: .search)
        quickAction("Scan", symbol: "barcode.viewfinder", mode: .scan)

    }
    private func quickAction(_ title: String, symbol: String, mode: FoodEntryMode) -> some View {
        Button { if mode == .search { presentedSheet = .quickLogging(meal: currentMeal, date: dateKey) } else { presentFoodEntry(mode) } } label: {
            VStack(spacing: 6) { Image(systemName: symbol); Text(title).font(.caption.weight(.semibold)) }
                .frame(maxWidth: .infinity, minHeight: 58).padding(.horizontal, 5)
                .foregroundStyle(mode == .search ? store.state.home.theme.palette.onAccentColor : store.state.home.theme.palette.textColor)
                .background(mode == .search ? store.state.home.theme.palette.accentColor : store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity), in: RoundedRectangle(cornerRadius: 16))
                .contentShape(Rectangle())
        }.buttonStyle(.plain).accessibilityIdentifier(mode == .search ? "food-add-food" : "food-quick-\(mode.rawValue)")
    }

    private var quickLogFoods: [FoodDefinition] {
        if !quickQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return Array(store.state.nutrition.foods.filter { $0.archivedAt == nil && $0.name.localizedCaseInsensitiveContains(quickQuery) }.prefix(12)) }
        let active = store.state.nutrition.logs.filter { $0.deletedAt == nil }.sorted { $0.confirmedAt > $1.confirmedAt }
        let counts = Dictionary(grouping: active, by: \.foodID).mapValues(\.count)
        var seen = Set<String>()
        let recent = active.compactMap { log -> String? in seen.insert(log.foodID).inserted ? log.foodID : nil }
        let frequent = counts.keys.sorted { counts[$0] == counts[$1] ? $0 < $1 : (counts[$0] ?? 0) > (counts[$1] ?? 0) }
        seen = []
        return (Array(recent.prefix(4)) + frequent + recent).compactMap { id in
            guard seen.insert(id).inserted else { return nil }
            return store.state.nutrition.foods.first { $0.id == id && $0.archivedAt == nil }
        }.prefix(8).map { $0 }
    }
    private var quickLogSection: some View {
        JournalCard(title: "Quick add · recent foods", symbol: "clock.arrow.circlepath", area: .food) {
            if quickLogFoods.isEmpty { Text("Your recently logged foods will appear here.").foregroundStyle(.secondary) }
            ForEach(quickLogFoods) { food in
                HStack {
                    Image(systemName: "fork.knife").foregroundStyle(LogbookArea.food.accent(store.state.home.theme.palette))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(food.name).font(.headline)
                        Text("\(food.basisAmount.formatted()) \(FoodPortionUnit.label(food.basisUnit)) · \(Int(food.calories)) kcal").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button { presentedSheet = .quantity(food: food, meal: currentMeal, date: dateKey) } label: { Image(systemName: "plus.circle.fill").font(.title).frame(width: 44, height: 44) }.accessibilityLabel("Choose amount of \(food.name)").accessibilityIdentifier("food-quick-quantity-\(food.id)")
                }
            }
        }
    }

    private var mealsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Meals").font(.headline)
                Spacer()
                Button("Manage") { presentedSheet = .manageMeals }
                    .buttonStyle(.bordered).frame(minWidth: 64, minHeight: 44)
                    .accessibilityIdentifier("food-manage-meals")
            }
            ForEach(store.state.nutrition.meals) { meal in mealRow(meal) }
        }.id("food-meals")
    }

    @ViewBuilder private var removedMealFoodSection: some View {
        let activeIDs = Set(store.state.nutrition.meals.map(\.id))
        let retained = logs.filter { !activeIDs.contains($0.mealID) }
        if !retained.isEmpty {
            Section("Logged food from removed meals") {
                ForEach(retained) { log in foodEntryRow(log, allowsMove: true) }
                Text("Entries from archived meal templates. Edit, move or delete these entries without changing other dates.").font(.footnote).foregroundStyle(.secondary)
            }
        }
    }

    private func foodEntryRow(_ log: FoodLog, allowsMove: Bool) -> some View {
        HStack {
            NavigationLink(destination: FoodLogEditorScreen(logID: log.id)) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(log.foodName)
                    Text("\(format(log.quantity)) \(log.unit) · \(Int(log.calories)) kcal · \(Int(log.protein)) g protein")
                        .font(.caption).foregroundStyle(.secondary)
                }.frame(maxWidth: .infinity, alignment: .leading)
            }.accessibilityIdentifier(allowsMove ? "retained-meal-food-\(log.id.uuidString)" : "food-log-\(log.id.uuidString)")
            Menu {
                NavigationLink("Edit quantity or details", destination: FoodLogEditorScreen(logID: log.id))
                if allowsMove {
                    Menu("Move to meal") {
                        ForEach(store.state.nutrition.meals) { meal in
                            Button(meal.name) { _ = store.moveFoodEntry(log.id, on: dateKey, to: meal.id) }
                        }
                    }
                }
                Button("Delete entry", systemImage: "trash", role: .destructive) {
                    deletionReceipt = store.deleteFoodEntries([log.id], on: dateKey)
                    undoFoodID = nil
                }
            } label: { Image(systemName: "ellipsis.circle").frame(width: 44, height: 44) }
                .accessibilityLabel("Actions for \(log.foodName)")
                .accessibilityIdentifier("food-entry-actions-\(log.id.uuidString)")
        }
    }

    private func mealRow(_ meal: MealSlot) -> some View {
        let mealLogs = logs.filter { $0.mealID == meal.id }
        return DisclosureGroup(isExpanded: Binding(
            get: { expandedMealIDs.contains(meal.id) },
            set: { isExpanded in
                if isExpanded { expandedMealIDs.insert(meal.id) }
                else { expandedMealIDs.remove(meal.id) }
            }
        )) {
            if mealLogs.isEmpty { Text("Nothing logged yet.").font(.caption).foregroundStyle(.secondary) }
            ForEach(mealLogs) { log in foodEntryRow(log, allowsMove: false) }
            if !mealLogs.isEmpty {
                Button("Delete logged meal", systemImage: "trash", role: .destructive) { pendingMealDeletion = meal }
                    .frame(minHeight: 44).accessibilityIdentifier("delete-logged-meal-\(meal.id.uuidString)")
            }
            Button {
                selectedMealID = meal.id
                presentFoodEntry(.search)
            } label: { Label("Add to Meal", systemImage: "plus") }
                .accessibilityIdentifier("add-to-meal-\(meal.id.uuidString)")
                .accessibilityLabel("Add food to \(meal.name)")
        } label: {
            HStack {
                Image(systemName: "fork.knife.circle.fill").font(.system(size: 28)).foregroundStyle(LogbookArea.food.accent(store.state.home.theme.palette))
                Text(meal.name).font(.title3.bold())
                Spacer()
                VStack(alignment: .trailing, spacing: 3) {
                    Text("\(mealLogs.count) items · \(Int(mealLogs.reduce(0) { $0 + $1.calories })) kcal")
                    Text("P \(Int(mealLogs.reduce(0) { $0 + $1.protein })) · C \(Int(mealLogs.reduce(0) { $0 + $1.carbohydrates })) · F \(Int(mealLogs.reduce(0) { $0 + $1.fat })) g")
                }.font(.caption).foregroundStyle(.secondary)
            }
        }
        .logbookCardRow(store.state.home.theme.palette)
        .id("food-meal-\(meal.id.uuidString)")
        .contextMenu {
            if let previous = store.state.nutrition.logs.filter({ $0.deletedAt == nil && $0.mealID == meal.id && $0.date < dateKey }).map(\.date).max() {
                Button("Repeat meal from \(previous)", systemImage: "arrow.clockwise") { _ = store.copyMeals(from: previous, to: dateKey, mealName: meal.name, replaceMatchingMeals: false) }
            }
            Button("Rename meal", systemImage: "pencil") {
                renameMealID = meal.id
                mealNameDraft = meal.name
            }
        }
    }

    private var hydrationSection: some View {
        Section {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Water").font(.headline)
                    Text("\(waterTotal) mL" + (store.state.nutrition.waterGoalMilliliters.map { " of \($0) mL" } ?? " logged"))
                        .font(.caption).foregroundStyle(.secondary).accessibilityIdentifier("food-water-total")
                }
                Spacer()
                ForEach([250, 500, 750], id: \.self) { amount in
                    Button("+\(amount)") { store.addWater(amount, date: dateKey) }
                        .buttonStyle(.bordered).controlSize(.small).accessibilityIdentifier("water-quick-\(amount)")
                }
            }
            Button("Add custom amount…") { presentedSheet = .waterEntry(date: dateKey) }
                .accessibilityIdentifier("water-custom-entry")
            if let goal = store.state.nutrition.waterGoalMilliliters {
                ProgressView(value: min(1, Double(waterTotal) / Double(max(1, goal))))
            }
            ForEach(waterLogs) { log in
                NavigationLink(destination: WaterLogEditorScreen(logID: log.id)) {
                    LabeledContent("\(log.milliliters) mL", value: log.createdAt.formatted(date: .omitted, time: .shortened))
                }
                .accessibilityIdentifier("water-history-\(log.id.uuidString)")
            }
            Button("Water goal…") { presentedSheet = .waterGoal }.accessibilityIdentifier("water-goal-edit")
        } header: { Text("Hydration") }
            .listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
            .id("food-hydration")
    }

    private var nutritionTrendsSection: some View {
        let days = lastSevenDays(endingAt: selectedDate)
        let calorieAverage = average(days.compactMap { $0.value.calories })
        let proteinAverage = average(days.compactMap { $0.value.protein })
        return Section {
            Picker("Nutrition trend", selection: $trendMetric) {
                ForEach(FoodTrendMetric.allCases) { metric in Text(metric.title).tag(metric) }
            }
            .pickerStyle(.segmented)
            .accessibilityIdentifier("food-trend-metric")
            NavigationLink("Explore nutrition trends", destination: NutritionTrendsScreen(date: selectedDate)).accessibilityIdentifier("nutrition-explore-trends")
            LogbookTrendChart(points: days.compactMap { item in
                trendMetric.value(in: item.value).map { LogbookTrendPoint(date: item.date, value: $0, goal: trendMetric.value(in: store.state.nutritionTargets(on: item.key))) }
            }, title: trendMetric.title, unit: trendMetric.unit, section: .food, preferenceKey: "food-\(trendMetric.rawValue)", compact: true, bars: true, filterRange: false).frame(height: 150)
            .accessibilityIdentifier("food-seven-day-chart")
            .accessibilityLabel("\(trendMetric.title) over the last seven days")
            HStack {
                Text("Logged-day avg · \(calorieAverage.map(format) ?? "—") kcal")
                    .accessibilityIdentifier("food-average-calories")
                Spacer(minLength: 8)
                Text("Protein avg · \(proteinAverage.map(format) ?? "—") g")
                    .accessibilityIdentifier("food-average-protein")
            }
            .font(.caption)
            ForEach(days, id: \.key) { item in
                HStack {
                    Text(item.date.formatted(.dateTime.weekday(.abbreviated).day()))
                    Spacer()
                    Text(trendMetric.value(in: item.value).map { "\(Int($0)) \(trendMetric.unit)" } ?? "No log")
                    Text(adherenceLabel(store.state.nutritionAdherence(on: item.key)))
                        .foregroundStyle(adherenceColor(store.state.nutritionAdherence(on: item.key)))
                        .frame(width: 92, alignment: .trailing)
                }
                .font(.caption)
            }
        } header: { Text("Nutrition trends · 7 days") }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
            .id("food-trends")
    }

    private var foodToolsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Food tools").font(.headline)
            NavigationLink("Recently Deleted") { RecentlyDeletedFoodScreen() }.accessibilityIdentifier("food-recently-deleted-link")
            Button { presentedSheet = .copyMeals(date: dateKey) } label: { Label("Copy meals or day…", systemImage: "doc.on.doc") }
                .accessibilityIdentifier("food-copy-meals")
            Button { presentedSheet = .recipeBuilder } label: { Label("Create recipe", systemImage: "book.closed") }
                .accessibilityIdentifier("food-create-recipe")
            if let recipes = store.state.nutrition.recipes?.filter({ $0.deletedAt == nil }), !recipes.isEmpty {
                ForEach(recipes) { recipe in recipeRow(recipe) }
            }
        }.buttonStyle(.borderless)
    }

    private func recipeRow(_ recipe: FoodRecipe) -> some View {
        Button {
            selectedMealID = suggestedMealID
            presentedSheet = .quantity(food: store.foodDefinition(for: recipe), meal: currentMeal, date: dateKey)
        } label: {
            HStack {
                Label("Log \(recipe.name)", systemImage: "book.closed.fill")
                Spacer()
                Text("\(Int(store.foodDefinition(for: recipe).calories)) kcal / \(recipe.yieldUnit.dropLast())")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .accessibilityIdentifier("log-recipe-\(recipe.id)")
        .contextMenu {
            Button("Edit recipe", systemImage: "pencil") { presentedSheet = .editRecipe(recipe) }
            Button("Delete recipe", systemImage: "trash", role: .destructive) { store.deleteRecipe(recipe.id) }
        }
    }

    private var currentMeal: MealSlot {
        store.state.nutrition.meals.first(where: { $0.id == (selectedMealID ?? suggestedMealID) }) ?? store.state.nutrition.meals.first ?? MealSlot(name: store.nextMealName)
    }
    private func presentFoodEntry(_ mode: FoodEntryMode) {
        presentedSheet = .addFood(mode: mode, meal: currentMeal, date: dateKey)
    }
    private var suggestedMealID: UUID? {
        guard !store.state.nutrition.meals.isEmpty else { return nil }
        let hour = Calendar.current.component(.hour, from: .now)
        let index = hour < 11 ? 0 : (hour < 16 ? 1 : 2)
        return store.state.nutrition.meals[min(index, store.state.nutrition.meals.count - 1)].id
    }
    private func shiftDay(_ amount: Int) {
        var calendar = Calendar.autoupdatingCurrent
        calendar.timeZone = .autoupdatingCurrent
        let dayStart = calendar.startOfDay(for: selectedDate)
        if let date = calendar.date(byAdding: .day, value: amount, to: dayStart) {
            selectedDate = calendar.startOfDay(for: date)
        }
    }
    private func ratio(_ value: Double?, _ goal: Double?) -> Double {
        guard let goal, goal.isFinite, goal > 0 else { return 0 }
        return min(1, max(0, (value ?? 0) / goal))
    }
    private func remaining(_ goal: Double?, _ value: Double?) -> Int { max(0, Int((goal ?? 0) - (value ?? 0))) }
    private func format(_ value: Double) -> String { value.formatted(.number.precision(.fractionLength(0...2))) }
    private func average(_ values: [Double]) -> Double? {
        guard !values.isEmpty else { return nil }
        return values.reduce(0, +) / Double(values.count)
    }
    private func lastSevenDays(endingAt end: Date) -> [(key: String, date: Date, value: NutritionTargets)] {
        (0..<7).compactMap { offset in
            guard let date = Calendar.current.date(byAdding: .day, value: offset - 6, to: end) else { return nil }
            let key = LocalDay.string(date)
            guard store.state.nutrition.logs.contains(where: { $0.deletedAt == nil && $0.date == key }) else { return nil }
            return (key, date, store.state.nutritionTotals(on: key))
        }
    }
}

private func adherenceLabel(_ value: LogbookState.NutritionAdherence) -> String {
    switch value {
    case .unlogged: "Not logged"
    case .noTargets: "No targets"
    case .belowGoal: "Below goal"
    case .aboveGoal: "Above goal"
    case .onTarget: "On target"
    }
}

private func adherenceColor(_ value: LogbookState.NutritionAdherence) -> Color {
    switch value {
    case .unlogged, .noTargets: .secondary
    case .belowGoal, .aboveGoal: .orange
    case .onTarget: .green
    }
}

private struct MacroTile: View {
    let name: String
    let value: Double
    let goal: Double?
    let color: Color
    @EnvironmentObject private var store: LogbookStore
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Text(name).font(.caption.weight(.semibold)).foregroundStyle(color)
                Spacer(minLength: 2)
                Text("\(Int(value)) / \(goal.map { "\(Int($0)) g" } ?? "—")")
                    .font(.system(size: 12, weight: .semibold, design: store.state.home.theme.palette.typography.displayDesign)).monospacedDigit()
                    .lineLimit(1).minimumScaleFactor(0.75)
            }
            GeometryReader { geometry in
                Capsule().fill(store.state.home.theme.palette.trackColor)
                if let goal, goal > 0 {
                    Capsule().fill(color).frame(width: geometry.size.width * min(1, max(0, value / goal)))
                }
            }.frame(height: 5)
        }.padding(.vertical, 5).frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

}

struct FoodLoggingRequest: Identifiable {
    let id = UUID()
    let meal: MealSlot
    let date: String
}

/// Shared, date-bound logging flow. Selecting a food never writes a food log.
struct FoodQuickLoggingSheet: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State var meal: MealSlot
    let date: String
    @State private var selectedFood: FoodDefinition?
    @State private var recentOnly = false
    @State private var frequentOnly = false
    @State private var library = "all"
    @State private var showCreate = false
    @State private var showScan = false
    @State private var undoID: UUID?
    @State private var title = "Add Food"

    var body: some View {
        NavigationStack {
            Group {
                if let food = selectedFood {
                    FoodQuantityConfirmationScreen(food: food, meal: meal, date: date, embedded: true, onConfirmed: {
                        undoID = store.state.nutrition.logs.last(where: { $0.foodID == food.id && $0.mealID == meal.id && $0.date == date && $0.deletedAt == nil })?.id
                        selectedFood = nil
                    }, onCancel: { selectedFood = nil })
                } else {
                    VStack(spacing: 0) {
                        HStack {
                            Picker("Meal", selection: $meal) {
                                ForEach(store.state.nutrition.meals.isEmpty ? [meal] : store.state.nutrition.meals) { Text($0.name).tag($0) }
                            }.accessibilityIdentifier("food-quick-meal-\(meal.id.uuidString)")
                            Spacer()
                            Text(date).font(.caption).foregroundStyle(.secondary)
                        }.padding(.horizontal)
                        Picker("Food library", selection: $library) {
                            Text("All foods").tag("all")
                            Text("Recent").tag("recent")
                            Text("Frequent").tag("frequent")
                        }.pickerStyle(.segmented).padding(.horizontal)
                            .onChange(of: library) { _, value in recentOnly = value == "recent"; frequentOnly = value == "frequent" }
                        HStack {
                            Button("Search", systemImage: "magnifyingglass") { recentOnly = false; frequentOnly = false; library = "all"; title = "Search Foods" }.accessibilityIdentifier("food-option-search")
                            Spacer(minLength: 2)
                            Button("Scan", systemImage: "barcode.viewfinder") { showScan = true }.accessibilityIdentifier("food-option-scan")
                            Spacer(minLength: 2)
                            Button("Create", systemImage: "plus.circle") { showCreate = true }.accessibilityIdentifier("food-option-manual")
                            Spacer(minLength: 2)
                            Button("Recent", systemImage: "clock") { recentOnly = true; frequentOnly = false; library = "recent"; title = "Recent Foods" }.accessibilityIdentifier("food-option-recent")
                        }.font(.caption).padding(.horizontal).padding(.top, 8)
                        FoodSearchScreen(recentOnly: recentOnly, frequentOnly: frequentOnly, onSelect: { selectedFood = $0 })
                    }
                    .navigationTitle(title)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            Menu {
                                Button("Create New Food", systemImage: "plus.circle") { showCreate = true }
                                    .accessibilityIdentifier("food-library-create-custom")
                                Button("Scan Barcode", systemImage: "barcode.viewfinder") { showScan = true }
                            } label: { Label("Add options", systemImage: "plus.circle") }
                        }
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .logbookPageStyle(.food)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() }.accessibilityIdentifier("food-add-done") } }
            .safeAreaInset(edge: .bottom) {
                if let undoID {
                    HStack {
                        Label("Food added", systemImage: "checkmark.circle")
                        Spacer()
                        Button("Undo") { store.deleteFoodLog(undoID); self.undoID = nil }
                            .accessibilityIdentifier("food-quick-undo")
                        Button("Dismiss", systemImage: "xmark") { self.undoID = nil }.labelStyle(.iconOnly)
                    }.padding().background(.regularMaterial)
                }
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: selectedFood?.id)
        .sensoryFeedback(.success, trigger: undoID) { _, value in value != nil }
        .task(id: undoID) {
            guard let id = undoID else { return }
            do { try await Task.sleep(for: .seconds(8)) } catch { return }
            if undoID == id { undoID = nil }
        }
        .sheet(isPresented: $showCreate) {
            ManualFoodEntryScreen(meal: meal, date: date, onCreated: { food in
                selectedFood = food
                showCreate = false
            })
        }
        .sheet(isPresented: $showScan) { FoodAddFlowScreen(mode: .scan, meal: meal, date: date) }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}

private struct FoodAddFlowScreen: View {
    let mode: FoodEntryMode
    let meal: MealSlot
    let date: String
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    @State private var selectedFood: FoodDefinition?
    @State private var showManual = false
    @State private var barcode = ""
    @State private var lookingUpBarcode = false
    @State private var errorMessage: String?
    @State private var cameraCode: String?

    var body: some View {
        Group {
            if mode == .manual {
                ManualFoodEntryScreen(meal: meal, date: date)
            } else {
                NavigationStack {
            Group {
                switch mode {
                case .search, .recent, .personal:
                    FoodSearchScreen(recentOnly: mode == .recent, personalOnly: mode == .personal, onSelect: { selectedFood = $0 })
                case .manual:
                    EmptyView()
                case .scan:
                    VStack(spacing: 16) {
                        if !ProcessInfo.processInfo.arguments.contains("--ui-testing") {
                            FoodBarcodeCamera { cameraCode = $0 }
                                .frame(maxWidth: .infinity, maxHeight: 360)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        } else {
                            ContentUnavailableView("Barcode scanner", systemImage: "barcode.viewfinder", description: Text("Camera scanning is represented by manual barcode entry in simulator tests."))
                                .frame(maxHeight: 240)
                        }
                        TextField("Enter barcode", text: $barcode).keyboardType(.numberPad)
                            .textFieldStyle(.roundedBorder).accessibilityIdentifier("barcode-entry")
                        Button(lookingUpBarcode ? "Looking up…" : "Look up barcode") { Task { await lookupBarcode(barcode) } }
                            .buttonStyle(.borderedProminent).foregroundStyle(LogbookArea.food.onAccent(store.state.home.theme.palette)).disabled(lookingUpBarcode || barcode.isEmpty)
                            .accessibilityIdentifier("barcode-lookup")
                        Button("Enter food manually") { showManual = true }.accessibilityIdentifier("barcode-manual-fallback")
                        if let errorMessage { Text(errorMessage).font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center) }
                    }
                    .padding()
                }
            }
            .navigationTitle(mode == .personal ? "My Foods" : (mode == .recent ? "Recent Foods" : (mode == .scan ? "Scan Barcode" : "Search Foods")))
        .logbookPageStyle(.food)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Create custom food", systemImage: "plus.circle") { showManual = true }
                        .accessibilityIdentifier("food-library-create-custom")
                }
                ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() }.accessibilityIdentifier("food-add-done") }
            }
            .sheet(item: $selectedFood) { food in
                FoodQuantityConfirmationScreen(food: food, meal: meal, date: date)
                    .presentationDetents([.medium, .large]).presentationDragIndicator(.visible)
            }
            .sheet(isPresented: $showManual) {
                ManualFoodEntryScreen(meal: meal, date: date).presentationDetents([.large]).presentationDragIndicator(.visible)
            }
            .onChange(of: cameraCode) { _, value in
                guard let value else { return }
                barcode = value
                Task { await lookupBarcode(value) }
            }
                }
            }
        }
    }

    @MainActor private func lookupBarcode(_ code: String) async {
        lookingUpBarcode = true
        errorMessage = nil
        defer { lookingUpBarcode = false }
        do {
            if let food = try await FoodCatalogService.shared.lookupBarcode(code) {
                store.cacheFoodDefinitions([food])
                selectedFood = food
            } else {
                errorMessage = "Barcode not found. Enter the food and label values manually; Logbook will not associate this barcode with your manual item."
                showManual = true
            }
        } catch {
            errorMessage = "Barcode lookup failed. Check your connection or enter the food manually. No barcode was saved."
        }
    }
}

private struct FoodSearchScreen: View {
    @EnvironmentObject private var store: LogbookStore
    let recentOnly: Bool
    var personalOnly = false
    var frequentOnly = false
    let onSelect: (FoodDefinition) -> Void
    @State private var query = ""
    @State private var favoriteOnly = false
    @State private var remoteFoods: [FoodDefinition] = []
    @State private var isSearching = false
    @State private var searchError: String?

    private var favorites: Set<String> { Set(store.state.nutrition.favoriteFoodIDs ?? []) }
    private var recentFoods: [FoodDefinition] {
        var seen = Set<String>()
        return store.state.nutrition.logs.filter { $0.deletedAt == nil }.sorted { $0.confirmedAt > $1.confirmedAt }.compactMap { log in
            guard seen.insert(log.foodID).inserted else { return nil }
            return store.state.nutrition.foods.first { $0.id == log.foodID }
        }
    }
    private var visibleFoods: [FoodDefinition] {
        let savedRecipes = (store.state.nutrition.recipes ?? []).filter { $0.deletedAt == nil }.map { store.foodDefinition(for: $0) }
        let searchableFoods = store.state.nutrition.foods.filter { $0.archivedAt == nil } + savedRecipes
        let frequency = Dictionary(grouping: store.state.nutrition.logs.filter { $0.deletedAt == nil }, by: \.foodID).mapValues(\.count)
        let frequent = searchableFoods.filter { (frequency[$0.id] ?? 0) > 0 }.sorted {
            let lhs = frequency[$0.id] ?? 0; let rhs = frequency[$1.id] ?? 0
            return lhs == rhs ? $0.name.localizedStandardCompare($1.name) == .orderedAscending : lhs > rhs
        }
        let local = (recentOnly ? recentFoods : frequentOnly ? frequent : searchableFoods).filter {
            (!personalOnly || $0.isPersonal == true) && (query.isEmpty || $0.name.localizedCaseInsensitiveContains(query) || ($0.barcode?.contains(query) ?? false))
        }
        let ranked = query.isEmpty && !personalOnly && !frequentOnly ? recentFoods + local : local
        let combined = ranked.filter { $0.archivedAt == nil } + (recentOnly || personalOnly || frequentOnly ? [] : remoteFoods)
        var seen = Set<String>()
        return combined.filter { food in
            seen.insert(food.id).inserted && (!favoriteOnly || favorites.contains(food.id))
        }
    }

    var body: some View {
        List {
            LogbookSearchControl(text: $query, placeholder: "Food or product name", onSubmit: { Task { await runSearch(query) } })
                .listRowBackground(Color.clear)
            if !recentOnly && !personalOnly {
                Toggle("Favorites only", isOn: $favoriteOnly).accessibilityIdentifier("food-favorites-filter")
            }
            if isSearching { ProgressView("Searching Canadian Nutrient File and Open Food Facts…") }
            if let searchError { Text(searchError).font(.footnote).foregroundStyle(.secondary) }
            Section(recentOnly ? "Recently logged" : frequentOnly ? "Frequently logged" : (favoriteOnly ? "Favorites" : "Foods")) {
                ForEach(visibleFoods) { food in
                    HStack(spacing: 10) {
                        Button { UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil); onSelect(food) } label: {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(food.name).font(.headline)
                                Text("\(food.calories.formatted(.number.precision(.fractionLength(0...2)))) kcal · \(food.protein.formatted(.number.precision(.fractionLength(0...2)))) g protein per \(food.basisAmount.formatted()) \(FoodPortionUnit.suffix(food.basisUnit))")
                                    .font(.caption).foregroundStyle(.secondary)
                                if let last = store.state.nutrition.logs.filter({ $0.foodID == food.id && $0.deletedAt == nil }).max(by: { $0.confirmedAt < $1.confirmedAt }) {
                                    Text("Last: \(last.quantity.formatted()) \(FoodPortionUnit.suffix(last.unit)) · \(last.calories.formatted(.number.precision(.fractionLength(0)))) kcal").font(.caption)
                                }
                                Text(food.source).font(.caption2).foregroundStyle(.tertiary)
                                if let sourceURL = food.sourceURL, let url = URL(string: sourceURL) {
                                    Link("View source", destination: url).font(.caption2)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("food-search-result-\(food.id)")
                        Button { onSelect(food) } label: { Image(systemName: "plus.circle.fill") }
                            .buttonStyle(.plain).accessibilityLabel("Choose quantity for \(food.name)")
                            .accessibilityIdentifier("food-search-plus-\(food.id)")
                        Button {
                            store.setFoodFavorite(food.id, isFavorite: !favorites.contains(food.id))
                        } label: {
                            Image(systemName: favorites.contains(food.id) ? "star.fill" : "star")
                                .foregroundStyle(favorites.contains(food.id) ? .yellow : .secondary)
                        }
                        .buttonStyle(.plain).accessibilityLabel(favorites.contains(food.id) ? "Remove favorite" : "Add favorite")
                        .accessibilityIdentifier("food-favorite-\(food.id)")
                    }
                }
                if visibleFoods.isEmpty && !isSearching {
                    ContentUnavailableView(recentOnly ? (query.isEmpty ? "No recent foods" : "No matching recent foods") : "No matching foods", systemImage: "fork.knife", description: Text(recentOnly ? (query.isEmpty ? "Logged foods are saved here for quick access." : "Try another name from your logged foods.") : "Search the local catalog and the Canadian Nutrient File / Open Food Facts, or use Manual Entry."))
                }
            }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
            if !recentOnly && query.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2 {
                Section {
                    Button {
                        Task { await runSearch(query) }
                    } label: {
                        Label("Search online providers", systemImage: "magnifyingglass")
                    }
                    .accessibilityIdentifier("food-search-online")
                } footer: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Search the Canadian Nutrient File and Open Food Facts. Requests run only when you submit, to respect provider limits.")
                        Text("Open Food Facts data is licensed under ODbL; attribution and share-alike terms apply to reused datasets. Imported results include source details.")
                            .font(.caption2)
                    }
                }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
            }
            if !recentOnly && !personalOnly {
                Section { Text("Canadian Nutrient File · Health Canada. Packaged-product data from Open Food Facts is community-contributed under its database license. Review provider values and verify the package label. Unverified portions are not offered as servings.").font(.caption2).foregroundStyle(.secondary) }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
            }
        }
    }

    @MainActor private func runSearch(_ value: String) async {
        remoteFoods = []
        searchError = nil
        guard !recentOnly, !personalOnly, !frequentOnly, value.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2 else { return }
        isSearching = true
        defer { isSearching = false }
        do {
            let found = try await FoodCatalogService.shared.search(value)
            remoteFoods = found
            store.cacheFoodDefinitions(found)
        } catch {
            searchError = "Online providers are unavailable. Saved foods, recent foods and manual entry still work offline."
        }
    }
}

private struct FoodQuantityConfirmationScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    let food: FoodDefinition
    let meal: MealSlot
    let date: String
    var embedded = false
    var onConfirmed: (() -> Void)?
    var onCancel: (() -> Void)?
    @State private var quantity: Double
    @State private var unit: String
    @State private var saveError: String?
    @FocusState private var quantityFocused: Bool

    init(food: FoodDefinition, meal: MealSlot, date: String, embedded: Bool = false, onConfirmed: (() -> Void)? = nil, onCancel: (() -> Void)? = nil) {
        self.embedded = embedded; self.onConfirmed = onConfirmed; self.onCancel = onCancel
        self.food = food; self.meal = meal; self.date = date
        let options = FoodQuantityConfirmationScreen.units(for: food)
        let initialUnit = options.first ?? food.basisUnit
        _unit = State(initialValue: initialUnit)
        let initialQuantity: Double
        switch initialUnit.lowercased() {
        case "g", "ml": initialQuantity = FoodPortionUnit.defaultAmount(initialUnit)
        case "oz": initialQuantity = food.basisAmount * 0.0352739619
        default: initialQuantity = 1
        }
        _quantity = State(initialValue: initialQuantity)
    }

    private var multiplier: Double {
        guard let factor = food.multiplier(for: quantity, unit: unit), factor.isFinite,
              [food.calories, food.protein, food.carbohydrates, food.fat].allSatisfy({ ($0 * factor).isFinite && $0 * factor >= 0 && $0 * factor < Double(Int.max) }) else { return 0 }
        return factor
    }
    private static func units(for food: FoodDefinition) -> [String] {
        guard food.basisUnit.caseInsensitiveCompare("g") == .orderedSame else { return [food.basisUnit] }
        var result = ["g", "oz"]
        if let serving = food.verifiedServingGrams, serving > 0 { result.append("serving") }
        return result
    }

    var body: some View {
        Group {
            if embedded { quantityForm } else { NavigationStack { quantityForm } }
        }
    }

    private var quantityForm: some View {
            Form {
                Section("Confirm amount · \(meal.name)") {
                    Text(food.name).font(.headline)
                    HStack {
                        TextField("Amount", value: $quantity, format: .number.precision(.fractionLength(0...2)))
                            .keyboardType(.decimalPad).font(.system(size: 34, weight: .semibold, design: store.state.home.theme.palette.typography.displayDesign)).focused($quantityFocused).accessibilityIdentifier("food-quantity")
                        Picker("Unit", selection: $unit) {
                            ForEach(Self.units(for: food), id: \.self) { Text(FoodPortionUnit.label($0)).tag($0) }
                        }
                        .pickerStyle(.menu).accessibilityIdentifier("food-quantity-unit")
                    }
                    HStack { ForEach(unit.lowercased() == "g" || unit.lowercased() == "ml" ? [50.0, 100.0, 200.0] : [0.5, 1.0, 2.0], id: \.self) { amount in Button(amount.formatted()) { quantity = amount }.buttonStyle(.bordered) } }
                    Text("\(date) · \(food.source)").font(.caption).foregroundStyle(.secondary)
                }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))

            }
            .task {
                if let last = store.state.nutrition.logs.filter({ $0.foodID == food.id && $0.deletedAt == nil }).max(by: { $0.confirmedAt < $1.confirmedAt }), Self.units(for: food).contains(last.unit), last.quantity.isFinite, last.quantity > 0 { unit = last.unit; quantity = last.quantity }
                quantityFocused = true
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: 10) {
                    Text("\(Int(food.calories * multiplier)) kcal").font(.title3.bold())
                        .accessibilityIdentifier("food-quantity-calories-preview")
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: 16) { quantityMacros }
                        VStack(alignment: .leading, spacing: 4) { quantityMacros }
                    }.font(.subheadline)
                    Button("Add \(quantity.formatted()) \(FoodPortionUnit.suffix(unit)) to \(meal.name)") {
                        if store.logFood(food, meal: meal, quantity: quantity, unit: unit, confirmed: true, date: date) { if let onConfirmed { onConfirmed() } else { dismiss() } }
                        else { saveError = store.persistenceError ?? "The food could not be saved. Check the amount and try again." }
                    }.buttonStyle(.borderedProminent).controlSize(.large).foregroundStyle(LogbookArea.food.onAccent(store.state.home.theme.palette)).frame(maxWidth: .infinity)
                        .disabled(!quantity.isFinite || quantity <= 0 || multiplier <= 0).accessibilityIdentifier("food-confirm-log")
                }.padding().frame(maxWidth: .infinity).background(.regularMaterial)
            }
            .alert("Food not saved", isPresented: Binding(get: { saveError != nil }, set: { if !$0 { saveError = nil } })) { Button("OK", role: .cancel) { saveError = nil } } message: { Text(saveError ?? "") }
            .navigationTitle("Choose quantity")
        .logbookPageStyle(.food)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { if let onCancel { onCancel() } else { dismiss() } } }

            }
    }
    @ViewBuilder private var quantityMacros: some View {
        Text("Protein \(Int(food.protein * multiplier)) g")
        Text("Carbs \(Int(food.carbohydrates * multiplier)) g")
        Text("Fat \(Int(food.fat * multiplier)) g")
    }

}

private struct ManualFoodEntryScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    let meal: MealSlot
    let date: String
    var onCreated: ((FoodDefinition) -> Void)? = nil
    @State private var name = ""
    @State private var definitionError: String?
    @State private var basisAmount = "100"
    @State private var basisUnit = "g"
    @State private var logAmount = "100"
    @State private var calories = ""
    @State private var protein = ""
    @State private var carbs = ""
    @State private var fat = ""
    @State private var createdFood: FoodDefinition?
    @FocusState private var numericFieldFocused: String?

    var body: some View {
        Group {
            if let createdFood {
                FoodQuantityConfirmationScreen(food: createdFood, meal: meal, date: date)
            } else {
                entryForm
            }
        }
    }

    private var entryForm: some View {
        NavigationStack {
            Form {
                Section("Food and serving") {
                    TextField("Name", text: $name).accessibilityIdentifier("manual-food-name")
                    Picker("Unit", selection: $basisUnit) {
                        ForEach(["g", "ml", "each", "oz", "serving"], id: \.self) { Text(FoodPortionUnit.label($0)).tag($0) }
                    }.pickerStyle(.menu).accessibilityIdentifier("manual-food-unit")
                    if FoodPortionUnit.isWholeItem(basisUnit) {
                        LabeledContent("Nutrition basis", value: "1 whole item")
                            .accessibilityElement(children: .ignore).accessibilityLabel("Nutrition basis").accessibilityValue("1 item")
                            .accessibilityIdentifier("manual-food-whole-item-basis")
                        Text("Enter the total nutrition for one entire item, such as one sandwich.").font(.footnote).foregroundStyle(.secondary)
                    } else {
                        HStack { Text("Nutrition per"); TextField("Nutrition basis amount", text: $basisAmount).keyboardType(.decimalPad).focused($numericFieldFocused, equals: "basis").accessibilityIdentifier("manual-food-basis"); Text(FoodPortionUnit.suffix(basisUnit)) }
                    }

                }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                Section(FoodPortionUnit.isWholeItem(basisUnit) ? "Nutrition per whole item" : "Nutrition for the basis amount") {
                    numeric("Calories", text: $calories, unit: "kcal")
                    numeric("Protein", text: $protein, unit: "g")
                    numeric("Carbohydrates", text: $carbs, unit: "g")
                    numeric("Fat", text: $fat, unit: "g")
                }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                Text("Enter values from the label or a trusted source. Manual entries are saved only to your personal food library. Unknown barcodes are never linked automatically.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .onChange(of: basisUnit) { _, unit in
                let amount = FoodPortionUnit.defaultAmount(unit)
                basisAmount = String(Int(amount)); logAmount = String(Int(amount))
            }
            .alert("Food not saved", isPresented: Binding(get: { definitionError != nil }, set: { if !$0 { definitionError = nil } })) { Button("OK", role: .cancel) { definitionError = nil } } message: { Text(definitionError ?? "") }
            .navigationTitle("Manual Entry")
        .logbookPageStyle(.food)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save & Choose Amount") { save() }
                        .disabled(!isValid).accessibilityIdentifier("manual-food-save")
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { numericFieldFocused = nil; UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }.accessibilityIdentifier("keyboard-done")
                }
            }
        }
    }
    private var isValid: Bool {
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              let basis = Double(basisAmount), basis.isFinite, basis > 0,
              let quantity = Double(logAmount), quantity.isFinite, quantity > 0 else { return false }
        return [calories, protein, carbs, fat].allSatisfy { value in Double(value).map { $0.isFinite && $0 >= 0 } ?? false }
    }
    private func numeric(_ title: String, text: Binding<String>, unit: String) -> some View {
        HStack {
            TextField(title, text: text).keyboardType(.decimalPad)
                .focused($numericFieldFocused, equals: title)
                .accessibilityIdentifier("manual-food-\(title.lowercased().replacingOccurrences(of: " ", with: "-"))")
            Text(unit).foregroundStyle(.secondary)
        }
    }
    private func save() {
        guard let basis = Double(basisAmount), let quantity = Double(logAmount),
              let cals = Double(calories), let p = Double(protein), let c = Double(carbs), let f = Double(fat) else { return }
        let food = FoodDefinition(id: "personal-\(UUID().uuidString)", name: name.trimmingCharacters(in: .whitespacesAndNewlines), basisAmount: basis, basisUnit: basisUnit, calories: cals, protein: p, carbohydrates: c, fat: f, source: "Personal manual entry", isPersonal: true)
        guard food.multiplier(for: quantity, unit: basisUnit) != nil else { return }
        store.addFoodDefinition(food)
        guard store.state.nutrition.foods.contains(where: { $0.id == food.id }) else {
            definitionError = store.persistenceError ?? "The food definition could not be saved. Try again."
            return
        }
        numericFieldFocused = nil
        if let onCreated { onCreated(food) } else { createdFood = food }
    }
}

private struct FoodLogEditorScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    let logID: UUID
    @State private var confirmDeletion = false
    @State private var deletionReceipt: LogbookStore.FoodDeletionReceipt?
    @State private var lastValidQuantity: Double?
    @State private var name = ""
    @State private var quantity = ""
    @State private var unit = "g"
    @State private var calories = ""
    @State private var protein = ""
    @State private var carbs = ""
    @State private var fat = ""
    @State private var selectedMealID: UUID?
    @State private var date = Date.now
    private var original: FoodLog? { store.state.nutrition.logs.first { $0.id == logID && $0.deletedAt == nil } }
    private var availableMeals: [MealSlot] {
        var result = store.state.nutrition.meals
        if let original, !result.contains(where: { $0.id == original.mealID }) {
            result.append(store.state.nutrition.archivedMeals?.first(where: { $0.id == original.mealID }) ?? MealSlot(id: original.mealID, name: original.mealName))
        }
        return result
    }
    var body: some View {
        Form {
            Section("Entry") {
                TextField("Food name", text: $name)
                HStack { TextField("Quantity", text: $quantity).keyboardType(.decimalPad).accessibilityIdentifier("food-log-quantity"); TextField("Unit", text: $unit).frame(width: 90) }
                DatePicker("Date", selection: $date, displayedComponents: .date)
                Picker("Meal", selection: $selectedMealID) { ForEach(availableMeals) { Text($0.name).tag(Optional($0.id)) } }
            }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
            Section("Correct these logged values") {
                field("Calories", text: $calories, unit: "kcal")
                field("Protein", text: $protein, unit: "g")
                field("Carbohydrates", text: $carbs, unit: "g")
                field("Fat", text: $fat, unit: "g")
            }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
            Section {
                Button("Delete this food entry", systemImage: "trash", role: .destructive) { confirmDeletion = true }
                    .accessibilityIdentifier("food-log-delete")
            }
            Text("Changing quantity scales this entry’s nutrient snapshot. You can also correct nutrients individually. Changes apply to this historical entry only; they do not modify a shared catalogue item.").font(.footnote).foregroundStyle(.secondary)
        }
        .disabled(deletionReceipt != nil)
        .safeAreaInset(edge: .bottom) {
            if let receipt = deletionReceipt {
                HStack {
                    Text("Entry deleted")
                    Spacer()
                    Button("Undo") { if store.undoFoodDeletion(receipt) { deletionReceipt = nil } }
                    Button("Done") { dismiss() }
                }.padding().background(.regularMaterial)
            }
        }
        .confirmationDialog("Delete this food entry?", isPresented: $confirmDeletion, titleVisibility: .visible) {
            if let original {
                Button("Delete entry", role: .destructive) { deletionReceipt = store.deleteFoodEntries([original.id], on: original.date) }
            }
            Button("Cancel", role: .cancel) {}
        } message: { Text("Deletes only this recorded entry and recalculates its day’s totals. Other entries and the saved food definition remain unchanged. You can undo this deletion.") }
        .navigationTitle("Edit food entry")
        .logbookPageStyle(.food)
        .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Save") { save() }.disabled(!valid || original == nil).accessibilityIdentifier("food-log-edit-save") } }
        .onAppear(perform: load)
        .onChange(of: quantity) { _, newValue in
            guard let amount = Double(newValue), amount.isFinite, amount > 0,
                  let previous = lastValidQuantity, previous > 0 else { return }
            let ratio = amount / previous
            if let value = Double(calories) { calories = String(value * ratio) }
            if let value = Double(protein) { protein = String(value * ratio) }
            if let value = Double(carbs) { carbs = String(value * ratio) }
            if let value = Double(fat) { fat = String(value * ratio) }
            lastValidQuantity = amount
        }
    }
    private var valid: Bool { !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && (Double(quantity) ?? 0) > 0 && [calories, protein, carbs, fat].allSatisfy { (Double($0) ?? -1) >= 0 } }
    private func field(_ title: String, text: Binding<String>, unit: String) -> some View {
        HStack {
            TextField(title, text: text).keyboardType(.decimalPad)
                .accessibilityIdentifier("food-log-\(title.lowercased().replacingOccurrences(of: " ", with: "-"))")
            Text(unit).foregroundStyle(.secondary)
        }
    }
    private func load() {
        guard let log = original else { return }
        lastValidQuantity = log.quantity
        name = log.foodName; quantity = String(log.quantity); unit = log.unit
        calories = String(log.calories); protein = String(log.protein); carbs = String(log.carbohydrates); fat = String(log.fat)
        selectedMealID = log.mealID
        date = LocalDay.formatter.date(from: log.date) ?? .now
    }
    private func save() {
        guard let log = original,
              let amount = Double(quantity), let cals = Double(calories), let p = Double(protein), let c = Double(carbs), let f = Double(fat),
              let meal = availableMeals.first(where: { $0.id == selectedMealID }) else { return }
        if store.updateFoodLog(log.id, foodName: name, mealID: meal.id, mealName: meal.name, quantity: amount, unit: unit, calories: cals, protein: p, carbohydrates: c, fat: f, date: LocalDay.string(date)) { dismiss() }
    }
}

struct FoodHistoryScreen: View {
    @EnvironmentObject private var store: LogbookStore
    private var logs: [FoodLog] { store.state.nutrition.logs.filter { $0.deletedAt == nil }.sorted { ($0.date, $0.confirmedAt) > ($1.date, $1.confirmedAt) } }
    var body: some View {
        List {
            if logs.isEmpty { ContentUnavailableView("No food history", systemImage: "fork.knife", description: Text("Logged meals will appear here.")) }
            ForEach(logs) { log in
                NavigationLink(destination: FoodLogEditorScreen(logID: log.id)) {
                    VStack(alignment: .leading, spacing: 3) { Text(log.foodName); Text("\(log.date) · \(log.mealName) · \(Int(log.calories)) kcal").font(.caption).foregroundStyle(.secondary) }
                }
                .accessibilityIdentifier("food-history-\(log.id.uuidString)")
                .swipeActions { Button("Delete", role: .destructive) { store.deleteFoodLog(log.id) } }
            }
        }
        .accessibilityIdentifier("food-history-screen")
        .navigationTitle("Food History")
        .logbookPageStyle(.food)
    }
}

private struct RecentlyDeletedFoodScreen: View {
    @EnvironmentObject private var store: LogbookStore
    var body: some View {
        List {
            let logs = store.recentlyDeletedFoodLogs()
            let water = store.recentlyDeletedWaterLogs()
            let recipes = store.recentlyDeletedRecipes()
            if logs.isEmpty && water.isEmpty && recipes.isEmpty {
                ContentUnavailableView("Recently Deleted is empty", systemImage: "trash", description: Text("Deleted food entries, water logs and recipes can be restored for 30 days."))
            }
            if !logs.isEmpty {
                Section("Food entries") {
                    ForEach(logs) { log in
                        HStack {
                            VStack(alignment: .leading) { Text(log.foodName); Text("\(log.date) · \(Int(log.calories)) kcal").font(.caption).foregroundStyle(.secondary) }
                            Spacer()
                            Button("Restore") { _ = store.restoreDeletedFoodLog(log.id) }.accessibilityIdentifier("restore-food-\(log.id.uuidString)")
                            Button("Delete Permanently", role: .destructive) { store.permanentlyDeleteFoodLog(log.id) }
                                .accessibilityIdentifier("permanently-delete-food-\(log.id.uuidString)")
                        }
                    }
                }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
            }
            if !water.isEmpty {
                Section("Water logs") {
                    ForEach(water) { log in
                        HStack {
                            Text("\(log.date) · \(log.milliliters) mL")
                            Spacer()
                            Button("Restore") { _ = store.restoreDeletedWaterLog(log.id) }.accessibilityIdentifier("restore-water-\(log.id.uuidString)")
                            Button("Delete Permanently", role: .destructive) { store.permanentlyDeleteWaterLog(log.id) }
                                .accessibilityIdentifier("permanently-delete-water-\(log.id.uuidString)")
                        }
                    }
                }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
            }
            if !recipes.isEmpty {
                Section("Recipes") {
                    ForEach(recipes) { recipe in
                        HStack {
                            Text(recipe.name)
                            Spacer()
                            Button("Restore") { _ = store.restoreDeletedRecipe(recipe.id) }.accessibilityIdentifier("restore-recipe-\(recipe.id)")
                            Button("Delete Permanently", role: .destructive) { store.permanentlyDeleteRecipe(recipe.id) }
                                .accessibilityIdentifier("permanently-delete-recipe-\(recipe.id)")
                        }
                    }
                }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
            }
        }
        .navigationTitle("Recently Deleted")
        .logbookPageStyle(.food)
    }
}

private struct CopyMealsScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    let destinationDate: String
    @State private var sourceDate = Calendar.current.date(byAdding: .day, value: -1, to: .now) ?? .now
    @State private var destination = Date.now
    @State private var mealName = ""
    @State private var status: String?
    var body: some View {
        NavigationStack {
            Form {
                Section("Copy from") { DatePicker("Source day", selection: $sourceDate, displayedComponents: .date) }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                Section("Copy to") { DatePicker("Destination day", selection: $destination, displayedComponents: .date); TextField("Optional meal name", text: $mealName) }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                Section("If matching meals already exist") {
                    Button("Add copied entries") { copy(replace: false) }.accessibilityIdentifier("copy-food-add")
                    Button("Replace matching meals", role: .destructive) { copy(replace: true) }.accessibilityIdentifier("copy-food-replace")
                    Text("Replace removes only entries in meal names present in the source. Other destination meals are preserved.").font(.footnote).foregroundStyle(.secondary)
                }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                if let status { Text(status).accessibilityIdentifier("copy-food-status") }
            }
            .navigationTitle("Copy meals")
        .logbookPageStyle(.food)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Done") { dismiss() } } }
            .onAppear { destination = LocalDay.formatter.date(from: destinationDate) ?? .now }
        }
    }
    private func copy(replace: Bool) {
        let source = LocalDay.string(sourceDate); let target = LocalDay.string(destination)
        let count = store.copyMeals(from: source, to: target, mealName: mealName.isEmpty ? nil : mealName, replaceMatchingMeals: replace)
        status = count == 0 ? "No entries found on \(source)." : "Copied \(count) food entries to \(target)."
    }
}

private struct WaterLogEditorScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    let logID: UUID
    @State private var amount = ""
    @State private var date = Date.now
    private var original: WaterLog? { store.state.nutrition.water.first { $0.id == logID } }
    var body: some View {
        Form {
            TextField("Milliliters", text: $amount).keyboardType(.numberPad)
            DatePicker("Date", selection: $date, displayedComponents: .date)
            Button("Delete water entry", role: .destructive) { store.removeWater(logID); dismiss() }
        }
        .navigationTitle("Edit water")
        .logbookPageStyle(.food)
        .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Save") { save() }.disabled((Int(amount) ?? 0) <= 0) } }
        .onAppear { if let original { amount = String(original.milliliters); date = LocalDay.formatter.date(from: original.date) ?? .now } }
    }
    private func save() { guard let amount = Int(amount), store.updateWaterLog(logID, milliliters: amount, date: LocalDay.string(date)) else { return }; dismiss() }
}

private struct WaterGoalScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    @State private var amount = ""
    var body: some View {
        NavigationStack {
            Form {
                Section("Daily hydration goal") {
                    TextField("Milliliters", text: $amount).keyboardType(.numberPad).accessibilityIdentifier("water-goal-amount")
                    Text("Enter a value from 1 to 10,000 mL, or leave blank to remove the goal.").font(.footnote).foregroundStyle(.secondary)
                }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
            }
            .navigationTitle("Water goal")
        .logbookPageStyle(.food)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { store.setWaterGoal(Int(amount)); dismiss() }.disabled(!valid) }
            }
            .onAppear { amount = store.state.nutrition.waterGoalMilliliters.map(String.init) ?? "" }
        }
    }
    private var valid: Bool {
        let value = amount.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return true }
        return Int(value).map { (1...10_000).contains($0) } ?? false
    }
}

private struct WaterEntryScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    let date: String
    @State private var amount = ""
    var body: some View {
        NavigationStack {
            Form {
                Section("Water amount") {
                    TextField("Milliliters", text: $amount)
                        .keyboardType(.numberPad)
                        .focused($inputFocused)
                        .accessibilityIdentifier("water-entry-amount")
                    Text("Enter a custom amount from 1 to 5,000 mL.")
                        .font(.footnote).foregroundStyle(.secondary)
                }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                Section("Log date") { Text(date) }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
            }
            .navigationTitle("Add water")
        .logbookPageStyle(.food)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard let milliliters = Int(amount), (1...5000).contains(milliliters) else { return }
                        store.addWater(milliliters, date: date)
                        dismiss()
                    }
                    .disabled(!valid)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") { dismissKeyboard() }.accessibilityIdentifier("keyboard-done")
                }
            }
        }
    }
    private var valid: Bool { Int(amount).map { (1...5000).contains($0) } ?? false }
    @FocusState private var inputFocused: Bool
    private func dismissKeyboard() { inputFocused = false }
}

private struct RecipeEditorScreen: View {
    let recipe: FoodRecipe?
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var yieldAmount = "1"
    @State private var yieldUnit = "servings"
    @State private var ingredients: [FoodRecipeIngredient] = []
    @State private var selectedFood: FoodDefinition?
    @State private var pendingIngredient: FoodDefinition?
    @State private var amount = "100"
    @State private var unit = "g"
    @State private var showAddIngredient = false
    private var totalCalories: Double { ingredients.reduce(0) { $0 + $1.calories } }
    var body: some View {
        NavigationStack {
            Form {
                Section("Recipe") { TextField("Recipe name", text: $name).accessibilityIdentifier("recipe-name"); HStack { TextField("Yield", text: $yieldAmount).keyboardType(.decimalPad); Picker("Yield unit", selection: $yieldUnit) { Text("servings").tag("servings"); Text("g").tag("g") }.pickerStyle(.menu) } }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                Section("Ingredients") {
                    ForEach(ingredients) { item in
                        HStack { Text(item.foodName); Spacer(); Text("\(item.amount.formatted()) \(item.unit) · \(Int(item.calories)) kcal") }
                    }
                    .onDelete { ingredients.remove(atOffsets: $0) }
                    Button("Add ingredient") { showAddIngredient = true }.accessibilityIdentifier("recipe-add-ingredient")
                }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                Section("Calculated per yield") {
                    LabeledContent("Calories", value: "\(Int(totalCalories / max(1, Double(yieldAmount) ?? 1))) kcal")
                    LabeledContent("Protein", value: "\(Int(ingredients.reduce(0) { $0 + $1.protein } / max(1, Double(yieldAmount) ?? 1))) g")
                }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
            }
            .navigationTitle("Recipe Builder")
        .logbookPageStyle(.food)
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) { Spacer(); Button("Done") { UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil) }.accessibilityIdentifier("keyboard-done") }
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save recipe") {
                        _ = store.saveRecipe(name: name, ingredients: ingredients, yieldAmount: Double(yieldAmount) ?? 0, yieldUnit: yieldUnit, id: recipe?.id)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || ingredients.isEmpty || (Double(yieldAmount) ?? 0) <= 0)
                    .accessibilityIdentifier("recipe-save")
                }
            }
            .sheet(isPresented: $showAddIngredient, onDismiss: {
                selectedFood = pendingIngredient
                pendingIngredient = nil
            }) {
                RecipeIngredientPicker { pendingIngredient = $0 }
                    .presentationDetents([.large]).presentationDragIndicator(.visible)
            }
            .sheet(item: $selectedFood) { food in
                RecipeIngredientAmountScreen(food: food) { ingredient in ingredients.append(ingredient) }
                    .presentationDetents([.medium, .large]).presentationDragIndicator(.visible)
            }
            .onAppear {
                guard let recipe else { return }
                name = recipe.name
                yieldAmount = String(recipe.yieldAmount)
                yieldUnit = recipe.yieldUnit
                ingredients = recipe.ingredients
            }
        }
    }

    init(recipe: FoodRecipe? = nil) { self.recipe = recipe }
}

private struct RecipeIngredientPicker: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    let onSelect: (FoodDefinition) -> Void
    @State private var query = ""
    var body: some View {
        NavigationStack {
            List {
                LogbookSearchControl(text: $query, placeholder: "Choose a saved food").listRowBackground(Color.clear)
                ForEach(store.state.nutrition.foods.filter { $0.archivedAt == nil && (query.isEmpty || $0.name.localizedCaseInsensitiveContains(query)) }) { food in
                    Button(food.name) { onSelect(food); dismiss() }.accessibilityIdentifier("recipe-food-\(food.id)")
                }
            }
            .navigationTitle("Choose ingredient")
        .logbookPageStyle(.food)
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button("Done") { dismiss() } } }
        }
    }
}

private struct RecipeIngredientAmountScreen: View {
    @EnvironmentObject private var store: LogbookStore
    let food: FoodDefinition
    let onAdd: (FoodRecipeIngredient) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var quantity = "100"
    @State private var unit = "g"
    var body: some View {
        NavigationStack {
            Form {
                Section(food.name) { TextField("Amount", text: $quantity).keyboardType(.decimalPad).accessibilityIdentifier("recipe-ingredient-quantity"); TextField("Unit", text: $unit) }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                Section("Added nutrition") { Text("\(Int(food.calories * (food.multiplier(for: Double(quantity) ?? 0, unit: unit) ?? 0))) kcal") }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
            }
            .navigationTitle("Ingredient amount")
        .logbookPageStyle(.food)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        guard let value = Double(quantity), let factor = food.multiplier(for: value, unit: unit) else { return }
                        let ingredient = FoodRecipeIngredient(
                            foodID: food.id, foodName: food.name, amount: value, unit: unit,
                            calories: food.calories * factor, protein: food.protein * factor,
                            carbohydrates: food.carbohydrates * factor, fat: food.fat * factor
                        )
                        onAdd(ingredient); dismiss()
                    }
                    .disabled((Double(quantity) ?? 0) <= 0)
                }
            }
            .onAppear { unit = food.basisUnit; quantity = String(food.basisAmount) }
        }
    }
}

struct NutritionTargetsScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    let effectiveDate: String
    @State private var calories = ""
    @State private var protein = ""
    @State private var carbohydrates = ""
    @State private var fat = ""

    init(effectiveDate: String = LocalDay.string()) { self.effectiveDate = effectiveDate }

    var body: some View {
        NavigationStack {
            Form {
                Section("Daily targets · \(effectiveDate)") {
                    targetField("Calories", text: $calories, unit: "kcal")
                    targetField("Protein", text: $protein, unit: "g")
                    targetField("Carbohydrates", text: $carbohydrates, unit: "g")
                    targetField("Fat", text: $fat, unit: "g")
                }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                Section { Text("This snapshot applies to this date and later dates until another target change. Existing historical targets remain unchanged.").font(.footnote).foregroundStyle(.secondary) }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
            }
            .navigationTitle("Nutrition targets")
        .logbookPageStyle(.food)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.setNutritionTargets(calories: Double(calories), protein: Double(protein), carbohydrates: Double(carbohydrates), fat: Double(fat), effectiveDate: effectiveDate)
                        dismiss()
                    }
                    .disabled(!validTargets)
                }
            }
            .onAppear {
                let targets = store.state.nutritionTargets(on: effectiveDate)
                calories = targets.calories.map { String(Int($0)) } ?? ""
                protein = targets.protein.map { String(Int($0)) } ?? ""
                carbohydrates = targets.carbohydrates.map { String(Int($0)) } ?? ""
                fat = targets.fat.map { String(Int($0)) } ?? ""
            }
        }
    }
    private func targetField(_ label: String, text: Binding<String>, unit: String) -> some View {
        HStack { TextField(label, text: text).keyboardType(.decimalPad).accessibilityIdentifier("nutrition-target-\(label.lowercased())"); Text(unit).foregroundStyle(.secondary) }
    }
    private var validTargets: Bool {
        [calories, protein, carbohydrates, fat].allSatisfy { raw in
            guard !raw.isEmpty else { return true }
            guard let value = Double(raw) else { return false }
            return value.isFinite && value >= 0
        }
    }
}


struct NutritionTrendsScreen: View {
    @EnvironmentObject private var store: LogbookStore
    let date: Date
    @State private var metric: FoodTrendMetric = .calories
    private var points: [LogbookTrendPoint] {
        let dates = Set(store.state.nutrition.logs.filter { $0.deletedAt == nil && $0.date <= LocalDay.string(date) }.map(\.date))
        return dates.compactMap { key in
            guard let day = LocalDay.formatter.date(from: key), let value = metric.value(in: store.state.nutritionTotals(on: key)) else { return nil }
            let historical = store.state.nutrition.targetHistory?.contains { $0.effectiveDate <= key } == true
            return LogbookTrendPoint(date: day, value: value, goal: metric.value(in: store.state.nutritionTargets(on: key)), goalDescription: historical ? "Dated target" : "Current comparison target")
        }
    }
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                JournalCard(title: "Nutrition trends", symbol: "chart.bar.fill", area: .food) {
                    Picker("Metric", selection: $metric) { ForEach(FoodTrendMetric.allCases) { Text($0.title).tag($0) } }.pickerStyle(.segmented).accessibilityIdentifier("nutrition-explore-metric")
                    LogbookTrendChart(points: points, title: metric.title, unit: metric.unit, section: metric == .carbohydrates ? .training : metric == .fat ? .achievements : .food, preferenceKey: "nutrition-\(metric.rawValue)", anchor: date, bars: true)
                    Text("Unlogged days are missing, not zero. Values and targets use each recorded local date.").font(.caption).foregroundStyle(.secondary)
                }
            }.padding(16)
        }.navigationTitle("Nutrition trends").logbookPageStyle(.food)
    }
}

/// All saved definitions, distinct from dated diary entries and provider search.
private struct FoodLibraryScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    let meal: MealSlot
    let date: String
    @State private var query = ""
    @State private var showArchived = false
    @State private var selectedFood: FoodDefinition?
    @State private var editingFood: FoodDefinition?
    @State private var creatingFood = false
    @State private var searchingFood = false
    private var foods: [FoodDefinition] {
        var seen = Set<String>()
        return store.state.nutrition.foods.filter {
            seen.insert($0.id).inserted && (showArchived || $0.archivedAt == nil) &&
            (query.isEmpty || $0.name.localizedCaseInsensitiveContains(query))
        }.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }
    private func group(_ food: FoodDefinition) -> String {
        if ["g", "gram", "grams", "oz"].contains(food.basisUnit.lowercased()) { return "Per gram / weight" }
        if ["ml", "l"].contains(food.basisUnit.lowercased()) { return "Volume" }
        return "Whole item / serving"
    }
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button("Create custom food", systemImage: "plus.circle") { creatingFood = true }
                    Button("Search or scan foods", systemImage: "magnifyingglass") { searchingFood = true }
                    Toggle("Show archived definitions", isOn: $showArchived)
                    Text("Quick Add confirms the amount for \(meal.name) · \(date). Editing a definition never changes previously logged food.").font(.footnote).foregroundStyle(.secondary)
                }.listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                ForEach(["Per gram / weight", "Whole item / serving", "Volume"], id: \.self) { section in
                    let entries = foods.filter { group($0) == section }
                    if !entries.isEmpty {
                        Section(section) {
                            ForEach(entries) { food in
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(food.name).font(.headline)
                                    Text("Per \(food.basisAmount.formatted()) \(FoodPortionUnit.suffix(food.basisUnit)) · \(food.calories.formatted()) kcal")
                                    Text("P \(food.protein.formatted()) g · C \(food.carbohydrates.formatted()) g · F \(food.fat.formatted()) g").font(.caption).foregroundStyle(.secondary)
                                    HStack {
                                        Button("Edit", systemImage: "pencil") { editingFood = food }.buttonStyle(.bordered)
                                        Spacer()
                                        if food.archivedAt == nil {
                                            Button("Quick Add", systemImage: "plus") { selectedFood = food }.buttonStyle(.borderedProminent).foregroundStyle(store.state.home.theme.palette.onAccentColor)
                                        } else {
                                            Button("Restore definition") { var restored = food; restored.archivedAt = nil; store.addFoodDefinition(restored) }.buttonStyle(.bordered)
                                        }
                                    }.frame(minHeight: 44)
                                }.accessibilityIdentifier("food-library-definition-\(food.id)")
                                    .listRowBackground(store.state.home.theme.palette.surfaceColor.opacity(store.state.home.theme.palette.cardOpacity))
                            }
                        }
                    }
                }
                if foods.isEmpty { ContentUnavailableView("No matching saved foods", systemImage: "books.vertical", description: Text("Create a food or search the food providers to save one.")) }
            }
            .searchable(text: $query, prompt: "Search all saved foods")
            .navigationTitle("Food Library")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
            .sheet(item: $selectedFood) { FoodQuantityConfirmationScreen(food: $0, meal: meal, date: date) }
            .sheet(item: $editingFood) { FoodDefinitionEditorScreen(food: $0) }
            .sheet(isPresented: $creatingFood) { FoodAddFlowScreen(mode: .manual, meal: meal, date: date) }
            .sheet(isPresented: $searchingFood) { FoodAddFlowScreen(mode: .search, meal: meal, date: date) }
            .logbookPageStyle(.food)
        }
    }
}

private struct FoodDefinitionEditorScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    let food: FoodDefinition
    @State private var name: String
    @State private var amount: Double
    @State private var calories: Double
    @State private var protein: Double
    @State private var carbohydrates: Double
    @State private var fat: Double
    @State private var confirmArchive = false
    init(food: FoodDefinition) {
        self.food = food
        _name = State(initialValue: food.name); _amount = State(initialValue: food.basisAmount)
        _calories = State(initialValue: food.calories); _protein = State(initialValue: food.protein)
        _carbohydrates = State(initialValue: food.carbohydrates); _fat = State(initialValue: food.fat)
    }
    private var valid: Bool { !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && amount.isFinite && amount > 0 && [calories, protein, carbohydrates, fat].allSatisfy { $0.isFinite && $0 >= 0 } }
    var body: some View {
        NavigationStack {
            Form {
                Section("Saved reference values") {
                    TextField("Food name", text: $name)
                    LabeledContent("Reference unit", value: FoodPortionUnit.label(food.basisUnit))
                    field("Reference amount", value: $amount)
                    field("Calories", value: $calories); field("Protein", value: $protein)
                    field("Carbohydrates", value: $carbohydrates); field("Fat", value: $fat)
                    Text("Values describe the reference amount above. Historical diary entries keep their original quantities and nutrients.").font(.footnote).foregroundStyle(.secondary)
                }
                if food.archivedAt == nil {
                    Section { Button("Archive food definition", role: .destructive) { confirmArchive = true } }
                }
                if let error = store.persistenceError { Text(error).foregroundStyle(.red) }
            }
            .navigationTitle("Edit food definition")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") {
                    var updated = food
                    updated.name = name.trimmingCharacters(in: .whitespacesAndNewlines); updated.basisAmount = amount
                    updated.isPersonal = true
                    if !updated.source.hasPrefix("Personal edit") { updated.source = "Personal edit · " + updated.source }
                    updated.calories = calories; updated.protein = protein; updated.carbohydrates = carbohydrates; updated.fat = fat
                    store.addFoodDefinition(updated)
                    if store.state.nutrition.foods.contains(updated) { dismiss() }
                }.disabled(!valid) }
            }
            .confirmationDialog("Archive this definition?", isPresented: $confirmArchive, titleVisibility: .visible) {
                Button("Archive definition", role: .destructive) {
                    var archived = food; archived.archivedAt = .now; store.addFoodDefinition(archived)
                    if store.state.nutrition.foods.contains(archived) { dismiss() }
                }
            } message: { Text("Hides this food from future quick logging. Existing food logs, totals and history are preserved. Restore it from Food Library at any time.") }
            .logbookPageStyle(.food)
        }
    }
    private func field(_ title: String, value: Binding<Double>) -> some View {
        HStack { Text(title); Spacer(); TextField(title, value: value, format: .number).multilineTextAlignment(.trailing).keyboardType(.decimalPad) }
    }
}
