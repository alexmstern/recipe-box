import RecipeKit
import SwiftData
import SwiftUI

/// Adds a new recipe, or edits an existing one.
struct RecipeEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    private let recipe: Recipe?
    private let original: RecipeDraft
    @State private var draft: RecipeDraft
    @State private var isConfirmingDiscard = false
    @FocusState private var focus: EditorField?

    init(recipe: Recipe? = nil) {
        self.recipe = recipe
        let draft = recipe.map(RecipeDraft.init) ?? RecipeDraft()
        original = draft
        _draft = State(initialValue: draft)
    }

    private var hasChanges: Bool { draft != original }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Title", text: $draft.title, axis: .vertical)
                        .font(.title2.bold())
                        .focused($focus, equals: .title)
                        .accessibilityIdentifier("titleField")
                }

                Section("Source") {
                    TextField("Name, like Grandma", text: $draft.sourceName)
                    TextField("Link", text: $draft.sourceLink)
                        .keyboardType(.URL)
                        .textContentType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                Section("Details") {
                    NumberField("Servings", value: $draft.servings)
                    NumberField("Prep time", value: $draft.prepMinutes, unit: "min")
                    NumberField("Cook time", value: $draft.cookMinutes, unit: "min")
                }

                Section {
                    LineListEditor(lines: $draft.ingredients, kind: .ingredient, focus: $focus)
                } header: {
                    Text("Ingredients")
                } footer: {
                    Text("End a line with a colon to start a section, like “Sauce:”.")
                }

                Section("Steps") {
                    LineListEditor(lines: $draft.steps, kind: .step, focus: $focus)
                }

                Section("Notes") {
                    TextField("Tips, substitutions, memories", text: $draft.notes, axis: .vertical)
                        .lineLimit(3...)
                }
            }
            .navigationTitle(recipe == nil ? "New Recipe" : "Edit Recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        if hasChanges { isConfirmingDiscard = true } else { dismiss() }
                    }
                    .confirmationDialog("Discard changes?", isPresented: $isConfirmingDiscard) {
                        Button("Discard Changes", role: .destructive) { dismiss() }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(!draft.canSave)
                }
            }
            .interactiveDismissDisabled(hasChanges)
            .onAppear {
                if recipe == nil { focus = .title }
            }
        }
    }

    private func save() {
        let target = recipe ?? {
            let new = Recipe()
            context.insert(new)
            return new
        }()
        draft.apply(to: target)
        try? context.save()
        dismiss()
    }
}

enum EditorField: Hashable {
    case title
    case line(UUID)
}

/// Optional whole-number field, such as servings or minutes. Empty means not set.
private struct NumberField: View {
    let title: LocalizedStringKey
    @Binding var value: Int?
    var unit: LocalizedStringKey?

    init(_ title: LocalizedStringKey, value: Binding<Int?>, unit: LocalizedStringKey? = nil) {
        self.title = title
        _value = value
        self.unit = unit
    }

    var body: some View {
        LabeledContent(title) {
            HStack(spacing: 4) {
                TextField(title, text: text, prompt: Text("–"))
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
                if let unit {
                    Text(unit).foregroundStyle(.secondary)
                }
            }
        }
    }

    private var text: Binding<String> {
        Binding {
            value.map(String.init) ?? ""
        } set: { newText in
            let digits = String(newText.filter { $0.isASCII && $0.isNumber }.prefix(4))
            value = Int(digits).flatMap { $0 > 0 ? $0 : nil }
        }
    }
}

#Preview("New") {
    RecipeEditorView()
        .modelContainer(try! RecipeStore.makeContainer(inMemory: true))
}

#Preview("Edit") {
    let container = RecipeStore.previewContainer()
    let recipe = try! container.mainContext.fetch(FetchDescriptor<Recipe>()).first!
    RecipeEditorView(recipe: recipe)
        .modelContainer(container)
}
