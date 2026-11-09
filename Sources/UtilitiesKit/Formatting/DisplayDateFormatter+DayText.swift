import Foundation

extension DisplayDateFormatter {
    public func abbreviatedWeekday(year: Int, month: Int, day: Int) -> String? {
        guard let (date, formatter) = gregorianDate(year: year, month: month, day: day) else {
            return nil
        }
        formatter.setLocalizedDateFormatFromTemplate("ccc")
        return formatter.string(from: date)
    }

    public func fullDate(year: Int, month: Int, day: Int) -> String? {
        guard let (date, formatter) = gregorianDate(year: year, month: month, day: day) else {
            return nil
        }
        formatter.dateStyle = .full
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }

    internal func gregorianDate(year: Int, month: Int, day: Int) -> (Date, DateFormatter)? {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = .gmt
        let components = DateComponents(year: year, month: month, day: day)
        guard (1583...9999).contains(year), (1...12).contains(month),
              components.isValidDate(in: gregorian),
              let date = gregorian.date(from: components) else {
            return nil
        }
        var renderingCalendar = calendar
        renderingCalendar.timeZone = .gmt
        renderingCalendar.locale = locale
        let formatter = makeFormatter(calendar: renderingCalendar)
        formatter.timeZone = .gmt
        return (date, formatter)
    }
}
