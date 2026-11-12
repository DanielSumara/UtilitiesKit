import Foundation
import Testing
import UtilitiesKit

internal struct AmountFormatterReuseTests {
    private struct Results: Equatable {
        var symbols: [String?]
        var texts: [String?]
        var amounts: [Decimal?]
    }

    private func formatter() -> AmountFormatter {
        AmountFormatter(locale: Locale(identifier: "pl_PL"))
    }

    private func interleaved(_ formatter: AmountFormatter) -> Results {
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
        return Results(
            symbols: [pln, eur, unknown, plnAgain],
            texts: [textPLN, textJPY, textKWD, textPLNAgain],
            amounts: [amountPLN, amountKWD, amountPLNAgain]
        )
    }

    private func perCall() -> Results {
        Results(
            symbols: ["PLN", "EUR", "XYZ", "PLN"].map { formatter().currencySymbol(isoCode: $0) },
            texts: ["PLN", "JPY", "KWD", "PLN"].map { formatter().text(for: 120, isoCode: $0) },
            amounts: ["PLN", "KWD", "PLN"].map { formatter().amount(from: "12,345", isoCode: $0) }
        )
    }

    @Test func `AC-3 interleaved outputs equal a new formatter's`() {
        #expect(interleaved(formatter()) == perCall())
    }

    @Test func `AC-3 interleaved symbols texts and amounts`() {
        let results = interleaved(formatter())
        #expect(results.symbols == ["zł", "€", nil, "zł"])
        #expect(results.texts == ["120,00\u{00A0}zł", "120\u{00A0}JPY", "120,000\u{00A0}KWD", "120,00\u{00A0}zł"])
        #expect(results.amounts == [nil, Decimal(string: "12.345", locale: nil), nil])
    }
}
