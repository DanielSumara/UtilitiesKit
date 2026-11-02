# Amount — implementation plan
Spec: UtilitiesKit/docs/specs/formatting/amount.md
Repo: UtilitiesKit
Status: Done
Run base: 4867d5e
Depends on: —

## Slices
### S1 — Core: formatter, currency code check, symbol and name
- ACs: AC-9, AC-10, AC-11
- Area: UtilitiesKit/Sources/UtilitiesKit/Formatting, UtilitiesKit/Tests/UtilitiesKitTests
- Depends on: —
- Skills: —
- Review: full
- Builds: `AmountFormatter` (`Sources/UtilitiesKit/Formatting/AmountFormatter.swift`: public `Sendable` struct holding only a `Locale`; `init(locale: Locale = .autoupdatingCurrent)`; `currencySymbol(isoCode:) -> String?` and `currencyName(isoCode:) -> String?` from the locale's data, as written, no case change; an internal known-code check of three uppercase ASCII letters in `Locale.Currency.isoCurrencies` (BR-4) that returns `nil` otherwise, reused by S2 and S3; no static or shared instance, no `Locale.current` read); tests `AmountFormatterTests.swift` for pl_PL and en_GB symbols and names of PLN, EUR, USD, GBP, and the no-argument formatter compared against the process language read as a stored `let locale: Locale = .current`
- Done when: tests `AC-9`, `AC-10`, `AC-11` pass in both configurations of the test plan `UtilitiesKit.xctestplan`; lint (`swiftlint lint --strict --quiet`) clean; `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —

### S2 — Core: typed amount grammar and unknown codes
- ACs: AC-1, AC-2, AC-3, AC-5, AC-8
- Area: UtilitiesKit/Sources/UtilitiesKit/Formatting, UtilitiesKit/Tests/UtilitiesKitTests
- Depends on: S1
- Skills: —
- Review: full
- Builds: `amount(from:isoCode:) -> Decimal?` in `AmountFormatter` (new file `AmountFormatter+Amount.swift` or the type's file): trims whitespace and newlines; ASCII-digit whole part plain or grouped by one space, no-break space or narrow no-break space (groups of exactly three); optional comma or dot separator and ASCII fraction digits; either part may be empty but not both; no sign, letter, symbol, second separator, exponent or non-ASCII digit; locale-independent parse of the matched text into `Decimal`; `nil` for an unknown code via S1's check (BR-2, BR-4); tests in `AmountFormatterTests.swift` for the listed texts in pl_PL and en_GB, and for the unknown codes in amount, symbol and name outputs
- Done when: tests `AC-1`, `AC-2`, `AC-3`, `AC-5`, `AC-8` pass in both configurations; S1 tests still pass; lint clean; `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —

### S3 — Core: currency fraction digits and significant-digit limit
- ACs: AC-4, AC-6, AC-7
- Area: UtilitiesKit/Sources/UtilitiesKit/Formatting, UtilitiesKit/Tests/UtilitiesKitTests
- Depends on: S1, S2
- Skills: —
- Review: full
- Builds: an internal fraction-digit lookup from Foundation's currency data (PLN 2, JPY 0, KWD 3; not public), applied in `amount(from:isoCode:)`: fraction digits without trailing zeros above the currency's give `nil`, more than 38 significant digits give `nil`, no rounding or truncation, leading zeros and zero allowed (BR-3); tests in `AmountFormatterTests.swift` for the PLN, JPY and KWD texts, the 38- and 39-digit numbers, and "1,234" for PLN (AC-4)
- Done when: tests `AC-4`, `AC-6`, `AC-7` pass in both configurations; S1 and S2 tests still pass; lint clean; `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —

### S4 — Owners and verification
- ACs: AC-12, AC-13, AC-14, AC-15
- Area: UtilitiesKit/README.md, UtilitiesKit/docs/specs/README.md, UtilitiesKit/docs/specs/formatting/formatting.md; review scope also UtilitiesKit/Sources/UtilitiesKit/Formatting and UtilitiesKit/Package.swift (AC-12, AC-13)
- Depends on: S1, S2, S3
- Skills: —
- Review: diff-only
- Builds: `UtilitiesKit/README.md`'s status line names `AmountFormatter`
- Done when: README status line names `AmountFormatter`; the `docs/specs/README.md` row and the `formatting/formatting.md` row carry the spec's status, in sync; AC-12 reviewed (public `Sendable` struct, `init(locale:)` default, the three methods, fraction digits not public, no static or shared instance); AC-13 reviewed (Foundation-only imports, one type per file named after its type, no comments, no copy, String Catalog or resource, no `Locale.current` read, `Package.swift` unchanged); AC-14: lint, the Polish and English test-plan configurations and the `UtilitiesKit` iOS build succeed with no warnings and run UtilitiesKitTests
- Manual ACs: —

## AC coverage
| AC | Slice | Verified by |
|---|---|---|
| AC-1 | S2 | tests `AC-1` (pl_PL and en_GB, "12,5", "12.5", padded) |
| AC-2 | S2 | tests `AC-2` (plain and grouped amounts) |
| AC-3 | S2 | tests `AC-3` (malformed grouping gives `nil`) |
| AC-4 | S3 | tests `AC-4` (separators, empty parts, "1,234" refused for PLN; needs the fraction limit) |
| AC-5 | S2 | tests `AC-5` (sign, letters, symbols, exponent, other digits) |
| AC-6 | S3 | tests `AC-6` (PLN, JPY, KWD fraction digits) |
| AC-7 | S3 | tests `AC-7` (zero, leading zeros, 38 and 39 digits) |
| AC-8 | S2 | tests `AC-8` (unknown codes in all three outputs) |
| AC-9 | S1 | tests `AC-9` (symbols in pl_PL and en_GB) |
| AC-10 | S1 | tests `AC-10` (names in pl_PL and en_GB) |
| AC-11 | S1 | test `AC-11` (no-argument formatter follows the process language) |
| AC-12 | S4 | review (public API shape, no static or shared instance) |
| AC-13 | S4 | review (imports, one type per file, no comments, no copy, `Package.swift`) |
| AC-14 | S4 | lint, Polish and English test-plan configurations, `UtilitiesKit` iOS build, no warnings |
| AC-15 | S4 | review (README status line, both index rows) |

## Manual verification
- — Every AC is automated or code review.

## Out of scope
- Formatting a `Decimal` and a code for display: the first screen that shows an amount
- Required or above-zero checks, which currencies a screen offers, public fraction digits: the form, the app, `nice-to-have.md`
- Any money or amount type in UtilitiesKit; `Money` stays in DataKit
- User-facing copy, a String Catalog or resources
- A release tag and `CHANGELOG.md`

## Progress
| Slice | Status | Base | Head | Review |
|---|---|---|---|---|
| S1 | Done | 4867d5e | 1f16e43 | 0 fixed / 0 rejected |
| S2 | Done | 1f16e43 | 0d6f432 | 0 fixed / 0 rejected |
| S3 | Done | 0d6f432 | cec5bed | 0 fixed / 0 rejected |
| S4 | Done | cec5bed | 9814df1 | 0 fixed / 0 rejected |

## Open questions
- None
