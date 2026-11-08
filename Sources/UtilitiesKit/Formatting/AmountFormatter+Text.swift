import Foundation

extension AmountFormatter {
    public func text(for amount: Decimal, isoCode: String) -> String? {
        guard isKnownCurrency(isoCode: isoCode) else {
            return nil
        }
        return amount.formatted(Decimal.FormatStyle.Currency(code: isoCode, locale: locale))
    }
}
