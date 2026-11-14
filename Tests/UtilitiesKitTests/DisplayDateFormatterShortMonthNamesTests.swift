import Foundation
import Testing
import UtilitiesKit

internal struct DisplayDateFormatterShortMonthNamesTests {
    private func formatter(_ identifier: String) -> DisplayDateFormatter {
        DisplayDateFormatter(
            locale: Locale(identifier: identifier),
            calendar: Calendar(identifier: .gregorian),
            timeZone: .gmt
        )
    }

    @Test func `AC-1 Polish short month names are lowercase`() {
        let names = formatter("pl_PL").shortMonthNames
        #expect(names == ["sty", "lut", "mar", "kwi", "maj", "cze", "lip", "sie", "wrz", "paź", "lis", "gru"])
        #expect(names.allSatisfy { $0.first?.isLowercase == true })
    }

    @Test func `AC-2 English short month names start with a capital and Japanese use numbered months`() {
        let expected = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
        for identifier in ["en_US", "en_GB"] {
            let names = formatter(identifier).shortMonthNames
            #expect(names == expected)
            #expect(names.allSatisfy { $0.first?.isUppercase == true })
        }
        #expect(formatter("ja_JP").shortMonthNames == (1...12).map { "\($0)月" })
    }

    @Test(arguments: ["Pacific/Kiritimati", "Pacific/Pago_Pago"])
    func `AC-7 time zone does not change the short month names`(identifier: String) throws {
        let reference = try zoneFormatter("Europe/Warsaw")
        let shifted = try zoneFormatter(identifier)
        #expect(shifted.shortMonthNames == reference.shortMonthNames)
        #expect(shifted.yearText(year: 2026) == reference.yearText(year: 2026))
    }

    @Test func `AC-8 default formatter follows the process language`() {
        let locale: Locale = .current
        let isPolish = locale.language.languageCode?.identifier == "pl"
        let formatter = DisplayDateFormatter()
        #expect(formatter.shortMonthNames.count == 12)
        #expect(formatter.shortMonthNames.first == (isPolish ? "sty" : "Jan"))
        #expect(formatter.yearText(year: 2026) == "2026")
    }

    @Test(arguments: ["pl_PL", "en_GB", "ja_JP", "ar_SA", "hi_IN"])
    func `AC-9 every locale gives twelve names and a year text`(identifier: String) {
        let formatter = formatter(identifier)
        #expect(formatter.shortMonthNames.count == 12)
        #expect(formatter.shortMonthNames.allSatisfy { !$0.isEmpty })
        #expect(formatter.yearText(year: 2026)?.isEmpty == false)
    }

    private func zoneFormatter(_ timeZoneIdentifier: String) throws -> DisplayDateFormatter {
        DisplayDateFormatter(
            locale: Locale(identifier: "pl_PL"),
            calendar: Calendar(identifier: .gregorian),
            timeZone: try #require(TimeZone(identifier: timeZoneIdentifier))
        )
    }
}
