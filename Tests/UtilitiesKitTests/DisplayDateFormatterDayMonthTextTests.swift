import Foundation
import Testing
import UtilitiesKit

internal struct DisplayDateFormatterDayMonthTextTests {
    private func formatter(
        _ identifier: String,
        calendarIdentifier: Calendar.Identifier = .gregorian,
        timeZoneIdentifier: String = "Europe/Warsaw"
    ) throws -> DisplayDateFormatter {
        DisplayDateFormatter(
            locale: Locale(identifier: identifier),
            calendar: Calendar(identifier: calendarIdentifier),
            timeZone: try #require(TimeZone(identifier: timeZoneIdentifier))
        )
    }

    @Test func `AC-1 Polish day and genitive month`() throws {
        let polish = try formatter("pl_PL")
        #expect(polish.dayMonth(year: 2026, month: 10, day: 15) == "15 października")
        #expect(polish.dayMonth(year: 2026, month: 10, day: 1) == "1 października")
    }

    @Test func `AC-2 Polish months start lowercase`() throws {
        let polish = try formatter("pl_PL")
        let expected = [
            "15 stycznia", "15 lutego", "15 marca", "15 kwietnia", "15 maja", "15 czerwca",
            "15 lipca", "15 sierpnia", "15 września", "15 października", "15 listopada", "15 grudnia"
        ]
        let names = (1...12).compactMap { polish.dayMonth(year: 2026, month: $0, day: 15) }
        #expect(names == expected)
        #expect(names.allSatisfy { $0.split(separator: " ").last?.first?.isLowercase == true })
    }

    @Test func `AC-3 regions write the day and month their way`() throws {
        #expect(try formatter("en_GB").dayMonth(year: 2026, month: 10, day: 15) == "15 October")
        #expect(try formatter("en_US").dayMonth(year: 2026, month: 10, day: 15) == "October 15")
        #expect(try formatter("ja_JP").dayMonth(year: 2026, month: 10, day: 15) == "10月15日")
    }

    @Test func `AC-4 leap day is valid and impossible dates give nil`() throws {
        let polish = try formatter("pl_PL")
        #expect(polish.dayMonth(year: 2028, month: 2, day: 29) == "29 lutego")
        #expect(polish.dayMonth(year: 1583, month: 1, day: 1) == "1 stycznia")
        let invalid = [
            DateComponents(year: 2026, month: 2, day: 29),
            DateComponents(year: 2026, month: 4, day: 31),
            DateComponents(year: 2026, month: 10, day: 0),
            DateComponents(year: 2026, month: 10, day: 32),
            DateComponents(year: 2026, month: 0, day: 15),
            DateComponents(year: 2026, month: 13, day: 15),
            DateComponents(year: 1582, month: 10, day: 15),
            DateComponents(year: 1500, month: 2, day: 29),
            DateComponents(year: 10000, month: 1, day: 1)
        ]
        for date in invalid {
            #expect(polish.dayMonth(year: date.year ?? 0, month: date.month ?? 0, day: date.day ?? 0) == nil)
        }
    }

    @Test(arguments: ["Pacific/Kiritimati", "Pacific/Pago_Pago"])
    func `AC-5 far time zones give the Warsaw text`(identifier: String) throws {
        let warsaw = try formatter("pl_PL")
        let far = try formatter("pl_PL", timeZoneIdentifier: identifier)
        #expect(far.dayMonth(year: 2026, month: 10, day: 15) == warsaw.dayMonth(year: 2026, month: 10, day: 15))
        #expect(far.dayMonth(year: 2026, month: 10, day: 15) != nil)
    }

    @Test func `AC-5 Apia skipped day keeps its own text`() throws {
        let apia = try formatter("pl_PL", timeZoneIdentifier: "Pacific/Apia")
        #expect(apia.dayMonth(year: 2011, month: 12, day: 30) == "30 grudnia")
    }

    @Test func `AC-6 Hebrew and Buddhist calendars render the Gregorian date`() throws {
        let hebrew = try formatter("en_GB", calendarIdentifier: .hebrew)
        #expect(hebrew.dayMonth(year: 2026, month: 10, day: 15) == "4 Heshvan")
        let buddhist = try formatter("en_GB", calendarIdentifier: .buddhist)
        #expect(buddhist.dayMonth(year: 2026, month: 10, day: 15) == "15 October")
    }

    @Test func `AC-7 default formatter follows the process language`() {
        let locale: Locale = .current
        let isPolish = locale.language.languageCode?.identifier == "pl"
        let formatter = DisplayDateFormatter()
        #expect(formatter.dayMonth(year: 2026, month: 10, day: 15) == (isPolish ? "15 października" : "15 October"))
    }
}
