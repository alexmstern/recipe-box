import SwiftData

enum RecipeMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] { [RecipeSchemaV1.self] }
    static var stages: [MigrationStage] { [] }
}

enum RecipeStore {
    static func makeContainer(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema(versionedSchema: RecipeSchemaV1.self)
        // Sync stays off until the app has an iCloud entitlement.
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory, cloudKitDatabase: .none)
        return try ModelContainer(for: schema, migrationPlan: RecipeMigrationPlan.self, configurations: configuration)
    }

    /// An in-memory store filled with sample recipes, for previews.
    static func previewContainer() -> ModelContainer {
        let container = try! makeContainer(inMemory: true)
        SampleRecipes.insert(into: container.mainContext)
        return container
    }
}
