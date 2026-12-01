import Foundation
import RecipeKit

/// The editor's working copy of a recipe. Changes are applied to the stored
/// recipe only on Save, so Cancel throws them away.
struct RecipeDraft: Equatable {
    var title = ""
    var sourceName = ""
    var sourceLink = ""
    var servings: Int?
    var prepMinutes: Int?
    var cookMinutes: Int?
    var ingredients: [RecipeLine] = []
    var steps: [RecipeLine] = []
    var notes = ""

    init() {}

    init(recipe: Recipe) {
        let content = recipe.content
        title = recipe.title
        sourceName = recipe.sourceName
        sourceLink = recipe.sourceURL?.absoluteString ?? ""
        servings = recipe.servings
        prepMinutes = recipe.prepMinutes
        cookMinutes = recipe.cookMinutes
        ingredients = content.ingredients
        steps = content.steps
        notes = recipe.notes
    }

    var canSave: Bool { !title.trimmed.isEmpty }

    func apply(to recipe: Recipe) {
        recipe.title = title.trimmed
        recipe.sourceName = sourceName.trimmed
        recipe.sourceURL = SourceLink.url(from: sourceLink)
        recipe.servings = servings
        recipe.prepMinutes = prepMinutes
        recipe.cookMinutes = cookMinutes
        recipe.notes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        var content = recipe.content
        content.ingredients = ingredients
        content.steps = steps
        recipe.content = content.cleaned()
        recipe.updatedAt = .now
    }
}

extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
