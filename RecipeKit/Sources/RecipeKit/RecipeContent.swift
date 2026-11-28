import Foundation

/// One line of a recipe: an ingredient, a step, or a section heading such as
/// "Sauce:". The ID stays the same when the text changes, so other data can
/// refer to a line later.
public struct RecipeLine: Codable, Hashable, Identifiable, Sendable {
    public var id: UUID
    public var text: String

    public init(id: UUID = UUID(), text: String) {
        self.id = id
        self.text = text
    }

    public var isHeading: Bool { RecipeText.isHeading(text) }

    /// The text to show: trimmed, and without the colon for a heading.
    public var displayText: String { RecipeText.headingTitle(text) }
}

/// A recipe's ingredients and steps, saved together as one JSON document.
public struct RecipeContent: Codable, Hashable, Sendable {
    public static let currentVersion = 1

    /// The format version, so later versions of the app can migrate old data.
    public var version: Int
    public var ingredients: [RecipeLine]
    public var steps: [RecipeLine]

    public init(ingredients: [RecipeLine] = [], steps: [RecipeLine] = []) {
        self.version = Self.currentVersion
        self.ingredients = ingredients
        self.steps = steps
    }

    /// Reads saved content. Empty data is an empty recipe.
    public init(jsonData: Data) throws {
        if jsonData.isEmpty {
            self.init()
        } else {
            self = try JSONDecoder().decode(Self.self, from: jsonData)
        }
    }

    /// Missing keys get defaults, so adding a field later never breaks
    /// reading older recipes.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        version = try container.decodeIfPresent(Int.self, forKey: .version) ?? 1
        ingredients = try container.decodeIfPresent([RecipeLine].self, forKey: .ingredients) ?? []
        steps = try container.decodeIfPresent([RecipeLine].self, forKey: .steps) ?? []
    }

    public func jsonData() throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return try encoder.encode(self)
    }

    /// The content as it should be saved: lines trimmed, empty lines removed.
    public func cleaned() -> RecipeContent {
        var copy = self
        copy.ingredients = Self.cleaned(ingredients)
        copy.steps = Self.cleaned(steps)
        return copy
    }

    private static func cleaned(_ lines: [RecipeLine]) -> [RecipeLine] {
        lines.compactMap { line in
            let text = line.text.trimmingCharacters(in: .whitespacesAndNewlines)
            return text.isEmpty ? nil : RecipeLine(id: line.id, text: text)
        }
    }
}

extension Array where Element == RecipeLine {
    /// Step numbers by line ID. Headings aren't numbered, and numbering runs
    /// on across sections.
    public var stepNumbers: [UUID: Int] {
        var numbers: [UUID: Int] = [:]
        for line in self where !line.isHeading {
            numbers[line.id] = numbers.count + 1
        }
        return numbers
    }
}
