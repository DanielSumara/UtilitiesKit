import Foundation
import Testing
import UtilitiesKit

internal struct DisplayDateFormatterCalendarNamesTests {
    private func formatter(
        _ identifier: String,
        firstWeekday: Int? = nil,
        timeZone: TimeZone = .gmt
    ) -> DisplayDateFormatter {
        var calendar = Calendar(identifier: .gregorian)
        if let firstWeekday {
            calendar.firstWeekday = firstWeekday
        }
        return DisplayDateFormatter(locale: Locale(identifier: identifier), calendar: calendar, timeZone: timeZone)
    }

    @Test func `AC-1 Polish weekdays start on Monday in lowercase`() {
        let names = formatter("pl_PL").weekdayNames
        #expect(names.map(\.weekday) == [2, 3, 4, 5, 6, 7, 1])
        #expect(names.map(\.name) == [
            "poniedziałek", "wtorek", "środa", "czwartek", "piątek", "sobota", "niedziela"
        ])
        #expect(names.allSatisfy { $0.name.first?.isLowercase == true })
    }

    @Test func `AC-2 English weekdays follow the region week`() {
        let american = formatter("en_US").weekdayNames
        #expect(american.map(\.weekday) == [1, 2, 3, 4, 5, 6, 7])
        #expect(american.map(\.name) == [
            "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"
        ])
        #expect(american.allSatisfy { $0.name.first?.isUppercase == true })
        let british = formatter("en_GB").weekdayNames
        #expect(british.map(\.weekday) == [2, 3, 4, 5, 6, 7, 1])
        #expect(british.map(\.name) == [
            "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"
        ])
    }

    @Test func `AC-3 Japanese weekday names`() {
        let names = formatter("ja_JP").weekdayNames
        #expect(names.map(\.weekday) == [1, 2, 3, 4, 5, 6, 7])
        #expect(names.map(\.name) == ["日曜日", "月曜日", "火曜日", "水曜日", "木曜日", "金曜日", "土曜日"])
    }

    @Test func `AC-13 calendar first weekday 4 starts on Wednesday`() {
        let names = formatter("pl_PL", firstWeekday: 4).weekdayNames
        #expect(names.map(\.weekday) == [4, 5, 6, 7, 1, 2, 3])
        #expect(names.first?.name == "środa")
    }

    @Test func `AC-4 month names are standalone wide in month order`() {
        let polish = formatter("pl_PL").monthNames
        #expect(polish.count == 12)
        #expect(polish.first == "styczeń")
        #expect(polish.last == "grudzień")
        #expect(polish.allSatisfy { $0.first?.isLowercase == true })
        let english = formatter("en_US").monthNames
        #expect(english == [
            "January", "February", "March", "April", "May", "June",
            "July", "August", "September", "October", "November", "December"
        ])
        #expect(english.allSatisfy { $0.first?.isUppercase == true })
        #expect(formatter("ja_JP").monthNames == (1...12).map { "\($0)月" })
    }

    @Test func `AC-5 time zone changes neither order nor names`() throws {
        let warsaw = try #require(TimeZone(identifier: "Europe/Warsaw"))
        let reference = formatter("pl_PL", timeZone: warsaw)
        for identifier in ["Pacific/Kiritimati", "Pacific/Pago_Pago"] {
            let zone = try #require(TimeZone(identifier: identifier))
            let shifted = formatter("pl_PL", timeZone: zone)
            #expect(shifted.weekdayNames == reference.weekdayNames)
            #expect(shifted.monthNames == reference.monthNames)
        }
    }

    @Test func `AC-6 formatter without arguments follows the process language`() throws {
        let language = try #require(Locale.preferredLanguages.first)
        let isPolish = language.hasPrefix("pl")
        let formatter = DisplayDateFormatter()
        let monday = formatter.weekdayNames.first { $0.weekday == 2 }
        #expect(monday?.name == (isPolish ? "poniedziałek" : "Monday"))
        #expect(formatter.monthNames.first == (isPolish ? "styczeń" : "January"))
    }

    @Test(arguments: ["pl_PL", "en_GB", "ja_JP", "ar_SA", "hi_IN"])
    func `AC-8 every locale has seven weekdays and twelve months`(identifier: String) {
        let subject = formatter(identifier)
        let weekdays = subject.weekdayNames
        #expect(weekdays.count == 7)
        #expect(Set(weekdays.map(\.weekday)) == Set(1...7))
        #expect(weekdays.allSatisfy { !$0.name.isEmpty })
        let months = subject.monthNames
        #expect(months.count == 12)
        #expect(months.allSatisfy { !$0.isEmpty })
    }
}
