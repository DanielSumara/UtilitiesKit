import Foundation

public struct AmountFormatter: Sendable {
    let locale: Locale
    let store: AmountFormatterStore

    public init(locale: Locale = .autoupdatingCurrent) {
        self.locale = locale
        store = AmountFormatterStore(locale: locale)
    }

    public func currencySymbol(isoCode: String) -> String? {
        guard isKnownCurrency(isoCode: isoCode) else {
            return nil
        }
        return store.symbol(isoCode: isoCode)
    }

    public func currencyName(isoCode: String) -> String? {
        guard isKnownCurrency(isoCode: isoCode) else {
            return nil
        }
        return locale.localizedString(forCurrencyCode: isoCode)
    }

    func isKnownCurrency(isoCode: String) -> Bool {
        let scalars = isoCode.unicodeScalars
        guard scalars.count == 3, scalars.allSatisfy({ ("A"..."Z").contains($0) }) else {
            return false
        }
        return Locale.Currency.isoCurrencies.contains(Locale.Currency(isoCode))
    }
}
