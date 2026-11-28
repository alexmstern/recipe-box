import SwiftData
import SwiftUI

@main
struct RecipeBoxApp: App {
    private let container: ModelContainer

    init() {
        let arguments = ProcessInfo.processInfo.arguments
        do {
            // UI tests start from an empty store that isn't saved to disk.
            container = try RecipeStore.makeContainer(inMemory: arguments.contains("-UseInMemoryStore"))
        } catch {
            fatalError("Could not open the recipe store: \(error)")
        }
        #if DEBUG
        if arguments.contains("-AddSampleRecipes") {
            SampleRecipes.insert(into: container.mainContext)
        }
        #endif
    }

    var body: some Scene {
        WindowGroup {
            RecipeListView()
        }
        .modelContainer(container)
    }
}
