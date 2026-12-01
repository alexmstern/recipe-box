import Foundation

/// Turns what someone typed in the source link field into a web address.
public enum SourceLink {
    /// "seriouseats.com/pancakes" becomes "https://seriouseats.com/pancakes".
    /// Returns nil for empty text or anything that isn't a web address.
    public static func url(from text: String) -> URL? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, !trimmed.contains(where: \.isWhitespace) else { return nil }
        let withScheme = trimmed.contains("://") ? trimmed : "https://" + trimmed
        guard let url = URL(string: withScheme),
              let scheme = url.scheme?.lowercased(), scheme == "https" || scheme == "http",
              let host = url.host(), host.contains("."), !host.hasPrefix("."), !host.hasSuffix(".")
        else { return nil }
        return url
    }

    /// A short name for a link: "https://www.seriouseats.com/x" becomes "seriouseats.com".
    public static func displayName(for url: URL) -> String {
        guard let host = url.host() else { return url.absoluteString }
        return host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
    }
}
