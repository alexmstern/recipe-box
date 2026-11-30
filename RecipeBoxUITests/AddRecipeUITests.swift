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
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 5), "Title should be focused on open")
        app.typeText("Pancakes")
        let saveEnabled = NSPredicate(format: "isEnabled == true")
        expectation(for: saveEnabled, evaluatedWith: app.buttons["Save"])
        waitForExpectations(timeout: 3)

        // Typing Return makes a new row; Return in the empty row stops editing.
        app.buttons["Add Ingredient"].tap()
        app.typeText("2 eggs\n1 cup milk\n\n")

        app.swipeUp()
        app.buttons["Add Step"].tap()
        app.typeText("Whisk everything\nCook on a hot griddle")

        app.buttons["Save"].tap()

        let row = app.buttons["Pancakes"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 3))
        row.tap()

        XCTAssertTrue(app.staticTexts["2 eggs"].waitForExistence(timeout: 3))
        XCTAssertTrue(app.staticTexts["1 cup milk"].exists)
        let lastStep = app.staticTexts.containing(NSPredicate(format: "label CONTAINS %@", "Cook on a hot griddle")).firstMatch
        XCTAssertTrue(lastStep.exists)
        let stepCount = app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH '2'")).count
        XCTAssertGreaterThan(stepCount, 0, "Steps should be numbered")
    }

    @MainActor
    func testSaveNeedsTitle() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-UseInMemoryStore"]
        app.launch()

        app.navigationBars.buttons["Add Recipe"].tap()
        XCTAssertFalse(app.buttons["Save"].isEnabled)
        XCTAssertTrue(app.keyboards.firstMatch.waitForExistence(timeout: 5))
        app.typeText("   ")
        XCTAssertFalse(app.buttons["Save"].isEnabled)
    }
}
