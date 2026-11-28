# Recipe Box

A minimal iOS app for keeping your own recipes, like a box of index cards. No accounts, feeds, meal plans or shopping lists.

> Early development. "Recipe Box" is a working name.

## Features so far

- Recipe list with search
- Add and edit recipes: title, source, servings, prep and cook time, ingredients, steps and notes
- Ingredients and steps are entered one per line. Return starts a new line, pasting several lines splits them, and a line ending in a colon (like "Sauce:") starts a section.
- Recipe page with ingredients followed by numbered steps

## Requirements

- iOS 27
- Xcode 27.2

## Project layout

| Folder | What's in it |
|---|---|
| `RecipeBox/` | The SwiftUI app and its SwiftData models |
| `RecipeKit/` | A Swift package with the app's logic and no UI: the recipe content format, text parsing, and source links. Run its tests with `swift test --package-path RecipeKit`. |
| `RecipeBoxUITests/` | UI tests that drive the app in the simulator |

To start the app with sample recipes, add `-AddSampleRecipes` to the scheme's run arguments.

## Design notes

- **Recipes are stored as plain text lines.** Ingredients and steps are saved as typed, one per line, so anything you'd write on a card can be saved. Structure such as amounts will be worked out from the text when a feature needs it, instead of making you fill in fields.
- **Every line has a permanent ID.** Later features, such as showing an ingredient's amount inside a step, can refer to a line even after its text is edited.
- **Ingredients and steps are saved together as one JSON document per recipe.** This keeps their order simple, lets iCloud sync a recipe as a whole, and lets new optional fields be added without a database migration.
- **The data model already follows CloudKit's rules**, so iCloud sync can be turned on later without a migration.

## License

[MIT](LICENSE)
