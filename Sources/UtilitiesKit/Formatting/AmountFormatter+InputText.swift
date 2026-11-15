import Foundation

extension AmountFormatter {
    public func inputText(for amount: Decimal, isoCode: String) -> String? {
        guard let digits = fractionDigits(isoCode: isoCode), !amount.isNaN, amount >= 0 else {
            return nil
        }
        let parts = amount.description.split(separator: ".", omittingEmptySubsequences: false)
        let whole = parts.first.map(String.init) ?? "0"
        let fraction = parts.count > 1 ? String(parts[1]).trimmingSuffix(while: { $0 == "0" }) : ""
        let significantDigits = (whole + fraction).drop { $0 == "0" }
        guard fraction.count <= digits, significantDigits.count <= Self.maximumSignificantDigits else {
            return nil
        }
        guard !fraction.isEmpty else {
            return whole
        }
        let padded = fraction + String(repeating: "0", count: max(0, digits - fraction.count))
        return whole + decimalSeparator + padded
    }

    private static let maximumSignificantDigits = 38

    private var decimalSeparator: String {
        locale.decimalSeparator == "," ? "," : "."
    }
}

private extension String {
    func trimmingSuffix(while predicate: (Character) -> Bool) -> String {
        var result = self
        while let last = result.last, predicate(last) {
            result.removeLast()
        }
        return result
    }
}
