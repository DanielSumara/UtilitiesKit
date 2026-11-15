import Foundation

extension AmountFormatter {
    public func amount(from text: String, isoCode: String) -> Decimal? {
        guard let maximumFractionDigits = fractionDigits(isoCode: isoCode) else {
            return nil
        }
        let scalars = Array(text.trimmingCharacters(in: .whitespacesAndNewlines).unicodeScalars)
        let separatorIndex = scalars.firstIndex { $0 == "," || $0 == "." }
        let wholeScalars = scalars[..<(separatorIndex ?? scalars.endIndex)]
        let fractionScalars = separatorIndex.map { scalars[scalars.index(after: $0)...] } ?? []
        guard
            !wholeScalars.isEmpty || !fractionScalars.isEmpty,
            fractionScalars.allSatisfy(Self.isASCIIDigit),
            let whole = Self.wholeDigits(wholeScalars)
        else {
            return nil
        }
        let significantFraction = Self.significantFraction(String(String.UnicodeScalarView(fractionScalars)))
        guard significantFraction.count <= maximumFractionDigits, Self.fitsSignificantDigits(whole + significantFraction) else {
            return nil
        }
        var normalized = whole.isEmpty ? "0" : whole
        if !fractionScalars.isEmpty {
            normalized += "." + String(String.UnicodeScalarView(fractionScalars))
        }
        return Decimal(string: normalized, locale: nil)
    }

    private static let maximumSignificantDigits = 38

    static func significantFraction(_ fraction: String) -> String {
        String(fraction.dropLast(fraction.reversed().prefix { $0 == "0" }.count))
    }

    static func fitsSignificantDigits(_ digits: String) -> Bool {
        digits.drop { $0 == "0" }.count <= maximumSignificantDigits
    }

    private static func isASCIIDigit(_ scalar: Unicode.Scalar) -> Bool {
        ("0"..."9").contains(scalar)
    }

    private static func isGroupSeparator(_ scalar: Unicode.Scalar) -> Bool {
        scalar == " " || scalar == "\u{00A0}" || scalar == "\u{202F}"
    }

    private static func wholeDigits(_ scalars: ArraySlice<Unicode.Scalar>) -> String? {
        if scalars.allSatisfy(isASCIIDigit) {
            return String(String.UnicodeScalarView(scalars))
        }
        let groups = scalars.split(omittingEmptySubsequences: false, whereSeparator: isGroupSeparator)
        let separatorCount = scalars.count(where: isGroupSeparator)
        guard
            groups.count == separatorCount + 1,
            let first = groups.first,
            (1...3).contains(first.count),
            groups.dropFirst().allSatisfy({ $0.count == 3 }),
            groups.allSatisfy({ $0.allSatisfy(isASCIIDigit) })
        else {
            return nil
        }
        return groups.map { String(String.UnicodeScalarView($0)) }.joined()
    }
}
