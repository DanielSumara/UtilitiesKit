import Foundation

extension DisplayDateFormatter {
    public func dayMonth(year: Int, month: Int, day: Int) -> String? {
        guard let (date, formatter) = gregorianDate(year: year, month: month, day: day) else {
            return nil
        }
        formatter.setLocalizedDateFormatFromTemplate("dMMMM")
        return formatter.string(from: date)
    }
}
