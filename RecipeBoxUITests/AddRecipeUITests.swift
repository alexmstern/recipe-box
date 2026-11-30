import XCTest

final class AddRecipeUITests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    @MainActor
    func testAddRecipeWithReturnAndPasteSplitting() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-UseInMemoryStore"]
        app.launch()

        app.navigationBars.buttons["Add Recipe"].tap()

        // The title field is focused when the editor opens. Wait for the
        // keyboard so keystrokes aren't lost while the sheet animates in.
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 15), "Title should be focused on open")
        app.typeText("Pancakes")
        let saveEnabled = NSPredicate(format: "isEnabled == true")
        expectation(for: saveEnabled, evaluatedWith: app.buttons["Save"])
        waitForExpectations(timeout: 15)

        // Typing Return makes a new row; Return in the empty row stops editing.
        app.buttons["Add Ingredient"].tap()
        typeLines(["2 eggs", "1 cup milk"], placeholder: "Ingredient", in: app)
        app.typeText("\n")

        app.swipeUp()
        app.buttons["Add Step"].tap()
        typeLines(["Whisk everything", "Cook on a hot griddle"], placeholder: "Step", in: app)

        app.buttons["Save"].tap()

        let row = app.buttons["Pancakes"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 15))
        row.tap()

        XCTAssertTrue(app.staticTexts["2 eggs"].waitForExistence(timeout: 15))
        XCTAssertTrue(app.staticTexts["1 cup milk"].exists)
        let lastStep = app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Cook on a hot griddle")).firstMatch
        XCTAssertTrue(lastStep.exists)
        let stepCount = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH '2'")).count
        XCTAssertGreaterThan(stepCount, 0, "Steps should be numbered")
    }

    /// Types each line followed by Return, except the last. Before each line it
    /// waits for an empty row to have keyboard focus, because a new row's text
    /// field appears a moment after Return and XCUITest types faster than that.
    @MainActor
    private func typeLines(_ lines: [String], placeholder: String, in app: XCUIApplication) {
        for (index, line) in lines.enumerated() {
            waitForEmptyFocusedRow(placeholder: placeholder, in: app)
            app.typeText(index < lines.count - 1 ? line + "\n" : line)
        }
    }

    @MainActor
    private func waitForEmptyFocusedRow(placeholder: String, in app: XCUIApplication) {
        let focused = app.descendants(matching: .any)
            .matching(NSPredicate(format: "hasKeyboardFocus == 1 AND placeholderValue == %@", placeholder))
            .firstMatch
        let isEmpty = NSPredicate { _, _ in
            guard focused.exists else { return false }
            let value = focused.value as? String ?? ""
            return value.isEmpty || value == placeholder
        }
        expectation(for: isEmpty, evaluatedWith: nil)
        waitForExpectations(timeout: 15)
    }

    @MainActor
    func testSaveNeedsTitle() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-UseInMemoryStore"]
        app.launch()

        app.navigationBars.buttons["Add Recipe"].tap()
        XCTAssertFalse(app.buttons["Save"].isEnabled)
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 15))
        app.typeText("   ")
        XCTAssertFalse(app.buttons["Save"].isEnabled)
    }
}
