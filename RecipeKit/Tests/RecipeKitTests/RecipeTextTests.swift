import Testing
@testable import RecipeKit

struct RecipeTextTests {
    @Test func splitsAndTrimsLines() {
        #expect(RecipeText.lines(in: "  2 eggs \n\n1 cup milk\r\nsalt") == ["2 eggs", "1 cup milk", "salt"])
    }

    @Test(arguments: [
        ("- 2 eggs", "2 eggs"),
        ("* 2 eggs", "2 eggs"),
        ("• 2 eggs", "2 eggs"),
        ("1. Preheat the oven", "Preheat the oven"),
        ("12) Serve", "Serve"),
    ])
    func dropsListMarkers(input: String, expected: String) {
        #expect(RecipeText.lines(in: input) == [expected])
    }

    @Test(arguments: ["1.5 cups flour", "2 eggs", "350 g sugar", "-18°C freezer", "a knob of butter"])
    func keepsQuantities(line: String) {
        #expect(RecipeText.lines(in: line) == [line])
    }

    @Test(arguments: ["", "   \n\n ", "-", "1."])
    func ignoresBlankLines(text: String) {
        #expect(RecipeText.lines(in: text).isEmpty)
    }

    // MARK: Editing rows

    @Test func noLineBreakMeansNoSplit() {
        #expect(RecipeText.splitEditedLine("2 eggs") == nil)
    }

    @Test(arguments: [
        ("2 eggs\n", ["2 eggs", ""]),                         // Return at the end
        ("2 eg\ngs", ["2 eg", "gs"]),                         // Return in the middle
        ("\n2 eggs", ["", "2 eggs"]),                         // Return at the start
        ("\n", ["", ""]),                                     // Return in an empty row
        ("- 2 eggs\n- 1 cup milk\n\n- salt", ["2 eggs", "1 cup milk", "salt"]), // pasted list
        ("1. Mix\r\n2. Bake\n", ["Mix", "Bake", ""]),         // pasted steps
    ])
    func splitsEditedLine(text: String, expected: [String]) {
        #expect(RecipeText.splitEditedLine(text) == expected)
    }

    // MARK: Headings

    @Test(arguments: ["Sauce:", "  For the dough:  ", "Marinade (optional):"])
    func recognizesHeadings(text: String) {
        #expect(RecipeText.isHeading(text))
    }

    @Test(arguments: [":", "", "Note: use fresh basil", "2 eggs", "Sauce"])
    func recognizesNonHeadings(text: String) {
        #expect(!RecipeText.isHeading(text))
    }

    @Test func headingTitleDropsColon() {
        #expect(RecipeText.headingTitle("  For the dough : ") == "For the dough")
        #expect(RecipeText.headingTitle(" 2 eggs ") == "2 eggs")
    }
}
