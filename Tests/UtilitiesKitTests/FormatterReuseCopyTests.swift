import Foundation
import Testing
import UtilitiesKit

internal struct FormatterReuseCopyTests {
    private struct DateResults: Equatable {
        var texts: [String?]
        var weekdays: [String]
        var months: [String]
    }

    private struct AmountResults: Equatable {
        var symbols: [String?]
        var texts: [String?]
        var amounts: [Decimal?]
    }

    private func dateFormatter() throws -> DisplayDateFormatter {
        DisplayDateFormatter(
            locale: Locale(identifier: "pl_PL"),
            calendar: Calendar(identifier: .gregorian),
            timeZone: try #require(TimeZone(identifier: "Europe/Warsaw"))
        )
    }

    private func amountFormatter() -> AmountFormatter {
        AmountFormatter(locale: Locale(identifier: "pl_PL"))
    }

    private func dateResults(_ formatter: DisplayDateFormatter) -> DateResults {
        let fullDate15 = formatter.fullDate(year: 2026, month: 10, day: 15)
        let abbreviated15 = formatter.abbreviatedWeekday(year: 2026, month: 10, day: 15)
        let dayMonth15 = formatter.dayMonth(year: 2026, month: 10, day: 15)
        let monthTitle = formatter.monthTitle(year: 2026, month: 10)
        let fullDate16 = formatter.fullDate(year: 2026, month: 10, day: 16)
        let weekdays = formatter.weekdayNames.map(\.name)
        let abbreviated16 = formatter.abbreviatedWeekday(year: 2026, month: 10, day: 16)
        let months = formatter.monthNames
        return DateResults(
            texts: [fullDate15, abbreviated15, dayMonth15, monthTitle, fullDate16, abbreviated16],
            weekdays: weekdays,
            months: months
        )
    }

    private func freshDateResults() throws -> DateResults {
        DateResults(
            texts: [
                try dateFormatter().fullDate(year: 2026, month: 10, day: 15),
                try dateFormatter().abbreviatedWeekday(year: 2026, month: 10, day: 15),
                try dateFormatter().dayMonth(year: 2026, month: 10, day: 15),
                try dateFormatter().monthTitle(year: 2026, month: 10),
                try dateFormatter().fullDate(year: 2026, month: 10, day: 16),
                try dateFormatter().abbreviatedWeekday(year: 2026, month: 10, day: 16)
            ],
            weekdays: try dateFormatter().weekdayNames.map(\.name),
            months: try dateFormatter().monthNames
        )
    }

    private func amountResults(_ formatter: AmountFormatter) -> AmountResults {
        let pln = formatter.currencySymbol(isoCode: "PLN")
        let eur = formatter.currencySymbol(isoCode: "EUR")
        let unknown = formatter.currencySymbol(isoCode: "XYZ")
        let plnAgain = formatter.currencySymbol(isoCode: "PLN")
        let textPLN = formatter.text(for: 120, isoCode: "PLN")
        let textJPY = formatter.text(for: 120, isoCode: "JPY")
        let textKWD = formatter.text(for: 120, isoCode: "KWD")
        let textPLNAgain = formatter.text(for: 120, isoCode: "PLN")
        let amountPLN = formatter.amount(from: "12,345", isoCode: "PLN")
        let amountKWD = formatter.amount(from: "12,345", isoCode: "KWD")
        let amountPLNAgain = formatter.amount(from: "12,345", isoCode: "PLN")
        return AmountResults(
            symbols: [pln, eur, unknown, plnAgain],
            texts: [textPLN, textJPY, textKWD, textPLNAgain],
            amounts: [amountPLN, amountKWD, amountPLNAgain]
        )
    }

    private func freshAmountResults() -> AmountResults {
        AmountResults(
            symbols: ["PLN", "EUR", "XYZ", "PLN"].map { amountFormatter().currencySymbol(isoCode: $0) },
            texts: ["PLN", "JPY", "KWD", "PLN"].map { amountFormatter().text(for: 120, isoCode: $0) },
            amounts: ["PLN", "KWD", "PLN"].map { amountFormatter().amount(from: "12,345", isoCode: $0) }
        )
    }

    @Test func `AC-4 date formatter copy called after the original equals a new formatter's`() throws {
        let original = try dateFormatter()
        let copy = original
        let fresh = try freshDateResults()
        #expect(dateResults(original) == fresh)
        #expect(dateResults(copy) == fresh)
        #expect(dateResults(original) == fresh)
    }

    @Test func `AC-4 date formatter original called after the copy equals a new formatter's`() throws {
        let original = try dateFormatter()
        let copy = original
        let fresh = try freshDateResults()
        #expect(dateResults(copy) == fresh)
        #expect(dateResults(original) == fresh)
        #expect(dateResults(copy) == fresh)
    }

    @Test func `AC-4 amount formatter copy called after the original equals a new formatter's`() {
        let original = amountFormatter()
        let copy = original
        let fresh = freshAmountResults()
        #expect(amountResults(original) == fresh)
        #expect(amountResults(copy) == fresh)
        #expect(amountResults(original) == fresh)
    }

    @Test func `AC-4 amount formatter original called after the copy equals a new formatter's`() {
        let original = amountFormatter()
        let copy = original
        let fresh = freshAmountResults()
        #expect(amountResults(copy) == fresh)
        #expect(amountResults(original) == fresh)
        #expect(amountResults(copy) == fresh)
    }
}
