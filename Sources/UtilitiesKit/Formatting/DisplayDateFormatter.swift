import Foundation

public struct DisplayDateFormatter: Sendable {
    internal let locale: Locale
    internal let calendar: Calendar
    internal let timeZone: TimeZone
    internal let store: DateFormatterStore

    public init(
        locale: Locale = .autoupdatingCurrent,
        calendar: Calendar = .autoupdatingCurrent,
        timeZone: TimeZone = .autoupdatingCurrent
    ) {
        self.locale = locale
        self.calendar = calendar
        self.timeZone = timeZone
        self.store = DateFormatterStore(locale: locale, calendar: calendar, timeZone: timeZone)
    }

    public func monthTitle(year: Int, month: Int) -> String? {
        guard (1...12).contains(month), (1...9999).contains(year) else {
            return nil
        }
        let formatter = store.formatter(for: .monthTitle)
        guard let date = formatter.calendar.date(from: DateComponents(year: year, month: month, day: 1)) else {
            return nil
        }
        return capitalizingFirstCharacter(of: formatter.string(from: date))
    }

    private func capitalizingFirstCharacter(of title: String) -> String {
        guard let first = title.first else {
            return title
        }
        return String(first).uppercased(with: locale) + title.dropFirst()
    }
}
