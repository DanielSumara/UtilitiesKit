import Foundation

public struct PhoneNumberFormatter: Sendable {
    private static let digitCount = 9
    private static let groupLength = 3
    private static let hyphen: Unicode.Scalar = "-"
    private static let prefixes: [[Unicode.Scalar]] = [Array("+48".unicodeScalars), Array("0048".unicodeScalars)]

    public init() {}

    public func digits(from text: String) -> String? {
        var scalars = text.scalarsWithoutWhitespaceAndFormat.filter { $0 != Self.hyphen }[...]
        if let prefix = Self.prefixes.first(where: { scalars.starts(with: $0) }) {
            scalars = scalars.dropFirst(prefix.count)
        }
        return validDigits(Array(scalars))
    }

    public func text(for digits: String) -> String? {
        guard let valid = validDigits(Array(digits.unicodeScalars)) else {
            return nil
        }
        let characters = Array(valid)
        return stride(from: 0, to: characters.count, by: Self.groupLength).map { start in
            String(characters[start..<start + Self.groupLength])
        }.joined(separator: " ")
    }

    private func validDigits(_ scalars: [Unicode.Scalar]) -> String? {
        guard scalars.count == Self.digitCount,
              scalars.allSatisfy({ ("0"..."9").contains($0) }),
              scalars[0] != "0" else {
            return nil
        }
        var result = String.UnicodeScalarView()
        result.append(contentsOf: scalars)
        return String(result)
    }
}
