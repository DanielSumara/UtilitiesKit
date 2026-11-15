import Foundation

extension AmountFormatter {
    public func inputText(for amount: Decimal, isoCode: String) -> String? {
        guard let digits = fractionDigits(isoCode: isoCode), !amount.isNaN, amount >= 0 else {
            return nil
        }
        let parts = amount.description.split(separator: ".", omittingEmptySubsequences: false)
        let whole = parts.first.map(String.init) ?? "0"
        let fraction = parts.count > 1 ? Self.significantFraction(String(parts[1])) : ""
        guard fraction.count <= digits, Self.fitsSignificantDigits(whole + fraction) else {
            return nil
        }
        guard !fraction.isEmpty else {
            return whole
        }
        let padded = fraction + String(repeating: "0", count: max(0, digits - fraction.count))
        return whole + decimalSeparator + padded
    }

    private var decimalSeparator: String {
        locale.decimalSeparator == "," ? "," : "."
    }
}
