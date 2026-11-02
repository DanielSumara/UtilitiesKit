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
