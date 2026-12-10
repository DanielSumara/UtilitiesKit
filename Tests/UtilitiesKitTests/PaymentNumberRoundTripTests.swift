import Testing
import UtilitiesKit

internal struct PaymentNumberRoundTripTests {
    @Test(arguments: ["61109010140000071219812874", "02109010140000071219810056"])
    func `AC-10 the account formatter reads back the digits it wrote`(digits: String) {
        let formatter = AccountNumberFormatter()
        let text = formatter.text(for: digits)
        #expect(text != nil)
        #expect(formatter.digits(from: text ?? "") == digits)
    }

    @Test
    func `AC-10 the phone formatter reads back the digits it wrote`() {
        let formatter = PhoneNumberFormatter()
        let text = formatter.text(for: "600123456")
        #expect(text != nil)
        #expect(formatter.digits(from: text ?? "") == "600123456")
    }
}
