import Foundation

extension DisplayDateFormatter {
    public var weekdayNames: [WeekdayName] {
        let zonedCalendar = namesCalendar
        let symbols = namesFormatter(calendar: zonedCalendar).standaloneWeekdaySymbols ?? []
        guard symbols.count == 7 else {
            return []
        }
        let first = zonedCalendar.firstWeekday
        return (0..<7).map { offset in
            let weekday = (first - 1 + offset) % 7 + 1
            return WeekdayName(weekday: weekday, name: symbols[weekday - 1])
        }
    }

    public var monthNames: [String] {
        namesFormatter(calendar: namesCalendar).standaloneMonthSymbols ?? []
    }

    private var namesCalendar: Calendar {
        var zonedCalendar = calendar
        zonedCalendar.timeZone = timeZone
        zonedCalendar.locale = locale
        return zonedCalendar
    }

    private func namesFormatter(calendar: Calendar) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.calendar = calendar
        formatter.timeZone = timeZone
        return formatter
    }
}
