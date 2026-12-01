import RecipeKit
import SwiftUI

/// Edits ingredients or steps one row per line, like Reminders.
///
/// - Return starts a new row, and Return in an empty row stops editing.
/// - Pasting several lines splits them into rows.
/// - A row left empty is removed when you move to another field.
/// - Swipe to delete a row; long-press and drag to reorder.
struct LineListEditor: View {
    enum Kind {
        case ingredient, step

        var placeholder: LocalizedStringKey { self == .ingredient ? "Ingredient" : "Step" }
        var addTitle: LocalizedStringKey { self == .ingredient ? "Add Ingredient" : "Add Step" }
    }

    @Binding var lines: [RecipeLine]
    let kind: Kind
    var focus: FocusState<EditorField?>.Binding

    var body: some View {
        let numbers = kind == .step ? lines.stepNumbers : [:]
        ForEach($lines) { $line in
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                if let number = numbers[line.id] {
                    Text(number, format: .number)
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                }
                TextField(kind.placeholder, text: $line.text, axis: .vertical)
                    .font(line.isHeading ? .headline : .body)
                    .focused(focus, equals: .line(line.id))
                    .onChange(of: line.text) { _, newText in
                        splitIfNeeded(lineID: line.id, text: newText)
                    }
            }
        }
        .onDelete { lines.remove(atOffsets: $0) }
        .onMove { lines.move(fromOffsets: $0, toOffset: $1) }
        .onChange(of: focus.wrappedValue) { oldFocus, _ in
            removeIfEmpty(oldFocus)
        }

        Button(kind.addTitle, systemImage: "plus") {
            let line = RecipeLine(text: "")
            lines.append(line)
            focus.wrappedValue = .line(line.id)
        }
    }

    /// Return or a multi-line paste puts line breaks in the row's text; turn
    /// them into separate rows.
    private func splitIfNeeded(lineID: UUID, text: String) {
        guard let parts = RecipeText.splitEditedLine(text),
              let index = lines.firstIndex(where: { $0.id == lineID }) else { return }

        if parts.allSatisfy(\.isEmpty) {
            // Return in an empty row: done adding lines.
            lines[index].text = ""
            focus.wrappedValue = nil
            return
        }

        lines[index].text = parts[0]
        let newLines = parts.dropFirst().map { RecipeLine(text: $0) }
        lines.insert(contentsOf: newLines, at: index + 1)
        if let last = newLines.last {
            // Move focus in the same update that adds the row. Waiting even one
            // run loop lets fast typing land in the previous row.
            focus.wrappedValue = .line(last.id)
        }
    }

    private func removeIfEmpty(_ field: EditorField?) {
        guard case .line(let id) = field,
              let index = lines.firstIndex(where: { $0.id == id }),
              lines[index].text.trimmed.isEmpty else { return }
        lines.remove(at: index)
    }
}
