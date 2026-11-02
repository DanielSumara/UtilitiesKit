import Foundation

public struct CalendarDateConverter: Sendable {
    private let timeZone: TimeZone

    public init(timeZone: TimeZone = .autoupdatingCurrent) {
        self.timeZone = timeZone
    }

    public func date(of instant: Date) -> CalendarDate {
        let components = calendar.dateComponents([.year, .month, .day, .weekday], from: instant)
        return CalendarDate(
            year: components.year ?? 0,
            month: components.month ?? 0,
            day: components.day ?? 0,
            weekday: components.weekday ?? 0
        )
    }

    public func startInstant(year: Int, month: Int, day: Int) -> Date? {
        guard (1...9999).contains(year), (1...12).contains(month), (1...daysIn(month: month, year: year)).contains(day) else {
            return nil
        }
        let calendar = calendar
        let noon = DateComponents(year: year, month: month, day: day, hour: 12)
        guard let instant = calendar.date(from: noon) else {
            return nil
        }
        let start = calendar.startOfDay(for: instant)
        let components = calendar.dateComponents([.year, .month, .day], from: start)
        guard components.year == year, components.month == month, components.day == day else {
            return nil
        }
        return start
    }

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }

    private func daysIn(month: Int, year: Int) -> Int {
        switch month {
        case 2:
            let isLeap = year.isMultiple(of: 4) && (!year.isMultiple(of: 100) || year.isMultiple(of: 400))
            return isLeap ? 29 : 28
        case 4, 6, 9, 11:
            return 30
        default:
            return 31
        }
    }
}
