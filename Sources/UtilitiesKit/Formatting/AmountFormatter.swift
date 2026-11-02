import Foundation

public struct AmountFormatter: Sendable {
    private let locale: Locale

    public init(locale: Locale = .autoupdatingCurrent) {
        self.locale = locale
    }

    public func currencySymbol(isoCode: String) -> String? {
        guard isKnownCurrency(isoCode: isoCode) else {
            return nil
        }
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .currency
        formatter.currencyCode = isoCode
        return formatter.currencySymbol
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
