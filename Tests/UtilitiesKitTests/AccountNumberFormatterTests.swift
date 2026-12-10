import Testing
import UtilitiesKit

internal struct AccountNumberFormatterTests {
    private let formatter = AccountNumberFormatter()
    private let valid = "61109010140000071219812874"

    @Test(arguments: [
        "61109010140000071219812874",
        "61 1090 1014 0000 0712 1981 2874",
        "PL61 1090 1014 0000 0712 1981 2874",
        "pl61109010140000071219812874",
        "  PL 61 1090 1014 0000 0712 1981 2874\n",
        "61\u{00A0}1090\u{00A0}1014\u{00A0}0000\u{00A0}0712\u{00A0}1981\u{00A0}2874",
        "61\u{202F}1090\u{202F}1014\u{202F}0000\u{202F}0712\u{202F}1981\u{202F}2874",
        "\u{202D}61 1090 1014 0000 0712 1981 2874\u{202C}",
        "61\u{200D}109010140000071219812874"
    ])
    func `AC-1 reads the spelling as its 26 digits`(text: String) {
        #expect(formatter.digits(from: text) == valid)
    }

    @Test(arguments: ["98109010140000071219810074", "02109010140000071219810056"])
    func `AC-2 reads check digits 98 and 02`(text: String) {
        #expect(formatter.digits(from: text) == text)
    }

    @Test(arguments: [
        "61 1090 1014 0000 0712 1981 2875",
        "01109010140000071219810074",
        "99109010140000071219810056"
    ])
    func `AC-3 refuses wrong check digits`(text: String) {
        #expect(formatter.digits(from: text) == nil)
    }

    @Test(arguments: [
        "6110901014000007121981287",
        "611090101400000712198128740",
        "",
        "   ",
        "61-1090-1014-0000-0712-1981-2874",
        "DE61109010140000071219812874",
        "61 1090 1014 0000 0712 1981 287A",
        "61PL109010140000071219812874",
        "٦١109010140000071219812874"
    ])
    func `AC-4 refuses malformed text`(text: String) {
        #expect(formatter.digits(from: text) == nil)
    }

    @Test(arguments: [
        ("61109010140000071219812874", "61 1090 1014 0000 0712 1981 2874"),
        ("02109010140000071219810056", "02 1090 1014 0000 0712 1981 0056")
    ])
    func `AC-5 writes the grouped text`(digits: String, grouped: String) {
        #expect(formatter.text(for: digits) == grouped)
    }

    @Test(arguments: [
        "61109010140000071219812875",
        "6110901014000007121981287",
        "61 1090 1014 0000 0712 1981 2874",
        "PL61109010140000071219812874",
        "",
        "٦١109010140000071219812874"
    ])
    func `AC-6 gives no text for anything the reader would not give`(digits: String) {
        #expect(formatter.text(for: digits) == nil)
    }
}
