import Foundation

extension AmountFormatter {
    func fractionDigits(isoCode: String) -> Int? {
        guard isKnownCurrency(isoCode: isoCode) else {
            return nil
        }
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.numberStyle = .currency
        formatter.currencyCode = isoCode
        return formatter.maximumFractionDigits
    }
}
