import Foundation
import Testing
import UtilitiesKit

internal struct DisplayDateFormatterDayTextTests {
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

    @Test func `AC-1 Polish abbreviated weekday and full date`() throws {
        let polish = try formatter("pl_PL")
        #expect(polish.abbreviatedWeekday(year: 2026, month: 10, day: 15) == "czw.")
        #expect(polish.fullDate(year: 2026, month: 10, day: 15) == "czwartek, 15 października 2026")
        #expect(polish.abbreviatedWeekday(year: 2026, month: 10, day: 1) == "czw.")
        #expect(polish.fullDate(year: 2026, month: 10, day: 1) == "czwartek, 1 października 2026")
    }

    @Test func `AC-2 English regions write the full date their way`() throws {
        let british = try formatter("en_GB")
        #expect(british.abbreviatedWeekday(year: 2026, month: 10, day: 15) == "Thu")
        #expect(british.fullDate(year: 2026, month: 10, day: 15) == "Thursday, 15 October 2026")
        let american = try formatter("en_US")
        #expect(american.abbreviatedWeekday(year: 2026, month: 10, day: 15) == "Thu")
        #expect(american.fullDate(year: 2026, month: 10, day: 15) == "Thursday, October 15, 2026")
    }

    @Test func `AC-3 Japanese abbreviated weekday and full date`() throws {
        let japanese = try formatter("ja_JP")
        #expect(japanese.abbreviatedWeekday(year: 2026, month: 10, day: 15) == "木")
        #expect(japanese.fullDate(year: 2026, month: 10, day: 15) == "2026年10月15日 木曜日")
    }

    @Test func `AC-4 Polish weekdays 12 through 18 October 2026 start lowercase`() throws {
        let polish = try formatter("pl_PL")
        let names = (12...18).compactMap { polish.abbreviatedWeekday(year: 2026, month: 10, day: $0) }
        #expect(names == ["pon.", "wt.", "śr.", "czw.", "pt.", "sob.", "niedz."])
        #expect(names.allSatisfy { $0.first?.isLowercase == true })
    }

    @Test func `AC-7 Buddhist calendar renders the Gregorian date`() throws {
        let buddhist = try formatter("en_GB", calendarIdentifier: .buddhist)
        #expect(buddhist.fullDate(year: 2026, month: 10, day: 15) == "Thursday, 15 October 2569 BE")
        #expect(buddhist.abbreviatedWeekday(year: 2026, month: 10, day: 15) == "Thu")
    }

    @Test func `AC-5 leap day is valid and impossible dates give nil`() throws {
        let polish = try formatter("pl_PL")
        #expect(polish.abbreviatedWeekday(year: 2028, month: 2, day: 29) == "wt.")
        #expect(polish.fullDate(year: 2028, month: 2, day: 29) == "wtorek, 29 lutego 2028")
        #expect(polish.abbreviatedWeekday(year: 1583, month: 1, day: 1) == "sob.")
        #expect(polish.fullDate(year: 1583, month: 1, day: 1) == "sobota, 1 stycznia 1583")
        let invalid = [
            DateComponents(year: 2026, month: 2, day: 29),
            DateComponents(year: 2026, month: 4, day: 31),
            DateComponents(year: 2026, month: 10, day: 0),
            DateComponents(year: 2026, month: 10, day: 32),
            DateComponents(year: 2026, month: 0, day: 15),
            DateComponents(year: 2026, month: 13, day: 15),
            DateComponents(year: 0, month: 1, day: 1),
            DateComponents(year: 1582, month: 10, day: 15),
            DateComponents(year: 1582, month: 12, day: 31),
            DateComponents(year: 1500, month: 2, day: 29),
            DateComponents(year: 10000, month: 1, day: 1)
        ]
        for date in invalid {
            let year = date.year ?? 0
            let month = date.month ?? 0
            let day = date.day ?? 0
            #expect(polish.abbreviatedWeekday(year: year, month: month, day: day) == nil)
            #expect(polish.fullDate(year: year, month: month, day: day) == nil)
        }
    }

    @Test(arguments: ["Pacific/Kiritimati", "Pacific/Pago_Pago"])
    func `AC-6 far time zones give the Warsaw text`(identifier: String) throws {
        let warsaw = try formatter("pl_PL")
        let far = try formatter("pl_PL", timeZoneIdentifier: identifier)
        #expect(far.abbreviatedWeekday(year: 2026, month: 10, day: 15) == warsaw.abbreviatedWeekday(year: 2026, month: 10, day: 15))
        #expect(far.fullDate(year: 2026, month: 10, day: 15) == warsaw.fullDate(year: 2026, month: 10, day: 15))
        #expect(far.fullDate(year: 2026, month: 10, day: 15) != nil)
    }

    @Test func `AC-6 Apia skipped day keeps its own text`() throws {
        let apia = try formatter("pl_PL", timeZoneIdentifier: "Pacific/Apia")
        #expect(apia.abbreviatedWeekday(year: 2011, month: 12, day: 30) == "pt.")
        #expect(apia.fullDate(year: 2011, month: 12, day: 30) == "piątek, 30 grudnia 2011")
    }

    @Test func `AC-8 default formatter follows the process language`() {
        let locale: Locale = .current
        let isPolish = locale.language.languageCode?.identifier == "pl"
        let formatter = DisplayDateFormatter()
        #expect(formatter.abbreviatedWeekday(year: 2026, month: 10, day: 15) == (isPolish ? "czw." : "Thu"))
        #expect(
            formatter.fullDate(year: 2026, month: 10, day: 15)
                == (isPolish ? "czwartek, 15 października 2026" : "Thursday, 15 October 2026")
        )
    }
}
