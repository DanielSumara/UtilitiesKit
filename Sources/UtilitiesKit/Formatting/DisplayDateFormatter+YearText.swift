import Foundation

extension DisplayDateFormatter {
    public func yearText(year: Int) -> String? {
        guard (1...9999).contains(year) else {
            return nil
        }
        let formatter = store.formatter(for: .yearText)
        guard let date = formatter.calendar.date(from: DateComponents(year: year, month: 1, day: 1)) else {
            return nil
        }
        return formatter.string(from: date)
    }
}
