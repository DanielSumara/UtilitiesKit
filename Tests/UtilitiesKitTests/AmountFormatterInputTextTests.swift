import Foundation
import Testing
import UtilitiesKit

internal struct AmountFormatterInputTextTests {
    private let processLocale: Locale = .current

    private func texts(
        _ amounts: [Decimal],
        locale: String,
        isoCode: String = "PLN"
    ) -> [String?] {
        let formatter = AmountFormatter(locale: Locale(identifier: locale))
        return amounts.map { formatter.inputText(for: $0, isoCode: isoCode) }
    }

    private func decimal(_ text: String) -> Decimal {
        Decimal(string: text, locale: Locale(identifier: "en_US_POSIX")) ?? .nan
    }

    @Test func `AC-1 Polish amounts`() {
        #expect(
            texts([2000, decimal("2100.5"), decimal("0.5"), decimal("7.05"), decimal("12345678.9"), 0], locale: "pl_PL") == [
                "2000", "2100,50", "0,50", "7,05", "12345678,90", "0"
            ]
        )
    }

    @Test func `AC-2 en_GB amounts`() {
        #expect(
            texts([2000, decimal("2100.5"), decimal("0.5"), decimal("7.05"), decimal("12345678.9"), 0], locale: "en_GB") == [
                "2000", "2100.50", "0.50", "7.05", "12345678.90", "0"
            ]
        )
    }

    @Test func `AC-3 whole amounts with zero fraction and trailing zeros`() {
        #expect(
            texts([decimal("2000.00"), decimal("12.500"), decimal("0.00")], locale: "pl_PL") == [
                "2000", "12,50", "0"
            ]
        )
    }

    @Test func `AC-4 fraction digits follow the currency`() {
        #expect(texts([1500], locale: "pl_PL", isoCode: "JPY") == ["1500"])
        #expect(texts([decimal("1.2"), decimal("1250.505")], locale: "pl_PL", isoCode: "KWD") == ["1,200", "1250,505"])
        #expect(texts([decimal("3.1")], locale: "pl_PL", isoCode: "EUR") == ["3,10"])
    }

    @Test func `AC-5 separator follows the locale`() {
        #expect(texts([decimal("2100.5")], locale: "de_DE") == ["2100,50"])
        #expect(texts([decimal("2100.5")], locale: "en_US") == ["2100.50"])
        #expect(texts([decimal("2100.5")], locale: "ar_EG") == ["2100.50"])
    }

    @Test func `AC-6 refused amounts give nil`() {
        #expect(
            texts([-1, decimal("-0.5"), decimal("2.675"), decimal("0.001"), .nan], locale: "pl_PL") == [nil, nil, nil, nil, nil]
        )
        #expect(texts([decimal("15.5")], locale: "pl_PL", isoCode: "JPY") == [nil])
        #expect(texts([decimal("1.2345")], locale: "pl_PL", isoCode: "KWD") == [nil])
    }

    @Test func `AC-8 thirty-eight significant digits`() {
        #expect(
            texts(
                [
                    decimal("12345678901234567890123456789012345678"),
                    decimal("1234567890123456789012345678901234567.5"),
                    decimal("123456789012345678901234567890123456789")
                ],
                locale: "pl_PL"
            ) == [
                "12345678901234567890123456789012345678",
                "1234567890123456789012345678901234567,50",
                nil
            ]
        )
    }

    @Test func `AC-9 texts parse back to the amount`() {
        let cases: [(Decimal, String)] = [
            (2000, "PLN"), (decimal("2100.5"), "PLN"), (decimal("0.5"), "PLN"), (decimal("7.05"), "PLN"),
            (decimal("12345678.9"), "PLN"), (0, "PLN"), (decimal("2000.00"), "PLN"), (decimal("12.500"), "PLN"),
            (1500, "JPY"), (decimal("1.2"), "KWD"), (decimal("1250.505"), "KWD"), (decimal("3.1"), "EUR"),
            (decimal("12345678901234567890123456789012345678"), "PLN"),
            (decimal("1234567890123456789012345678901234567.5"), "PLN")
        ]
        let writers = ["pl_PL", "en_GB", "de_DE", "en_US", "ar_EG"].map { AmountFormatter(locale: Locale(identifier: $0)) }
        let parsers = ["pl_PL", "en_GB"].map { AmountFormatter(locale: Locale(identifier: $0)) }
        for (amount, isoCode) in cases {
            for writer in writers {
                let text = writer.inputText(for: amount, isoCode: isoCode)
                #expect(text != nil)
                for parser in parsers {
                    #expect(text.flatMap { parser.amount(from: $0, isoCode: isoCode) } == amount)
                }
            }
        }
    }

    @Test func `AC-7 unknown codes give nil`() {
        for code in ["XYZ", "pln", "PL", ""] {
            #expect(texts([decimal("2100.5")], locale: "pl_PL", isoCode: code) == [nil])
        }
    }

    @Test func `AC-10 no-argument formatter follows the process language`() {
        let text = AmountFormatter().inputText(for: decimal("2100.5"), isoCode: "PLN")
        switch processLocale.language.languageCode?.identifier {
        case "pl":
            #expect(text == "2100,50")
        case "en":
            #expect(text == "2100.50")
        default:
            #expect(text?.isEmpty == false)
        }
    }
}
