import Foundation

public struct AccountNumberFormatter: Sendable {
    private static let digitCount = 26
    private static let groupedPrefixLength = 2
    private static let groupLength = 4
    private static let plCountryDigits = 2521
    private static let modulus = 97

    public init() {}

    public func digits(from text: String) -> String? {
        var scalars = text.scalarsWithoutWhitespaceAndFormat[...]
        if let first = scalars.first, let second = scalars.dropFirst().first,
           first.properties.lowercaseMapping == "p", second.properties.lowercaseMapping == "l" {
            scalars = scalars.dropFirst(2)
        }
        return validDigits(Array(scalars))
    }

    public func text(for digits: String) -> String? {
        guard let valid = validDigits(Array(digits.unicodeScalars)) else {
            return nil
        }
        let rest = Array(valid.dropFirst(Self.groupedPrefixLength))
        let groups = stride(from: 0, to: rest.count, by: Self.groupLength).map { start in
            String(rest[start..<min(start + Self.groupLength, rest.count)])
        }
        return ([String(valid.prefix(Self.groupedPrefixLength))] + groups).joined(separator: " ")
    }

    private func validDigits(_ scalars: [Unicode.Scalar]) -> String? {
        guard scalars.count == Self.digitCount,
              scalars.allSatisfy({ ("0"..."9").contains($0) }) else {
            return nil
        }
        let values = scalars.map { Int($0.value) - 48 }
        let check = values[0] * 10 + values[1]
        guard (2...98).contains(check) else {
            return nil
        }
        var remainder = 0
        for value in values.dropFirst(Self.groupedPrefixLength) {
            remainder = (remainder * 10 + value) % Self.modulus
        }
        for value in [2, 5, 2, 1, values[0], values[1]] {
            remainder = (remainder * 10 + value) % Self.modulus
        }
        guard remainder == 1 else {
            return nil
        }
        var result = String.UnicodeScalarView()
        result.append(contentsOf: scalars)
        return String(result)
    }
}
