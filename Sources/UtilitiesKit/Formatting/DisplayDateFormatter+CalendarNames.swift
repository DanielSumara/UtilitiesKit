import Foundation

extension DisplayDateFormatter {
    public var weekdayNames: [WeekdayName] {
        var zonedCalendar = calendar
        zonedCalendar.timeZone = timeZone
        zonedCalendar.locale = locale
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.calendar = zonedCalendar
        formatter.timeZone = timeZone
        let symbols = formatter.standaloneWeekdaySymbols ?? []
        guard symbols.count == 7 else {
            return []
        }
        let first = zonedCalendar.firstWeekday
        return (0..<7).map { offset in
            let weekday = (first - 1 + offset) % 7 + 1
            return WeekdayName(weekday: weekday, name: symbols[weekday - 1])
        }
    }
}
