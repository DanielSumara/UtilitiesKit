import Foundation

public struct WeekdayName: Hashable, Sendable {
    public let weekday: Int
    public let name: String

    public init(weekday: Int, name: String) {
        self.weekday = weekday
        self.name = name
    }
}
