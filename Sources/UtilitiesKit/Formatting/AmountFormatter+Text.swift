import Foundation

extension AmountFormatter {
    public func text(for amount: Decimal, isoCode: String) -> String? {
        guard let digits = fractionDigits(isoCode: isoCode) else {
            return nil
        }
        return roundedAmount(amount, fractionDigits: digits)
            .formatted(Decimal.FormatStyle.Currency(code: isoCode, locale: locale))
    }

    private func roundedAmount(_ amount: Decimal, fractionDigits: Int) -> Decimal {
        var source = amount
        var rounded = Decimal()
        NSDecimalRound(&rounded, &source, fractionDigits, .plain)
        return rounded.isZero ? 0 : rounded
    }
}
