import Testing
import UtilitiesKit

internal struct PhoneNumberFormatterTests {
    private let formatter = PhoneNumberFormatter()

    @Test(arguments: [
        "600123456",
        "600 123 456",
        "600-123-456",
        "+48 600 123 456",
        "+48-600-123-456",
        "0048600123456",
        " 0048 600 123 456 ",
        "600\u{00A0}123\u{00A0}456",
        "\u{202D}+48 600 123 456\u{202C}",
        "600\u{200D}123\u{200D}456"
    ])
    func `AC-7 reads the spelling as its 9 digits`(text: String) {
        #expect(formatter.digits(from: text) == "600123456")
    }

    @Test(arguments: [
        "60012345",
        "6001234567",
        "",
        "  ",
        "+49 600 123 456",
        "48600123456",
        "+48 +600 123 456",
        "(+48) 600 123 456",
        "600 123 45a",
        "600.123.456",
        "600\u{2013}123\u{2013}456",
        "000123456",
        "0048 600 12",
        "+48 060 012 345",
        "٦٠٠١٢٣٤٥٦"
    ])
    func `AC-8 refuses the text`(text: String) {
        #expect(formatter.digits(from: text) == nil)
    }

    @Test
    func `AC-9 writes the grouped text`() {
        #expect(formatter.text(for: "600123456") == "600 123 456")
    }

    @Test(arguments: [
        "60012345",
        "6001234567",
        "600 123 456",
        "+48600123456",
        "004860012",
        "٦٠٠١٢٣٤٥٦",
        ""
    ])
    func `AC-9 gives no text for anything the reader would not give`(digits: String) {
        #expect(formatter.text(for: digits) == nil)
    }
}
