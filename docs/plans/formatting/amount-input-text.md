# Amount input text — implementation plan
Spec: UtilitiesKit/docs/specs/formatting/amount-input-text.md
Repo: UtilitiesKit
Status: Done
Run base: ad0edd9
Depends on: —

## Slices
### S1 — Core: input text for a known code
- ACs: AC-1, AC-2, AC-3, AC-4, AC-5, AC-7, AC-10
- Area: UtilitiesKit/Sources/UtilitiesKit/Formatting, UtilitiesKit/Tests/UtilitiesKitTests
- Depends on: —
- Skills: —
- Review: full
- Builds: `AmountFormatter+InputText.swift` (extension of `AmountFormatter`): public `inputText(for amount: Decimal, isoCode: String) -> String?`; `nil` when `isKnownCurrency(isoCode:)` is false (BR-2); otherwise ASCII digits built from the amount's decimal value without grouping, no sign, with the separator of BR-5 (comma or dot from the formatter's `locale`, a dot for any other) and, for a non-whole amount, exactly the currency's fraction digits from `AmountFormatter+FractionDigits.swift` (BR-4); a whole amount has no separator; any Foundation formatter used is created once per instance and code and reused as in `AmountFormatterStore` (BR-7); no `Locale.current` read, no static or shared instance; tests `AmountFormatterInputTextTests.swift` (Polish, en_GB, de_DE, en_US, ar_EG; `AmountFormatter()` against the process language read as a stored `let locale: Locale = .current`)
- Done when: tests `AC-1`, `AC-2`, `AC-3`, `AC-4`, `AC-5`, `AC-7`, `AC-10` pass in both configurations of the test plan `UtilitiesKit.xctestplan`; lint (`swiftlint lint --strict --quiet`) clean; `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —
- Canvas: —

### S2 — Core: refused amounts, 38 digits and round trip
- ACs: AC-6, AC-8, AC-9
- Area: UtilitiesKit/Sources/UtilitiesKit/Formatting, UtilitiesKit/Tests/UtilitiesKitTests
- Depends on: S1
- Skills: —
- Review: full
- Builds: in `AmountFormatter+InputText.swift`, `nil` for NaN, a negative amount, more fraction digits than the currency (counted by value, trailing zeros not counted) and more than 38 significant digits (leading zeros and trailing fraction zeros not counted), as the parser of `AmountFormatter+Amount.swift` refuses them (BR-6); never rounded or truncated; tests in `AmountFormatterInputTextTests.swift` for the AC-6 and AC-8 values and a round trip of every AC-1 to AC-5 and AC-8 text through `amount(from:isoCode:)` in the Polish and en_GB formatters
- Done when: tests `AC-6`, `AC-8`, `AC-9` pass in both configurations; S1 tests still pass; lint clean; `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —
- Canvas: —

### S3 — Owners and verification
- ACs: AC-11, AC-12, AC-13
- Area: UtilitiesKit/README.md, UtilitiesKit/docs/specs/README.md, UtilitiesKit/docs/specs/formatting/formatting.md; review scope also UtilitiesKit/Sources/UtilitiesKit/Formatting
- Depends on: S1, S2
- Skills: —
- Review: diff-only
- Builds: `UtilitiesKit/README.md`'s status line says `AmountFormatter` also writes amount input text; the `formatting/amount-input-text` rows in `docs/specs/README.md` and `docs/specs/formatting/formatting.md` carry the spec's status, in sync
- Done when: README status line updated; both rows in sync with the spec status; AC-11 reviewed (public `inputText(for:isoCode:)` with Data's signature, formatter reuse, no new public type, static or shared instance, `Locale.current` read, copy, String Catalog, resource, package dependency or money type); lint, the Polish and English test-plan configurations and the `UtilitiesKit` iOS build succeed with no warnings and run UtilitiesKitTests
- Manual ACs: —
- Canvas: —

## AC coverage
| AC | Slice | Verified by |
|---|---|---|
| AC-1 | S1 | tests `AC-1` (Polish PLN) |
| AC-2 | S1 | tests `AC-2` (en_GB PLN) |
| AC-3 | S1 | tests `AC-3` (whole amounts with zero fraction, "12.500") |
| AC-4 | S1 | tests `AC-4` (JPY, KWD, EUR) |
| AC-5 | S1 | tests `AC-5` (de_DE, en_US, ar_EG) |
| AC-6 | S2 | tests `AC-6` (negative, over-precise, NaN give `nil`) |
| AC-7 | S1 | tests `AC-7` (unknown codes give `nil`) |
| AC-8 | S2 | tests `AC-8` (38 significant digits) |
| AC-9 | S2 | tests `AC-9` (round trip through `amount(from:isoCode:)`) |
| AC-10 | S1 | tests `AC-10` (`AmountFormatter()` follows the process language, both configurations) |
| AC-11 | S3 | review (public signature, reuse, no new public type, static, `Locale.current` read, copy, resource, dependency or money type) |
| AC-12 | S3 | lint, Polish and English test-plan configurations, `UtilitiesKit` iOS build, no warnings |
| AC-13 | S3 | review (README status line, both index rows) |

## Manual verification
- — Every AC is automated or code review.

## Out of scope
- Parsing typed text, a currency's symbol and name: formatting/amount; display text with symbol and grouping: formatting/amount-text
- Rounding or signing an amount the parser refuses
- Any money or amount type in UtilitiesKit, a release tag and `CHANGELOG.md`

## Progress
| Slice | Status | Base | Head | Review |
|---|---|---|---|---|
| S1 | Done | ad0edd9 | e955609 | 1 fixed / 0 rejected |
| S2 | Done | e955609 | a001284 | 1 fixed / 0 rejected |
| S3 | Done | a001284 | 34f5693 | 0 fixed / 0 rejected |

## Open questions
- None
