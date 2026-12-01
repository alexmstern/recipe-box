import Foundation

enum Formatting {
    /// 15 → "15 min", 75 → "1 hr, 15 min", in the person's language.
    static func minutes(_ minutes: Int) -> String {
        Duration.seconds(minutes * 60).formatted(.units(allowed: [.hours, .minutes], width: .abbreviated))
    }
}
