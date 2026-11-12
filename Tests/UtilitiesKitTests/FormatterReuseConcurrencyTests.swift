import Foundation
import Testing
import UtilitiesKit

internal struct FormatterReuseConcurrencyTests {
    private static let taskCount = 100
    private static let codes = ["PLN", "EUR", "JPY", "KWD"]

    private struct DateResults: Equatable {
        var fullDates: [String?]
        var abbreviated: [String?]
        var dayMonths: [String?]
        var monthTitle: String?
        var weekdays: [WeekdayName]
        var months: [String]
    }

    private struct AmountResults: Equatable {
        var symbols: [String?]
        var texts: [String?]
        var amounts: [Decimal?]
    }

    private struct TaskResults: Equatable {
        var date: DateResults
        var amount: AmountResults
    }

    private static func makeDateFormatter() throws -> DisplayDateFormatter {
        DisplayDateFormatter(
            locale: Locale(identifier: "pl_PL"),
            calendar: Calendar(identifier: .gregorian),
            timeZone: try #require(TimeZone(identifier: "Europe/Warsaw"))
        )
    }

    private static func makeAmountFormatter() -> AmountFormatter {
        AmountFormatter(locale: Locale(identifier: "pl_PL"))
    }

    private static func dateResults(_ formatter: DisplayDateFormatter) -> DateResults {
        let days = 1...31
        return DateResults(
            fullDates: days.map { formatter.fullDate(year: 2026, month: 10, day: $0) },
            abbreviated: days.map { formatter.abbreviatedWeekday(year: 2026, month: 10, day: $0) },
            dayMonths: days.map { formatter.dayMonth(year: 2026, month: 10, day: $0) },
            monthTitle: formatter.monthTitle(year: 2026, month: 10),
            weekdays: formatter.weekdayNames,
            months: formatter.monthNames
        )
    }

    private static func amountResults(_ formatter: AmountFormatter) -> AmountResults {
        AmountResults(
            symbols: codes.map { formatter.currencySymbol(isoCode: $0) },
            texts: codes.map { formatter.text(for: 120, isoCode: $0) },
            amounts: codes.map { formatter.amount(from: "12,345", isoCode: $0) }
        )
    }

    @Test func `AC-6 both formatters serve 100 concurrent tasks like new formatters`() async throws {
        let sharedDate = try Self.makeDateFormatter()
        let sharedAmount = Self.makeAmountFormatter()
        let expectedDate = Self.dateResults(try Self.makeDateFormatter())
        let expectedAmount = Self.amountResults(Self.makeAmountFormatter())
        let results = await withTaskGroup(of: TaskResults.self) { group in
            for _ in 0..<Self.taskCount {
                group.addTask {
                    TaskResults(date: Self.dateResults(sharedDate), amount: Self.amountResults(sharedAmount))
                }
            }
            return await group.reduce(into: []) { $0.append($1) }
        }
        #expect(results.count == Self.taskCount)
        #expect(results.allSatisfy { $0.date == expectedDate })
        #expect(results.allSatisfy { $0.amount == expectedAmount })
        #expect(expectedDate.monthTitle == "Październik 2026")
    }
}
