import Foundation
import Testing
@testable import RecipeKit

struct SourceLinkTests {
    @Test(arguments: [
        ("seriouseats.com/pancakes", "https://seriouseats.com/pancakes"),
        ("  https://www.example.com/a?b=c  ", "https://www.example.com/a?b=c"),
        ("http://example.org", "http://example.org"),
    ])
    func acceptsWebAddresses(text: String, expected: String) {
        #expect(SourceLink.url(from: text)?.absoluteString == expected)
    }

    @Test(arguments: ["", "   ", "Grandma", "my recipe book", "ftp://example.com", "localhost", "example.", "javascript:alert(1)"])
    func rejectsOtherText(text: String) {
        #expect(SourceLink.url(from: text) == nil)
    }

    @Test func displayNameDropsWWW() {
        #expect(SourceLink.displayName(for: URL(string: "https://www.seriouseats.com/x")!) == "seriouseats.com")
        #expect(SourceLink.displayName(for: URL(string: "https://cooking.nytimes.com/x")!) == "cooking.nytimes.com")
    }
}
