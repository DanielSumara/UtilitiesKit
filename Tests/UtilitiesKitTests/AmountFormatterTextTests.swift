import Foundation
import Testing
import UtilitiesKit

internal struct AmountFormatterTextTests {
    private let processLocale: Locale = .current

    private func texts(
        _ amounts: [Decimal],
        locale: String,
        isoCode: String = "PLN"
    ) -> [String?] {
        let formatter = AmountFormatter(locale: Locale(identifier: locale))
        return amounts.map { formatter.text(for: $0, isoCode: isoCode) }
    }

    private func decimal(_ text: String) -> Decimal {
        Decimal(string: text, locale: Locale(identifier: "en_US_POSIX")) ?? .nan
    }

    @Test func `AC-1 Polish PLN amounts`() {
        #expect(
            texts([120, 2100, 12_345.5, 1_234_567.891], locale: "pl_PL") == [
                "120,00\u{00A0}zł",
                "2100,00\u{00A0}zł",
                "12\u{00A0}345,50\u{00A0}zł",
                "1\u{00A0}234\u{00A0}567,89\u{00A0}zł"
            ]
        )
    }

    @Test func `AC-2 en_GB PLN amounts`() {
        #expect(
            texts([120, 2100, 12_345.5, 1_234_567.891], locale: "en_GB") == [
                "PLN\u{00A0}120.00",
                "PLN\u{00A0}2,100.00",
                "PLN\u{00A0}12,345.50",
                "PLN\u{00A0}1,234,567.89"
            ]
        )
    }

    @Test func `AC-3 EUR, USD and GBP in pl_PL and en_GB`() {
        let codes = ["EUR", "USD", "GBP"]
        let polish = AmountFormatter(locale: Locale(identifier: "pl_PL"))
        #expect(
            codes.map { polish.text(for: 120, isoCode: $0) }
                == ["120,00\u{00A0}€", "120,00\u{00A0}USD", "120,00\u{00A0}GBP"]
        )
        let british = AmountFormatter(locale: Locale(identifier: "en_GB"))
        #expect(
            codes.map { british.text(for: 120, isoCode: $0) }
                == ["€120.00", "US$120.00", "£120.00"]
        )
    }

    @Test func `AC-4 zero, fraction and currency digits`() {
        #expect(texts([0, 120.5], locale: "pl_PL") == ["0,00\u{00A0}zł", "120,50\u{00A0}zł"])
        #expect(texts([120], locale: "pl_PL", isoCode: "JPY") == ["120\u{00A0}JPY"])
        #expect(texts([120], locale: "pl_PL", isoCode: "KWD") == ["120,000\u{00A0}KWD"])
        #expect(texts([120], locale: "en_GB", isoCode: "JPY") == ["JP¥120"])
    }

    @Test func `AC-5 rounds half away from zero to the currency digits`() {
        #expect(
            texts(["2.675", "0.005", "0.015", "0.004"].map(decimal), locale: "pl_PL") == [
                "2,68\u{00A0}zł",
                "0,01\u{00A0}zł",
                "0,02\u{00A0}zł",
                "0,00\u{00A0}zł"
            ]
        )
        #expect(texts([decimal("1234.5")], locale: "pl_PL", isoCode: "JPY") == ["1235\u{00A0}JPY"])
        #expect(texts([decimal("1.2345")], locale: "pl_PL", isoCode: "KWD") == ["1,235\u{00A0}KWD"])
    }

    @Test func `AC-6 keeps all 38 significant digits`() {
        let large = decimal("12345678901234567.89")
        let maximum = decimal("99999999999999999999999999999999999999")
        let groups = String(repeating: "\u{00A0}999", count: 12)
        #expect(
            texts([large, maximum], locale: "pl_PL") == [
                "12\u{00A0}345\u{00A0}678\u{00A0}901\u{00A0}234\u{00A0}567,89\u{00A0}zł",
                "99\(groups),00\u{00A0}zł"
            ]
        )
    }

    @Test func `AC-7 negatives and unsigned zero`() {
        #expect(
            texts([-120, decimal("-0.005"), decimal("-0.004")], locale: "pl_PL") == [
                "-120,00\u{00A0}zł",
                "-0,01\u{00A0}zł",
                "0,00\u{00A0}zł"
            ]
        )
        #expect(
            texts([-120, decimal("-0.004")], locale: "en_GB") == ["-PLN\u{00A0}120.00", "PLN\u{00A0}0.00"]
        )
    }

    @Test func `AC-8 unknown or malformed codes give nil`() {
        let polish = AmountFormatter(locale: Locale(identifier: "pl_PL"))
        #expect(["XYZ", "pln", "PL", ""].map { polish.text(for: 120, isoCode: $0) } == [nil, nil, nil, nil])
    }

    @Test func `AC-9 no-argument formatter follows the process language`() {
        let text = AmountFormatter().text(for: 120, isoCode: "PLN")
        switch processLocale.language.languageCode?.identifier {
        case "pl":
            #expect(text == "120,00\u{00A0}zł")
        case "en":
            #expect(text == "PLN\u{00A0}120.00")
        default:
            #expect(text?.isEmpty == false)
        }
    }
}
