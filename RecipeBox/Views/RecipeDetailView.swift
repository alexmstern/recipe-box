import RecipeKit
import SwiftData
import SwiftUI

struct RecipeDetailView: View {
    let recipe: Recipe
    @State private var isEditing = false

    var body: some View {
        let content = recipe.content
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                header
                if !content.ingredients.isEmpty {
                    IngredientsSection(lines: content.ingredients)
                }
                if !content.steps.isEmpty {
                    StepsSection(lines: content.steps)
                }
                if !recipe.notes.isEmpty {
                    section("Notes") { Text(recipe.notes) }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
            .textSelection(.enabled)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button("Edit") { isEditing = true }
        }
        .sheet(isPresented: $isEditing) {
            RecipeEditorView(recipe: recipe)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(recipe.title)
                .font(.largeTitle.bold())
                .accessibilityAddTraits(.isHeader)
            if let url = recipe.sourceURL {
                Link(recipe.sourceName.isEmpty ? SourceLink.displayName(for: url) : recipe.sourceName, destination: url)
            } else if !recipe.sourceName.isEmpty {
                Text(recipe.sourceName)
                    .foregroundStyle(.secondary)
            }
            let facts = facts
            if !facts.isEmpty {
                HStack(spacing: 28) {
                    ForEach(facts, id: \.label) { fact in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(fact.value).font(.headline)
                            Text(fact.label).font(.caption).foregroundStyle(.secondary)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                .padding(.top, 4)
            }
        }
    }

    private var facts: [(label: String, value: String)] {
        var facts: [(label: String, value: String)] = []
        if let servings = recipe.servings { facts.append(("Servings", servings.formatted())) }
        if let prep = recipe.prepMinutes { facts.append(("Prep", Formatting.minutes(prep))) }
        if let cook = recipe.cookMinutes { facts.append(("Cook", Formatting.minutes(cook))) }
        return facts
    }
}

private func section(_ title: LocalizedStringKey, @ViewBuilder content: () -> some View) -> some View {
    VStack(alignment: .leading, spacing: 12) {
        Text(title)
            .font(.title2.bold())
            .accessibilityAddTraits(.isHeader)
        content()
    }
}

private struct IngredientsSection: View {
    let lines: [RecipeLine]

    var body: some View {
        section("Ingredients") {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(lines) { line in
                    if line.isHeading {
                        SubsectionHeading(text: line.displayText)
                    } else {
                        Text(line.displayText)
                    }
                }
            }
        }
    }
}

private struct StepsSection: View {
    let lines: [RecipeLine]

    var body: some View {
        let numbers = lines.stepNumbers
        section("Steps") {
            VStack(alignment: .leading, spacing: 18) {
                ForEach(lines) { line in
                    if let number = numbers[line.id] {
                        HStack(alignment: .firstTextBaseline, spacing: 12) {
                            Text(number, format: .number)
                                .font(.headline)
                                .monospacedDigit()
                                .foregroundStyle(.tint)
                                .frame(minWidth: 20, alignment: .leading)
                            Text(line.displayText)
                        }
                        .accessibilityElement(children: .combine)
                    } else {
                        SubsectionHeading(text: line.displayText)
                    }
                }
            }
        }
    }
}

private struct SubsectionHeading: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.headline)
            .foregroundStyle(.secondary)
            .padding(.top, 6)
            .accessibilityAddTraits(.isHeader)
    }
}

#Preview {
    let container = RecipeStore.previewContainer()
    let recipe = try! container.mainContext.fetch(FetchDescriptor<Recipe>()).first { $0.title == "Chicken Tikka Masala" }!
    NavigationStack {
        RecipeDetailView(recipe: recipe)
    }
    .modelContainer(container)
}
