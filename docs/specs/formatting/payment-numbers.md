# Payment numbers
Status: Implemented · Value: 3 · Estimated cost: 2 · Actual cost: $3.72 (4 sessions) · Level: capability · Repo: UtilitiesKit · Feature: formatting · Module or target: UtilitiesKit, UtilitiesKitTests · Depends on: —

## Goal
Polish bank account numbers (NRB) and Polish phone numbers as a user types or pastes them, read to their digits or refused, and the digits written back as the grouped text people recognize. An account number may carry spaces and a `PL` prefix and must have 26 digits with valid check digits; a phone number may carry spaces, hyphens and a `+48` or `0048` prefix and must have 9 digits, the first not 0 (Q-1, Q-5). The digits are what an app stores; the grouped text is what it shows.

## Scope
- In:
  - Two new public types in UtilitiesKit, `AccountNumberFormatter` and `PhoneNumberFormatter` (Q-2), each reading typed text to digits and writing digits as grouped text
  - Swift Testing tests for them in UtilitiesKitTests and SwiftLint for the new sources
  - Owners: `UtilitiesKit/README.md`, `UtilitiesKit/CLAUDE.md` (the `Locale` rule, BR-9), `docs/specs/README.md` and `docs/specs/formatting/formatting.md`
- Out:
  - Whether an empty field means "none", and which values a form keeps: the caller, e.g. HomeBudgetApps reminders/payee-details BR-4, BR-5
  - A reason for a refusal (too short, wrong check digits): `nil` (Q-3)
  - Formatting as the user types (live grouping in the field): the caller shows the text this spec writes once the value is read
  - Foreign IBANs and phone numbers outside Poland, a country parameter: HomeBudgetApps `nice-to-have.md` › Foreign payee accounts
  - Checking a phone number's operator prefix (mobile or landline) or a bank's sort code against a bank list: no story needs it
  - Copy, a String Catalog, a locale: the text is the same in every language (BR-7)
  - A release tag and `CHANGELOG.md`

## Glossary
| PL | EN | Meaning |
|---|---|---|
| Numer rachunku (NRB) | Account number (NRB) | A Polish bank account number: 26 digits, the first two the check digits; with the `PL` prefix it is the Polish IBAN |
| Cyfry kontrolne | Check digits | The NRB's first two digits, 02 to 98, that make the IBAN check (ISO 13616, mod 97) give 1 |
| Numer telefonu | Phone number | A Polish phone number: 9 digits, the first not 0, without the country code |
| Tekst pogrupowany | Grouped text | Digits split by single spaces as people write them: `61 1090 1014 0000 0712 1981 2874`, `600 123 456` |

## User stories
- US-1 As a user I want to type or paste an account number with spaces and with or without `PL`, so that I don't have to clean it up first.
- US-2 As a user I want a mistyped account number refused, so that money doesn't go to a wrong account.
- US-3 As a user I want to type a phone number with spaces, hyphens or `+48`, so that I can paste it from my contacts as it is.
- US-4 As a user I want a saved account number or phone shown grouped, so that I can read and compare it at a glance.
- US-5 As a Core developer I want one reader and writer per kind of number, so that every module stores and shows the same digits the same way.

## Data
- `AccountNumberFormatter`: public `Sendable` struct, `init()`:
  - `digits(from text: String) -> String?` — the 26 digits of a valid NRB, or `nil` (BR-1, BR-2, BR-3)
  - `text(for digits: String) -> String?` — the grouped text of 26 valid digits, or `nil` (BR-4)
- `PhoneNumberFormatter`: public `Sendable` struct, `init()`:
  - `digits(from text: String) -> String?` — the 9 digits of a Polish phone number, or `nil` (BR-5)
  - `text(for digits: String) -> String?` — the grouped text of 9 valid digits, or `nil` (BR-6)
- Use: `AccountNumberFormatter().digits(from: "PL61 1090 1014 0000 0712 1981 2874")` gives "61109010140000071219812874", whose text is "61 1090 1014 0000 0712 1981 2874"; `PhoneNumberFormatter().digits(from: "+48 600-123-456")` gives "600123456", whose text is "600 123 456"

## Rules
- BR-1 Account number text: any Unicode whitespace (e.g. spaces, non-breaking spaces, tabs, line breaks) and any invisible format character (Unicode general category Cf, e.g. U+202D and U+202C, which Contacts on the Mac puts around a copied phone number) anywhere in the text is ignored (Q-4). What is left is an optional `PL` prefix, in any letter case, followed by ASCII digits only; any other character (a hyphen, a dot, another letter, a non-ASCII digit, a `PL` not at the start) refuses the text.
- BR-2 The digits are exactly 26; more or fewer refuse the text. The empty text, and one of ignored characters only, is refused.
- BR-3 The check digits are 02 to 98, and the IBAN check gives 1: the 24 digits after the check digits, then 2521 (`PL`), then the check digits, as one number mod 97. Otherwise the text is refused. "61 1090 1014 0000 0712 1981 2874" is valid; "61 1090 1014 0000 0712 1981 2875" and "01 1090 1014 0000 0712 1981 0074", whose mod 97 gives 1, are refused.
- BR-4 Account grouped text: the two check digits, then the other 24 in six groups of four, each group after one ASCII space, no prefix: "61 1090 1014 0000 0712 1981 2874". Only a string the reader would give (26 ASCII digits passing BR-3) has text; any other string, spaces or a prefix included, gives `nil`.
- BR-5 Phone text: the characters BR-1 ignores and the keyboard hyphen `-` (U+002D) anywhere in the text are ignored. What is left is an optional `+48` or `0048` prefix followed by exactly 9 ASCII digits, the first 1 to 9 (Q-5); anything else (8 or 10 digits, a first digit 0, another country code, `48` without `+` or `00`, a `+` elsewhere, parentheses, another dash such as an en dash (Q-6), a letter, a non-ASCII digit, the empty text) refuses the text. The result is the 9 digits without the prefix.
- BR-6 Phone grouped text: the 9 digits in three groups of three, joined by one ASCII space, no prefix: "600 123 456". Only a string the reader would give (9 ASCII digits, the first 1 to 9) has text; any other string gives `nil`.
- BR-7 Both formatters read nothing but their argument: no locale, calendar, process state or copy, so the same input gives the same output on every call, in every language. Every text BR-4 or BR-6 gives is read by the same formatter's `digits(from:)` back to the same digits.
- BR-8 Sources follow UtilitiesKit's rules (Foundation only, one type per file, no singleton member access); both types are plain value types safe for concurrent calls, with no static or shared instance.
- BR-9 Owners are updated in the same change: `UtilitiesKit/README.md`'s status line names `AccountNumberFormatter` and `PhoneNumberFormatter`; `UtilitiesKit/CLAUDE.md`'s rule that other formatters and parsers take an injected `Locale` excepts those whose output is the same in every locale (Q-7); `docs/specs/README.md` and `docs/specs/formatting/formatting.md` carry the formatting/payment-numbers row in sync with the spec's status.

## Screens
- HomeBudgetApps reminders/payee-details: the account number and recipient phone read from the user's text (its BR-4, BR-5); reminders/payee-details/show-payee: the stored digits shown grouped.

## Acceptance criteria
- AC-1 Given `AccountNumberFormatter`, when "61109010140000071219812874", "61 1090 1014 0000 0712 1981 2874", "PL61 1090 1014 0000 0712 1981 2874", "pl61109010140000071219812874", "  PL 61 1090 1014 0000 0712 1981 2874\n", "61\u{00A0}1090\u{00A0}1014\u{00A0}0000\u{00A0}0712\u{00A0}1981\u{00A0}2874", the same with "\u{202F}" for each "\u{00A0}", "\u{202D}61 1090 1014 0000 0712 1981 2874\u{202C}" and "61\u{200D}109010140000071219812874" are read, then each gives "61109010140000071219812874" (BR-1, BR-2, BR-3).
- AC-2 Given `AccountNumberFormatter`, when "98109010140000071219810074" and "02109010140000071219810056" are read, then each gives its digits (BR-3).
- AC-3 Given `AccountNumberFormatter`, when "61 1090 1014 0000 0712 1981 2875" (wrong check digits), "01109010140000071219810074" and "99109010140000071219810056" (each passing mod 97 with check digits outside 02 to 98) are read, then each is `nil` (BR-3).
- AC-4 Given `AccountNumberFormatter`, when "6110901014000007121981287" (25 digits), "611090101400000712198128740" (27), "", "   ", "61-1090-1014-0000-0712-1981-2874", "DE61109010140000071219812874", "61 1090 1014 0000 0712 1981 287A", "61PL109010140000071219812874" and the AC-1 digits with "٦١" for "61" are read, then each is `nil` (BR-1, BR-2).
- AC-5 Given `AccountNumberFormatter`, when the text of "61109010140000071219812874" and "02109010140000071219810056" is written, then it is "61 1090 1014 0000 0712 1981 2874" and "02 1090 1014 0000 0712 1981 0056" (BR-4).
- AC-6 Given `AccountNumberFormatter`, when the text of "61109010140000071219812875", "6110901014000007121981287", "61 1090 1014 0000 0712 1981 2874", "PL61109010140000071219812874", "" and the AC-5 digits with "٦١" for "61" is written, then each is `nil` (BR-4).
- AC-7 Given `PhoneNumberFormatter`, when "600123456", "600 123 456", "600-123-456", "+48 600 123 456", "+48-600-123-456", "0048600123456", " 0048 600 123 456 ", "600\u{00A0}123\u{00A0}456", "\u{202D}+48 600 123 456\u{202C}" and "600\u{200D}123\u{200D}456" are read, then each gives "600123456" (BR-5).
- AC-8 Given `PhoneNumberFormatter`, when "60012345" (8 digits), "6001234567" (10), "", "  ", "+49 600 123 456", "48600123456", "+48 +600 123 456", "(+48) 600 123 456", "600 123 45a", "600.123.456", "600–123–456" (en dashes), "000123456", "0048 600 12", "+48 060 012 345" and "٦٠٠١٢٣٤٥٦" are read, then each is `nil` (BR-5).
- AC-9 Given `PhoneNumberFormatter`, when the text of "600123456" is written, then it is "600 123 456"; the text of "60012345", "6001234567", "600 123 456", "+48600123456", "004860012", "٦٠٠١٢٣٤٥٦" and "" is `nil` (BR-6).
- AC-10 Given every text AC-5 and AC-9 give, when the same formatter reads it, then it gives back the digits written (BR-7).
- AC-11 (code review) Given UtilitiesKit, then `AccountNumberFormatter` and `PhoneNumberFormatter` are public `Sendable` structs with the members Data defines, each in its own file, and the increment adds no other public type, static or shared instance, `Locale` read, copy, String Catalog, resource or package dependency (Data, BR-7, BR-8).
- AC-12 The lint command, the tests command (Polish and English configurations) and the `UtilitiesKit` iOS build command from `UtilitiesKit/CLAUDE.md` › Commands succeed with no warnings, and the tests run UtilitiesKitTests (BR-8).
- AC-13 (code review) Given `UtilitiesKit/README.md`, then its status line names `AccountNumberFormatter` and `PhoneNumberFormatter`; given `UtilitiesKit/CLAUDE.md`, then its `Locale` rule carries the exception of BR-9; given `docs/specs/README.md` and `docs/specs/formatting/formatting.md`, then the formatting/payment-numbers row carries the spec's status (BR-9).

## Copy
No copy of its own: the grouped text is digits and spaces in every language.

## Open questions
- —

## Changelog
- 2026-12-10 Drafted from the placeholder: `AccountNumberFormatter` and `PhoneNumberFormatter`, each `digits(from:)` and `text(for:)`, `nil` on refusal (Q-1–Q-3). Value 3: reminders/payee-details, itself Value 3, cannot read or show an account number or phone without it; Estimated cost 2: two small Foundation-only value types and their tests, no locale, copy or concurrency (create-spec)
- 2026-12-10 Round 1: both readers ignore invisible format characters, so a number pasted from Contacts is read (Q-4); phone digits start with 1 to 9, reading and writing (Q-5); only the keyboard hyphen is ignored (Q-6); any Unicode whitespace is ignored; `UtilitiesKit/CLAUDE.md`'s `Locale` rule gets an exception (Q-7); ACs for non-ASCII digits when writing. Value and Estimated cost unchanged (review-spec)
- 2026-12-10 Revalidation: AC-1 and AC-7 also read an invisible character between digits (BR-1); Value and Estimated cost unchanged; Approved (review-spec)
- 2026-12-10 Implemented: [plan](../../plans/formatting/payment-numbers.md), 4a76c64..d906719
