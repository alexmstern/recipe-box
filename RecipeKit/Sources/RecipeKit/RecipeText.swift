import Foundation

/// Helpers for recipe text, which is stored as plain lines like an index card.
public enum RecipeText {
    /// Splits text into trimmed, non-empty lines and drops leading list markers
    /// such as "- ", "• " or "1. ". Quantities such as "1.5 cups" are kept.
    public static func lines(in text: String) -> [String] {
        text.split(whereSeparator: \.isNewline)
            .map { cleaned($0) }
            .filter { !$0.isEmpty }
    }

    /// Splits a line that was just edited and now contains line breaks, from
    /// pressing Return or pasting several lines.
    ///
    /// Returns nil when there's no line break. Otherwise the first part stays
    /// in the edited row and the rest become new rows. Blank lines in the
    /// middle are dropped, but an empty first or last part is kept so Return
    /// at the end of a row opens a new empty row.
    public static func splitEditedLine(_ text: String) -> [String]? {
        guard text.contains(where: \.isNewline) else { return nil }
        let parts = text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline)
        return parts.enumerated().compactMap { index, part in
            let line = cleaned(part)
            let isFirstOrLast = index == 0 || index == parts.count - 1
            return line.isEmpty && !isFirstOrLast ? nil : line
        }
    }

    /// A line is a section heading, like "Sauce:", when it ends with a colon.
    public static func isHeading(_ text: String) -> Bool {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        return trimmed.count > 1 && trimmed.hasSuffix(":")
    }

    /// The heading's title without its colon: "Sauce:" becomes "Sauce".
    public static func headingTitle(_ text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        guard isHeading(trimmed) else { return trimmed }
        return String(trimmed.dropLast()).trimmingCharacters(in: .whitespaces)
    }

    private static func cleaned(_ line: Substring) -> String {
        removingListMarker(from: line.trimmingCharacters(in: .whitespaces))
    }

    private static func removingListMarker(from line: String) -> String {
        guard let marker = line.prefixMatch(of: /(?:[-*•‣]|\d{1,2}[.)])(?:\s+|$)/) else { return line }
        return String(line[marker.range.upperBound...])
    }
}
