import SwiftUI

struct MealManagementScreen: View {
    @EnvironmentObject private var store: LogbookStore
    @Environment(\.dismiss) private var dismiss
    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text("New plans start with three meals. Remove extra slots or add more as needed. Logged food stays in your diary and history.").font(.footnote).foregroundStyle(.secondary)
                }
                Section("Your meals") {
                    ForEach(store.state.nutrition.meals) { meal in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(meal.name)
                                Text("\(store.state.nutrition.logs.filter { $0.mealID == meal.id && $0.deletedAt == nil }.count) logged foods").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button("Remove", role: .destructive) { store.removeMeal(meal.id) }
                                .buttonStyle(.borderless).accessibilityIdentifier("remove-meal-\(meal.id.uuidString)")
                                .accessibilityLabel("Remove \(meal.name)")
                        }
                    }
                    Button("Add meal") { store.addMeal(name: store.nextMealName) }.accessibilityIdentifier("manage-add-meal")
                }
                if !(store.state.nutrition.archivedMeals ?? []).isEmpty {
                    Section("Removed meals") {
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
            .navigationTitle("Manage meals")
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
}
