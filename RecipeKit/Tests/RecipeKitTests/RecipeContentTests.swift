import Foundation
import Testing
@testable import RecipeKit

struct RecipeContentTests {
    @Test func roundTripsThroughJSON() throws {
        let content = RecipeContent(
            ingredients: [RecipeLine(text: "Batter:"), RecipeLine(text: "2 eggs")],
            steps: [RecipeLine(text: "Whisk.")]
        )
        #expect(try RecipeContent(jsonData: content.jsonData()) == content)
    }

    @Test func emptyDataIsAnEmptyRecipe() throws {
        let content = try RecipeContent(jsonData: Data())
        #expect(content == RecipeContent())
        #expect(content.version == RecipeContent.currentVersion)
    }

    @Test func missingKeysGetDefaults() throws {
        let content = try RecipeContent(jsonData: Data(#"{"steps":[]}"#.utf8))
        #expect(content.version == 1)
        #expect(content.ingredients.isEmpty)
    }

    @Test func unknownKeysAreIgnored() throws {
        let json = #"{"version":1,"ingredients":[],"steps":[],"futureField":true}"#
        #expect(try RecipeContent(jsonData: Data(json.utf8)) == RecipeContent())
    }

    @Test func invalidDataThrows() {
        #expect(throws: (any Error).self) { try RecipeContent(jsonData: Data("not json".utf8)) }
    }

    @Test func encodingIsStable() throws {
        let id = UUID(uuidString: "00000000-0000-0000-0000-000000000001")!
        let content = RecipeContent(ingredients: [RecipeLine(id: id, text: "2 eggs")])
        let json = String(decoding: try content.jsonData(), as: UTF8.self)
        #expect(json == #"{"ingredients":[{"id":"00000000-0000-0000-0000-000000000001","text":"2 eggs"}],"steps":[],"version":1}"#)
    }

    @Test func cleaningTrimsAndDropsEmptyLinesButKeepsIDs() {
        let egg = RecipeLine(text: "  2 eggs \n")
        let content = RecipeContent(ingredients: [egg, RecipeLine(text: "   ")], steps: [RecipeLine(text: "")])
        let cleaned = content.cleaned()
        #expect(cleaned.ingredients == [RecipeLine(id: egg.id, text: "2 eggs")])
        #expect(cleaned.steps.isEmpty)
    }

    @Test func stepNumbersSkipHeadings() {
        let lines = [RecipeLine(text: "Dough:"), RecipeLine(text: "Mix"), RecipeLine(text: "Rest"),
                     RecipeLine(text: "Sauce:"), RecipeLine(text: "Simmer")]
        let numbers = lines.stepNumbers
        #expect(lines.map { numbers[$0.id] } == [nil, 1, 2, nil, 3])
    }

    @Test func lineDisplayText() {
        #expect(RecipeLine(text: "Sauce:").displayText == "Sauce")
        #expect(RecipeLine(text: "Sauce:").isHeading)
        #expect(!RecipeLine(text: "2 eggs").isHeading)
    }
}
