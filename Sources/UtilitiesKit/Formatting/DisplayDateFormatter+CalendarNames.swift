import Foundation

extension DisplayDateFormatter {
    public var weekdayNames: [WeekdayName] {
        let formatter = store.formatter(for: .weekdayNames)
        let symbols = formatter.standaloneWeekdaySymbols ?? []
        guard symbols.count == 7 else {
            return []
        }
        let first = formatter.calendar.firstWeekday
        return (0..<7).map { offset in
            let weekday = (first - 1 + offset) % 7 + 1
            return WeekdayName(weekday: weekday, name: symbols[weekday - 1])
        }
    }

    public var monthNames: [String] {
        store.formatter(for: .monthNames).standaloneMonthSymbols ?? []
    }
}
