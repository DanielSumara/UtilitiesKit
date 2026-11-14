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
}
