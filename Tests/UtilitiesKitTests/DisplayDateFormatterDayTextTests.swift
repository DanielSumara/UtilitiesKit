import Foundation
import Testing
import UtilitiesKit

internal struct DisplayDateFormatterDayTextTests {
    private func formatter(_ identifier: String, calendarIdentifier: Calendar.Identifier = .gregorian) -> DisplayDateFormatter {
        DisplayDateFormatter(
            locale: Locale(identifier: identifier),
            calendar: Calendar(identifier: calendarIdentifier),
            timeZone: TimeZone(identifier: "Europe/Warsaw") ?? .gmt
        )
    }

    @Test func `AC-1 Polish abbreviated weekday and full date`() {
        let polish = formatter("pl_PL")
        #expect(polish.abbreviatedWeekday(year: 2026, month: 10, day: 15) == "czw.")
        #expect(polish.fullDate(year: 2026, month: 10, day: 15) == "czwartek, 15 października 2026")
        #expect(polish.abbreviatedWeekday(year: 2026, month: 10, day: 1) == "czw.")
        #expect(polish.fullDate(year: 2026, month: 10, day: 1) == "czwartek, 1 października 2026")
    }

    @Test func `AC-2 English regions write the full date their way`() {
        let british = formatter("en_GB")
        #expect(british.abbreviatedWeekday(year: 2026, month: 10, day: 15) == "Thu")
        #expect(british.fullDate(year: 2026, month: 10, day: 15) == "Thursday, 15 October 2026")
        let american = formatter("en_US")
        #expect(american.abbreviatedWeekday(year: 2026, month: 10, day: 15) == "Thu")
        #expect(american.fullDate(year: 2026, month: 10, day: 15) == "Thursday, October 15, 2026")
    }

    @Test func `AC-3 Japanese abbreviated weekday and full date`() {
        let japanese = formatter("ja_JP")
        #expect(japanese.abbreviatedWeekday(year: 2026, month: 10, day: 15) == "木")
        #expect(japanese.fullDate(year: 2026, month: 10, day: 15) == "2026年10月15日 木曜日")
    }

    @Test func `AC-4 Polish weekdays 12 through 18 October 2026 start lowercase`() {
        let polish = formatter("pl_PL")
        let names = (12...18).compactMap { polish.abbreviatedWeekday(year: 2026, month: 10, day: $0) }
        #expect(names == ["pon.", "wt.", "śr.", "czw.", "pt.", "sob.", "niedz."])
        #expect(names.allSatisfy { $0.first?.isLowercase == true })
    }

    @Test func `AC-7 Buddhist calendar renders the Gregorian date`() {
        let buddhist = formatter("en_GB", calendarIdentifier: .buddhist)
        #expect(buddhist.fullDate(year: 2026, month: 10, day: 15) == "Thursday, 15 October 2569 BE")
        #expect(buddhist.abbreviatedWeekday(year: 2026, month: 10, day: 15) == "Thu")
    }
}
