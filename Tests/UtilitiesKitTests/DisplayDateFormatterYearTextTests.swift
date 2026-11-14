import Foundation
import Testing
import UtilitiesKit

internal struct DisplayDateFormatterYearTextTests {
    private func formatter(_ identifier: String) -> DisplayDateFormatter {
        DisplayDateFormatter(
            locale: Locale(identifier: identifier),
            calendar: Calendar(identifier: .gregorian),
            timeZone: TimeZone(identifier: "Europe/Warsaw") ?? .gmt
        )
    }

    @Test func `AC-3 year text is the plain year`() {
        let polish = formatter("pl_PL")
        #expect(polish.yearText(year: 2026) == "2026")
        #expect(polish.yearText(year: 1) == "1")
        #expect(polish.yearText(year: 999) == "999")
        #expect(polish.yearText(year: 9999) == "9999")
        #expect(formatter("en_GB").yearText(year: 2026) == "2026")
    }

    @Test func `AC-4 Japanese year text carries the year suffix`() {
        #expect(formatter("ja_JP").yearText(year: 2026) == "2026年")
    }

    @Test func `AC-5 years outside 1 to 9999 give nil`() {
        let polish = formatter("pl_PL")
        #expect(polish.yearText(year: 0) == nil)
        #expect(polish.yearText(year: -1) == nil)
        #expect(polish.yearText(year: 10000) == nil)
    }

    @Test(arguments: [1, 2026, 9999])
    func `AC-6 year text appears in the January and December titles`(year: Int) throws {
        let polish = formatter("pl_PL")
        let text = try #require(polish.yearText(year: year))
        for month in [1, 12] {
            let title = try #require(polish.monthTitle(year: year, month: month))
            #expect(title.contains(text))
        }
    }
}
