import Foundation

extension AmountFormatter {
    func fractionDigits(isoCode: String) -> Int? {
        guard isKnownCurrency(isoCode: isoCode) else {
            return nil
        }
        return store.fractionDigits(isoCode: isoCode)
    }
}
