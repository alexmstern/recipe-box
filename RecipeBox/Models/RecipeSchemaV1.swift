import Foundation
import RecipeKit
import SwiftData

/// The first version of the stored data.
///
/// CloudKit sync needs every attribute to be optional or have a default, every
/// relationship to be optional, and no unique constraints. The models follow
/// those rules now so that turning sync on later needs no migration.
enum RecipeSchemaV1: VersionedSchema {
    static var versionIdentifier: Schema.Version { Schema.Version(1, 0, 0) }
    static var models: [any PersistentModel.Type] { [Recipe.self, Tag.self] }

    @Model
    final class Recipe {
        var title: String = ""
        /// Who or where the recipe came from, such as "Grandma" or a site name.
        var sourceName: String = ""
        var sourceURL: URL?
        var servings: Int?
        var prepMinutes: Int?
        var cookMinutes: Int?
        var notes: String = ""
        var createdAt: Date = Date.now
        var updatedAt: Date = Date.now
        @Attribute(.externalStorage) var photo: Data?
        @Relationship(inverse: \Tag.recipes) var tags: [Tag]?
        /// Ingredients and steps, stored as `RecipeContent` JSON. Use `content`.
        var contentData: Data = Data()

        init(title: String = "") {
            self.title = title
        }
    }

    @Model
    final class Tag {
        var name: String = ""
        var isPinned: Bool = false
        var recipes: [Recipe]?

        init(name: String = "", isPinned: Bool = false) {
            self.name = name
            self.isPinned = isPinned
        }
    }
}

typealias Recipe = RecipeSchemaV1.Recipe
typealias Tag = RecipeSchemaV1.Tag

extension Recipe {
    /// The ingredients and steps. Unreadable data shows as an empty recipe
    /// instead of crashing.
    var content: RecipeContent {
        get { (try? RecipeContent(jsonData: contentData)) ?? RecipeContent() }
        set { contentData = (try? newValue.jsonData()) ?? contentData }
    }

    /// Prep plus cook time, or nil if neither is set.
    var totalMinutes: Int? {
        let total = (prepMinutes ?? 0) + (cookMinutes ?? 0)
        return total > 0 ? total : nil
    }
}
