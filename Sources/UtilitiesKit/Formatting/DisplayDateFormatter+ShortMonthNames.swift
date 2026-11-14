import Foundation

extension DisplayDateFormatter {
    public var shortMonthNames: [String] {
        store.formatter(for: .shortMonthNames).shortStandaloneMonthSymbols ?? []
    }
}
