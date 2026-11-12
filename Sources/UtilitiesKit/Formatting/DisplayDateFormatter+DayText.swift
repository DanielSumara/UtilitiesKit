import Foundation

extension DisplayDateFormatter {
    public func abbreviatedWeekday(year: Int, month: Int, day: Int) -> String? {
        guard let date = gregorianDate(year: year, month: month, day: day) else {
            return nil
        }
        return store.formatter(for: .abbreviatedWeekday).string(from: date)
    }

    public func fullDate(year: Int, month: Int, day: Int) -> String? {
        guard let date = gregorianDate(year: year, month: month, day: day) else {
            return nil
        }
        return store.formatter(for: .fullDate).string(from: date)
    }

    internal func gregorianDate(year: Int, month: Int, day: Int) -> Date? {
        let gregorian = store.gregorianCalendar()
        let components = DateComponents(year: year, month: month, day: day)
        guard (1583...9999).contains(year), (1...12).contains(month),
              components.isValidDate(in: gregorian) else {
            return nil
        }
        return gregorian.date(from: components)
    }
}
