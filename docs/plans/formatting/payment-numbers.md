# Payment numbers — implementation plan
Spec: UtilitiesKit/docs/specs/formatting/payment-numbers.md
Repo: UtilitiesKit
Status: Done
Run base: 4a76c6462fdb7a49c2316fee9e07d5a98c8d100e
Depends on: —

## Slices
### S1 — Core: AccountNumberFormatter
- ACs: AC-1, AC-2, AC-3, AC-4, AC-5, AC-6
- Area: UtilitiesKit/Sources/UtilitiesKit/Formatting, UtilitiesKit/Tests/UtilitiesKitTests
- Depends on: —
- Skills: —
- Review: full
- Builds: `AccountNumberFormatter.swift` (`Sources/UtilitiesKit/Formatting`): public `Sendable` struct, `init()`, `digits(from:) -> String?` (BR-1 to BR-3) and `text(for:) -> String?` (BR-4); the reader works on `text.unicodeScalars`, not `Character`s, dropping whitespace and general category Cf scalars, then an optional case-insensitive `PL` prefix and 26 ASCII digits, then the mod 97 check with check digits 02 to 98; `text(for:)` accepts only what the reader would give; no static or shared instance, no `Locale`; tests `AccountNumberFormatterTests.swift` named by AC id for every input of AC-1 to AC-6. Pitfall: an invisible Cf scalar such as U+200D joins the preceding digit into one Swift `Character` ("1\u{200D}" is one `Character`), so filtering `Character`s keeps it and breaks BR-1 and AC-1 ("61\u{200D}109..."); filter and validate `unicodeScalars` (the same for the phone reader in S2, BR-5, AC-7)
- Done when: tests `AC-1` to `AC-6` pass in both configurations of the test plan `UtilitiesKit.xctestplan`; lint (`swiftlint lint --strict --quiet`) clean; `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —

### S2 — Core: PhoneNumberFormatter and round trip
- ACs: AC-7, AC-8, AC-9, AC-10
- Area: UtilitiesKit/Sources/UtilitiesKit/Formatting, UtilitiesKit/Tests/UtilitiesKitTests
- Depends on: S1
- Skills: —
- Review: full
- Builds: `PhoneNumberFormatter.swift` (`Sources/UtilitiesKit/Formatting`): public `Sendable` struct, `init()`, `digits(from:) -> String?` (BR-5; `unicodeScalars`, ignoring the BR-1 characters and U+002D, optional `+48` or `0048` prefix, 9 ASCII digits, first 1 to 9) and `text(for:) -> String?` (BR-6); shares S1's whitespace and Cf scalar filter as one internal helper in its own file, never a second copy and not public (AC-11); tests `PhoneNumberFormatterTests.swift` for AC-7 to AC-9 and `PaymentNumberRoundTripTests.swift` for AC-10 (both formatters read back what `text(for:)` wrote)
- Done when: tests `AC-7` to `AC-10` pass in both configurations; S1 tests still pass; lint clean; `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —

### S3 — Owners and verification
- ACs: AC-11, AC-12, AC-13
- Area: UtilitiesKit/README.md, UtilitiesKit/CLAUDE.md, UtilitiesKit/docs/specs/README.md, UtilitiesKit/docs/specs/formatting/formatting.md; review scope also UtilitiesKit/Sources/UtilitiesKit/Formatting and UtilitiesKit/Package.swift (AC-11)
- Depends on: S1, S2
- Skills: —
- Review: diff-only
- Builds: `UtilitiesKit/README.md`'s status line names `AccountNumberFormatter` and `PhoneNumberFormatter`; `UtilitiesKit/CLAUDE.md`'s `Locale` rule excepts formatters and parsers whose output is the same in every locale (BR-9, Q-7); both spec index rows carry the spec's status
- Done when: AC-13 reviewed (README status line, `CLAUDE.md` exception, both index rows in sync); AC-11 reviewed (two public `Sendable` structs with the Data members, one type per file, no other public type, static or shared instance, `Locale` read, copy, String Catalog, resource or dependency, `Package.swift` unchanged); AC-12: lint, the Polish and English test-plan configurations and the `UtilitiesKit` iOS build succeed with no warnings and the tests run UtilitiesKitTests
- Manual ACs: —

## AC coverage
| AC | Slice | Verified by |
|---|---|---|
| AC-1 | S1 | tests `AC-1` (valid NRB spellings, Unicode whitespace, Cf characters including U+200D between digits) |
| AC-2 | S1 | tests `AC-2` (check digits 98 and 02) |
| AC-3 | S1 | tests `AC-3` (wrong check digits, 01 and 99) |
| AC-4 | S1 | tests `AC-4` (length, characters, prefix position, non-ASCII digits) |
| AC-5 | S1 | tests `AC-5` (grouped text) |
| AC-6 | S1 | tests `AC-6` (`nil` for invalid, grouped, prefixed, empty and non-ASCII strings) |
| AC-7 | S2 | tests `AC-7` (valid phone spellings, prefixes, U+00A0, U+202D, U+200D) |
| AC-8 | S2 | tests `AC-8` (refused phone texts) |
| AC-9 | S2 | tests `AC-9` (phone grouped text and `nil` cases) |
| AC-10 | S2 | tests `AC-10` (round trip for both formatters) |
| AC-11 | S3 | review (public API, one type per file, no locale, copy, resource, dependency, static) |
| AC-12 | S3 | lint, Polish and English test-plan configurations, `UtilitiesKit` iOS build, no warnings |
| AC-13 | S3 | review (README status line, `CLAUDE.md` Locale rule, both index rows) |

## Manual verification
- — Every AC is automated or code review.

## Out of scope
- Whether an empty field means "none" and which values a form keeps: HomeBudgetApps reminders/payee-details
- A refusal reason, live grouping while typing, foreign IBANs and phone numbers, operator prefix and bank list checks
- Copy, a String Catalog or a locale
- A release tag and `CHANGELOG.md`

## Progress
| Slice | Status | Base | Head | Review |
|---|---|---|---|---|
| S1 | Done | 4a76c64 | 4bd2e15 | 0 fixed / 0 rejected |
| S2 | Done | 4bd2e15 | 980ca77 | 0 fixed / 0 rejected |
| S3 | Done | 980ca77 | d906719 | 0 fixed / 0 rejected |

## Open questions
- None
