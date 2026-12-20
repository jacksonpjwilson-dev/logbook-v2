import SwiftUI

struct MealManagementScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    @State private var pendingArchive: MealSlot?
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("Meal templates repeat across dates. Archive extra templates or add more as needed. To delete a day’s logged food and recalculate totals, use Delete logged meal in that day’s diary.").font(.footnote).foregroundStyle(.secondary)
                }
                Section("Your meals") {
                    ForEach(store.state.nutrition.meals) { meal in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(meal.name)
                                Text("\(store.state.nutrition.logs.filter { $0.mealID == meal.id && $0.deletedAt == nil }.count) logged foods").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button("Archive", role: .destructive) { pendingArchive = meal }
                                .buttonStyle(.borderless).accessibilityIdentifier("remove-meal-\(meal.id.uuidString)")
                                .accessibilityLabel("Archive \(meal.name) template")
                        }
                    }
                    Button("Add meal") { store.addMeal(name: store.nextMealName) }.accessibilityIdentifier("manage-add-meal")
                }
                if !(store.state.nutrition.archivedMeals ?? []).isEmpty {
                    Section("Archived meal templates") {
                        ForEach(store.state.nutrition.archivedMeals ?? []) { meal in
                            HStack {
                                Text(meal.name); Spacer()
                                Button("Restore") { store.restoreMeal(meal.id) }.buttonStyle(.borderless)
                                    .accessibilityLabel("Restore \(meal.name)").accessibilityIdentifier("restore-meal-\(meal.id.uuidString)")
                            }
                        }
                    }
                }
            }
            .confirmationDialog("Archive meal template?", isPresented: Binding(get: { pendingArchive != nil }, set: { if !$0 { pendingArchive = nil } }), titleVisibility: .visible) {
                if let meal = pendingArchive {
                    Button("Archive \(meal.name)", role: .destructive) { store.removeMeal(meal.id); pendingArchive = nil }
                }
                Button("Cancel", role: .cancel) { pendingArchive = nil }
            } message: { Text("Hides this recurring template on every date. All previously logged food and nutrient totals are preserved and remain editable in the diary. You can restore the template here.") }
            .navigationTitle("Manage meals")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}
