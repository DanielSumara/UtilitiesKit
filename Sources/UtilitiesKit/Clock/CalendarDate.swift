import Foundation

public struct CalendarDate: Equatable, Hashable, Sendable {
    public let year: Int
    public let month: Int
    public let day: Int
    public let weekday: Int
}
