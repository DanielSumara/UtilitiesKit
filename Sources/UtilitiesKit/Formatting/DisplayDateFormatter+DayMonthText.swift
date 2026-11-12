import Foundation

extension DisplayDateFormatter {
    public func dayMonth(year: Int, month: Int, day: Int) -> String? {
        guard let date = gregorianDate(year: year, month: month, day: day) else {
            return nil
        }
        return store.formatter(for: .dayMonth).string(from: date)
    }
}
