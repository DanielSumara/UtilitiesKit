import Foundation
import Testing
import UtilitiesKit

internal struct DisplayDateFormatterReuseTests {
    private struct Results: Equatable {
        var fullDate15: String?
        var abbreviated15: String?
        var dayMonth15: String?
        var monthTitle: String?
        var fullDate16: String?
        var weekdays: [String]
        var abbreviated16: String?
        var months: [String]
    }

    private func formatter(_ identifier: String) throws -> DisplayDateFormatter {
        DisplayDateFormatter(
            locale: Locale(identifier: identifier),
            calendar: Calendar(identifier: .gregorian),
            timeZone: try #require(TimeZone(identifier: "Europe/Warsaw"))
        )
    }

    private func interleaved(_ formatter: DisplayDateFormatter) -> Results {
        let fullDate15 = formatter.fullDate(year: 2026, month: 10, day: 15)
        let abbreviated15 = formatter.abbreviatedWeekday(year: 2026, month: 10, day: 15)
        let dayMonth15 = formatter.dayMonth(year: 2026, month: 10, day: 15)
        let monthTitle = formatter.monthTitle(year: 2026, month: 10)
        let fullDate16 = formatter.fullDate(year: 2026, month: 10, day: 16)
        let weekdays = formatter.weekdayNames.map(\.name)
        let abbreviated16 = formatter.abbreviatedWeekday(year: 2026, month: 10, day: 16)
        let months = formatter.monthNames
        return Results(
            fullDate15: fullDate15,
            abbreviated15: abbreviated15,
            dayMonth15: dayMonth15,
            monthTitle: monthTitle,
            fullDate16: fullDate16,
            weekdays: weekdays,
            abbreviated16: abbreviated16,
            months: months
        )
    }

    private func perCall(_ identifier: String) throws -> Results {
        Results(
            fullDate15: try formatter(identifier).fullDate(year: 2026, month: 10, day: 15),
            abbreviated15: try formatter(identifier).abbreviatedWeekday(year: 2026, month: 10, day: 15),
            dayMonth15: try formatter(identifier).dayMonth(year: 2026, month: 10, day: 15),
            monthTitle: try formatter(identifier).monthTitle(year: 2026, month: 10),
            fullDate16: try formatter(identifier).fullDate(year: 2026, month: 10, day: 16),
            weekdays: try formatter(identifier).weekdayNames.map(\.name),
            abbreviated16: try formatter(identifier).abbreviatedWeekday(year: 2026, month: 10, day: 16),
            months: try formatter(identifier).monthNames
        )
    }

    @Test func `AC-1 interleaved outputs equal a new formatter's`() throws {
        let reused = try interleaved(formatter("pl_PL"))
        let fresh = try perCall("pl_PL")
        #expect(reused == fresh)
        #expect(reused.fullDate15 == "czwartek, 15 października 2026")
        #expect(reused.abbreviated15 == "czw.")
        #expect(reused.dayMonth15 == "15 października")
        #expect(reused.monthTitle == "Październik 2026")
        #expect(reused.fullDate16 == "piątek, 16 października 2026")
        #expect(reused.weekdays.first == "poniedziałek")
        #expect(reused.weekdays.last == "niedziela")
        #expect(reused.weekdays.count == 7)
        #expect(reused.abbreviated16 == "pt.")
        #expect(reused.months.first == "styczeń")
        #expect(reused.months.last == "grudzień")
        #expect(reused.months.count == 12)
    }

    @Test func `AC-2 invalid date between valid calls does not disturb the formatter`() throws {
        let reused = try formatter("pl_PL")
        #expect(reused.fullDate(year: 2026, month: 2, day: 29) == nil)
        #expect(reused.fullDate(year: 2026, month: 2, day: 28) == "sobota, 28 lutego 2026")
        #expect(reused.fullDate(year: 2026, month: 2, day: 29) == nil)
    }

    @Test func `AC-5 en_GB outputs equal a new en_GB formatter's`() throws {
        let reused = try interleaved(formatter("en_GB"))
        let fresh = try perCall("en_GB")
        #expect(reused == fresh)
        #expect(reused.fullDate15 == "Thursday, 15 October 2026")
        #expect(reused.abbreviated15 == "Thu")
        #expect(reused.dayMonth15 == "15 October")
        #expect(reused.monthTitle == "October 2026")
        #expect(reused.fullDate16 == "Friday, 16 October 2026")
        #expect(reused.weekdays.first == "Monday")
        #expect(reused.weekdays.last == "Sunday")
        #expect(reused.weekdays.count == 7)
        #expect(reused.abbreviated16 == "Fri")
        #expect(reused.months.first == "January")
        #expect(reused.months.last == "December")
        #expect(reused.months.count == 12)
    }
}
