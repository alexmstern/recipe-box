import Foundation
import RecipeKit
import SwiftData

/// Recipes for previews, screenshots and trying the app in the simulator.
enum SampleRecipes {
    static func insert(into context: ModelContext) {
        for recipe in make() { context.insert(recipe) }
    }

    static func make() -> [Recipe] {
        let pancakes = Recipe(title: "Buttermilk Pancakes")
        pancakes.sourceName = "Grandma"
        pancakes.servings = 4
        pancakes.prepMinutes = 10
        pancakes.cookMinutes = 15
        pancakes.content = content(
            ingredients: ["2 cups all-purpose flour", "2 tbsp sugar", "2 tsp baking powder", "1 tsp baking soda",
                          "½ tsp salt", "2 cups buttermilk", "2 eggs", "3 tbsp butter, melted"],
            steps: ["Whisk the flour, sugar, baking powder, baking soda and salt in a large bowl.",
                    "In another bowl, whisk the buttermilk, eggs and melted butter.",
                    "Pour the wet ingredients into the dry and stir until just combined. Lumps are fine.",
                    "Heat a griddle over medium heat. Cook ¼ cup of batter at a time until bubbles form, about 2 minutes, then flip and cook 1 minute more."]
        )
        pancakes.notes = "Rest the batter for 5 minutes if you have time."

        let curry = Recipe(title: "Chicken Tikka Masala")
        curry.sourceName = "Serious Eats"
        curry.sourceURL = URL(string: "https://www.seriouseats.com")
        curry.servings = 6
        curry.prepMinutes = 20
        curry.cookMinutes = 40
        curry.content = content(
            ingredients: ["Marinade:", "2 lb chicken thighs", "1 cup plain yogurt", "1 tbsp garam masala", "1 tsp salt",
                          "Sauce:", "2 tbsp butter", "1 onion, finely chopped", "3 cloves garlic, minced",
                          "1 can (28 oz) crushed tomatoes", "1 cup heavy cream"],
            steps: ["Marinade:", "Combine the yogurt, garam masala and salt, then coat the chicken. Marinate at least 1 hour.",
                    "Sauce:", "Melt the butter and cook the onion until soft, about 8 minutes.",
                    "Add the garlic and cook 1 minute. Add the tomatoes and simmer 15 minutes.",
                    "Broil the chicken until charred, then stir it into the sauce with the cream."]
        )

        let vinaigrette = Recipe(title: "Lemon Vinaigrette")
        vinaigrette.content = content(
            ingredients: ["3 tbsp olive oil", "1 tbsp lemon juice", "1 tsp Dijon mustard", "Salt and pepper"],
            steps: ["Shake everything in a jar."]
        )

        return [pancakes, curry, vinaigrette]
    }

    private static func content(ingredients: [String], steps: [String]) -> RecipeContent {
        RecipeContent(ingredients: ingredients.map { RecipeLine(text: $0) }, steps: steps.map { RecipeLine(text: $0) })
    }
}
