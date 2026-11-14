import Foundation

internal final class DateFormatterStore: @unchecked Sendable {
    internal enum Output: Hashable {
        case monthTitle
        case weekdayNames
        case monthNames
        case shortMonthNames
        case yearText
        case abbreviatedWeekday
        case fullDate
        case dayMonth
    }

    private let locale: Locale
    private let calendar: Calendar
    private let timeZone: TimeZone
    private let lock = NSLock()
    private var formatters: [Output: DateFormatter] = [:]
    private var checkingCalendar: Calendar?

    internal init(locale: Locale, calendar: Calendar, timeZone: TimeZone) {
        self.locale = locale
        self.calendar = calendar
        self.timeZone = timeZone
    }

    internal func formatter(for output: Output) -> DateFormatter {
        lock.withLock {
            if let formatter = formatters[output] {
                return formatter
            }
            let formatter = makeFormatter(for: output)
            formatters[output] = formatter
            return formatter
        }
    }

    internal func gregorianCalendar() -> Calendar {
        lock.withLock {
            if let checkingCalendar {
                return checkingCalendar
            }
            var gregorian = Calendar(identifier: .gregorian)
            gregorian.timeZone = .gmt
            checkingCalendar = gregorian
            return gregorian
        }
    }

    private func makeFormatter(for output: Output) -> DateFormatter {
        switch output {
        case .monthTitle:
            let formatter = baseFormatter(calendar: zonedCalendar, timeZone: timeZone)
            formatter.setLocalizedDateFormatFromTemplate("yLLLL")
            return formatter
        case .yearText:
            let formatter = baseFormatter(calendar: zonedCalendar, timeZone: timeZone)
            formatter.setLocalizedDateFormatFromTemplate("y")
            return formatter
        case .weekdayNames, .monthNames, .shortMonthNames:
            return baseFormatter(calendar: zonedCalendar, timeZone: timeZone)
        case .abbreviatedWeekday:
            let formatter = baseFormatter(calendar: renderingCalendar, timeZone: .gmt)
            formatter.setLocalizedDateFormatFromTemplate("ccc")
            return formatter
        case .fullDate:
            let formatter = baseFormatter(calendar: renderingCalendar, timeZone: .gmt)
            formatter.dateStyle = .full
            formatter.timeStyle = .none
            return formatter
        case .dayMonth:
            let formatter = baseFormatter(calendar: renderingCalendar, timeZone: .gmt)
            formatter.setLocalizedDateFormatFromTemplate("dMMMM")
            return formatter
        }
    }

    private var zonedCalendar: Calendar {
        var zonedCalendar = calendar
        zonedCalendar.timeZone = timeZone
        zonedCalendar.locale = locale
        return zonedCalendar
    }

    private var renderingCalendar: Calendar {
        var renderingCalendar = calendar
        renderingCalendar.timeZone = .gmt
        renderingCalendar.locale = locale
        return renderingCalendar
    }

    private func baseFormatter(calendar: Calendar, timeZone: TimeZone) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.calendar = calendar
        formatter.timeZone = timeZone
        return formatter
    }
}
