import Foundation

internal final class AmountFormatterStore: @unchecked Sendable {
    private let locale: Locale
    private let lock = NSLock()
    private var symbolFormatters: [String: NumberFormatter] = [:]
    private var fractionDigitFormatters: [String: NumberFormatter] = [:]

    internal init(locale: Locale) {
        self.locale = locale
    }

    internal func symbol(isoCode: String) -> String? {
        lock.withLock {
            if let formatter = symbolFormatters[isoCode] {
                return formatter.currencySymbol
            }
            let formatter = NumberFormatter()
            formatter.locale = locale
            formatter.numberStyle = .currency
            formatter.currencyCode = isoCode
            symbolFormatters[isoCode] = formatter
            return formatter.currencySymbol
        }
    }

    internal func fractionDigits(isoCode: String) -> Int {
        lock.withLock {
            if let formatter = fractionDigitFormatters[isoCode] {
                return formatter.maximumFractionDigits
            }
            let formatter = NumberFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.numberStyle = .currency
            formatter.currencyCode = isoCode
            fractionDigitFormatters[isoCode] = formatter
            return formatter.maximumFractionDigits
        }
    }
}
