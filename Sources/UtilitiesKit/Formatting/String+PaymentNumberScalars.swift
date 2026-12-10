import Foundation

extension String {
    internal var scalarsWithoutWhitespaceAndFormat: [Unicode.Scalar] {
        unicodeScalars.filter { scalar in
            !scalar.properties.isWhitespace && scalar.properties.generalCategory != .format
        }
    }
}
