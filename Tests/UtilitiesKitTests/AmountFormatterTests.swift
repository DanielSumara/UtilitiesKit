import Foundation
import Testing
import UtilitiesKit

internal struct AmountFormatterTests {
    private let processLocale: Locale = .current
    private let codes = ["PLN", "EUR", "USD", "GBP"]

    private func formatter(_ identifier: String) -> AmountFormatter {
        AmountFormatter(locale: Locale(identifier: identifier))
    }

    @Test func `AC-9 symbols in pl_PL and en_GB`() {
        let polish = formatter("pl_PL")
        #expect(codes.map { polish.currencySymbol(isoCode: $0) } == ["zł", "€", "USD", "GBP"])
        let british = formatter("en_GB")
        #expect(codes.map { british.currencySymbol(isoCode: $0) } == ["PLN", "€", "US$", "£"])
    }

    @Test func `AC-10 names in pl_PL and en_GB`() {
        let polish = formatter("pl_PL")
        #expect(
            codes.map { polish.currencyName(isoCode: $0) }
                == ["złoty polski", "euro", "dolar amerykański", "funt szterling"]
        )
        let british = formatter("en_GB")
        #expect(
            codes.map { british.currencyName(isoCode: $0) }
                == ["Polish Zloty", "Euro", "US Dollar", "British Pound"]
        )
    }

    @Test func `AC-11 no-argument formatter follows the process language`() {
        let name = AmountFormatter().currencyName(isoCode: "PLN")
        switch processLocale.language.languageCode?.identifier {
        case "pl":
            #expect(name == "złoty polski")
        case "en":
            #expect(name == "Polish Zloty")
        default:
            #expect(name?.isEmpty == false)
        }
    }
}

extension AmountFormatterTests {
    private func amounts(_ texts: [String], locale: String = "pl_PL", isoCode: String = "PLN") -> [Decimal?] {
        texts.map { formatter(locale).amount(from: $0, isoCode: isoCode) }
    }

    @Test func `AC-1 comma, dot and padding in pl_PL and en_GB`() {
        for identifier in ["pl_PL", "en_GB"] {
            #expect(amounts(["12,5", "12.5", " 12,5\n"], locale: identifier) == [12.5, 12.5, 12.5])
        }
    }

    @Test func `AC-2 plain and grouped amounts`() {
        let texts = ["1234,50", "1 234,50", "1\u{00A0}234,50", "1\u{202F}234.50", "12 345 678"]
        #expect(amounts(texts) == [1234.5, 1234.5, 1234.5, 1234.5, 12_345_678])
    }

    @Test func `AC-3 malformed grouping gives nil`() {
        let texts = ["12 34", "1234 567", "1 23", "1  234", " 1 234,5 0", "1 234 ,5"]
        #expect(amounts(texts) == Array(repeating: nil, count: texts.count))
    }

    @Test func `AC-5 signs, letters, symbols, exponents and other digits give nil`() {
        let texts = ["-3", "+3", "\u{2212}3", "abc", "12zł", "zł 12", "1e3", "\u{0661}\u{0662}", "\u{FF11}\u{FF12}"]
        #expect(amounts(texts) == Array(repeating: nil, count: texts.count))
    }

    @Test func `AC-8 unknown codes give nil in all outputs`() {
        let polish = formatter("pl_PL")
        for code in ["XYZ", "pln", "PL", ""] {
            #expect(polish.amount(from: "12,5", isoCode: code) == nil)
            #expect(polish.currencySymbol(isoCode: code) == nil)
            #expect(polish.currencyName(isoCode: code) == nil)
        }
    }

    @Test func `AC-4 empty parts and separators`() {
        #expect(amounts([",5", "5,", "1,234"]) == [0.5, 5, nil])
        let texts = ["1.234,5", "1,234.5", "1,2,3", ",", ".", "", "   "]
        #expect(amounts(texts) == Array(repeating: nil, count: texts.count))
    }

    @Test func `AC-6 fraction digits follow the currency`() {
        #expect(amounts(["12,34", "12,500", "12,345"]) == [12.34, 12.5, nil])
        #expect(amounts(["1500", "15,0", "15,5"], isoCode: "JPY") == [1500, 15, nil])
        #expect(amounts(["1,234", "1,2345"], isoCode: "KWD") == [1.234, nil])
    }

    @Test func `AC-7 zero, leading zeros and the significant digit limit`() {
        let expected = [Decimal(0), Decimal(0), Decimal(string: "7.5", locale: nil), Decimal(string: "1250.505", locale: nil)]
        #expect(amounts(["0", "0,00", "007,50", "1 250,505"], isoCode: "KWD") == expected)
        let digits38 = "12345678901234567890123456789012345678"
        #expect(amounts([digits38]) == [Decimal(string: digits38, locale: nil)])
        #expect(amounts(["123456789012345678901234567890123456789"]) == [nil])
    }
}
