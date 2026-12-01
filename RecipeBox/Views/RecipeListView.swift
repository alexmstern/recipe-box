import SwiftData
import SwiftUI

struct RecipeListView: View {
    @Environment(\.modelContext) private var context
    @Query private var recipes: [Recipe]
    @State private var searchText = ""
    @State private var isAddingRecipe = false
    @State private var recipeToDelete: Recipe?

    /// Sorted here rather than in the query so "apple pie" and "Apple Pie"
    /// sort together, the way Finder and Contacts sort names.
    private var visibleRecipes: [Recipe] {
        let query = searchText.trimmed
        return recipes
            .filter { query.isEmpty || $0.title.localizedStandardContains(query) || $0.sourceName.localizedStandardContains(query) }
            .sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }

    var body: some View {
        NavigationStack {
            List(visibleRecipes) { recipe in
                NavigationLink(value: recipe) {
                    RecipeRow(recipe: recipe)
                }
                .swipeActions {
                    Button("Delete", systemImage: "trash", role: .destructive) {
                        recipeToDelete = recipe
                    }
                }
            }
            .navigationTitle("Recipes")
            .navigationDestination(for: Recipe.self) { recipe in
                RecipeDetailView(recipe: recipe)
            }
            .searchable(text: $searchText, prompt: "Search")
            .overlay {
                if recipes.isEmpty {
                    ContentUnavailableView {
                        Label("No Recipes", systemImage: "fork.knife")
                    } description: {
                        Text("Recipes you add will appear here.")
                    } actions: {
                        Button("Add Recipe") { isAddingRecipe = true }
                    }
                } else if visibleRecipes.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                }
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Add Recipe", systemImage: "plus") { isAddingRecipe = true }
                }
            }
            .sheet(isPresented: $isAddingRecipe) {
                RecipeEditorView()
            }
            .confirmationDialog(
                "Delete “\(recipeToDelete?.title ?? "")”?",
                isPresented: Binding(get: { recipeToDelete != nil }, set: { if !$0 { recipeToDelete = nil } }),
                titleVisibility: .visible,
                presenting: recipeToDelete
            ) { recipe in
                Button("Delete Recipe", role: .destructive) {
                    context.delete(recipe)
                }
            } message: { _ in
                Text("This can’t be undone.")
            }
        }
    }
}

private struct RecipeRow: View {
    let recipe: Recipe

    private var details: String {
        [recipe.sourceName.isEmpty ? nil : recipe.sourceName,
         recipe.totalMinutes.map(Formatting.minutes)]
            .compactMap(\.self)
            .joined(separator: " · ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(recipe.title)
            if !details.isEmpty {
                Text(details)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview("Recipes") {
    RecipeListView()
        .modelContainer(RecipeStore.previewContainer())
}

#Preview("Empty") {
    RecipeListView()
        .modelContainer(try! RecipeStore.makeContainer(inMemory: true))
}
