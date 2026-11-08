# Amount text — implementation plan
Spec: UtilitiesKit/docs/specs/formatting/amount-text.md
Repo: UtilitiesKit
Status: Done
Run base: f3839a992c64fe2afa3114b2a83d53af0df22440
Depends on: —

## Slices
### S1 — Core: currency-format text for a known code
- ACs: AC-1, AC-2, AC-3, AC-4, AC-8, AC-9
- Area: UtilitiesKit/Sources/UtilitiesKit/Formatting, UtilitiesKit/Tests/UtilitiesKitTests
- Depends on: —
- Skills: —
- Review: full
- Builds: `AmountFormatter+Text.swift` (extension of `AmountFormatter`, file `Sources/UtilitiesKit/Formatting/AmountFormatter+Text.swift`): public `text(for amount: Decimal, isoCode: String) -> String?`, `nil` when `isKnownCurrency(isoCode:)` is false (BR-2), otherwise `amount.formatted(Decimal.FormatStyle.Currency(code: isoCode, locale: locale))` with the formatter's own `locale` (verified on this Mac for pl_PL and en_GB: writes AC-1 to AC-4 as specified, including U+00A0 and the 38-digit value); no `Locale.current` read, no static or shared instance; tests `AmountFormatterTextTests.swift` (Polish and en_GB checks, `AmountFormatter()` against the process language read as a stored `let locale: Locale = .current`; expectations use U+00A0 written as an escape or `\u{00A0}`)
- Done when: tests `AC-1`, `AC-2`, `AC-3`, `AC-4`, `AC-8`, `AC-9` pass in both configurations of the test plan `UtilitiesKit.xctestplan` (Polish expects "120,00 zł", English "PLN 120.00" for AC-9); lint (`swiftlint lint --strict --quiet`) clean; `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —
- Canvas: —

### S2 — Core: rounding half away from zero, signs and 38 digits
- ACs: AC-5, AC-6, AC-7
- Area: UtilitiesKit/Sources/UtilitiesKit/Formatting, UtilitiesKit/Tests/UtilitiesKitTests
- Depends on: S1
- Skills: —
- Review: full
- Builds: in `AmountFormatter+Text.swift`, before formatting, the amount is rounded with `NSDecimalRound(..., scale, .plain)` where scale is the currency's fraction digits from the existing `AmountFormatter+FractionDigits.swift` (BR-4); the rounded `Decimal` is then formatted by S1's style. Foundation's default half-even and `.rounded(rule: .toNearestOrAwayFromZero)` alone are not enough: the first writes 0.005 as "0,00 zł", the second still writes -0.004 as "-0,00 zł". A result equal to zero is formatted as `0`, so no sign is written (BR-5). No binary floating-point conversion (BR-4). Tests in `AmountFormatterTextTests.swift` for 2.675, 0.005, 0.015, 0.004, JPY 1234.5, KWD 1.2345, 12345678901234567.89, 99999999999999999999999999999999999999, and Polish -120, -0.005, -0.004 and en_GB -120, -0.004
- Done when: tests `AC-5`, `AC-6`, `AC-7` pass in both configurations; S1 tests still pass; lint clean; `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —
- Canvas: —

### S3 — Owners and verification
- ACs: AC-10, AC-11, AC-12
- Area: UtilitiesKit/README.md, UtilitiesKit/docs/specs/README.md, UtilitiesKit/docs/specs/formatting/formatting.md; review scope also UtilitiesKit/Sources/UtilitiesKit/Formatting
- Depends on: S1, S2
- Skills: —
- Review: diff-only
- Builds: `UtilitiesKit/README.md`'s status line says `AmountFormatter` also writes amount text; the `formatting/amount-text` rows in `docs/specs/README.md` and `docs/specs/formatting/formatting.md` carry the spec's status, in sync
- Done when: README status line updated; both rows in sync with the spec status; AC-10 reviewed (public `text(for:isoCode:)` with Data's signature; no new public type, static or shared instance, `Locale.current` read, copy, String Catalog, resource, package dependency or money type); lint, the Polish and English test-plan configurations and the `UtilitiesKit` iOS build succeed with no warnings and run UtilitiesKitTests
- Manual ACs: —
- Canvas: —

## AC coverage
| AC | Slice | Verified by |
|---|---|---|
| AC-1 | S1 | tests `AC-1` (Polish PLN 120, 2100, 12345.5, 1234567.891) |
| AC-2 | S1 | tests `AC-2` (en_GB PLN, same amounts) |
| AC-3 | S1 | tests `AC-3` (EUR, USD, GBP in pl_PL and en_GB) |
| AC-4 | S1 | tests `AC-4` (0, 120.5, JPY, KWD, en_GB JPY) |
| AC-5 | S2 | tests `AC-5` (half away from zero, JPY and KWD digits) |
| AC-6 | S2 | tests `AC-6` (38-digit values and grouping) |
| AC-7 | S2 | tests `AC-7` (negatives, negative zero unsigned, Polish and en_GB) |
| AC-8 | S1 | tests `AC-8` ("XYZ", "pln", "PL", "" give `nil`) |
| AC-9 | S1 | tests `AC-9` (`AmountFormatter()` follows the process language, both configurations) |
| AC-10 | S3 | review (public signature, no new public type, static, `Locale.current` read, copy, resource, dependency or money type) |
| AC-11 | S3 | lint, Polish and English test-plan configurations, `UtilitiesKit` iOS build, no warnings |
| AC-12 | S3 | review (README status line, both index rows) |

## Manual verification
- — Every AC is automated or code review.

## Out of scope
- Parsing typed amounts, a currency's symbol and name: formatting/amount
- The home symbol in every language ("120.00 zł" in English) and wrapping the text in copy ("≈ 120,00 zł"): the locale's format and the screen's copy
- Any money or amount type in UtilitiesKit, a release tag and `CHANGELOG.md`

## Progress
| Slice | Status | Base | Head | Review |
|---|---|---|---|---|
| S1 | Done | f3839a9 | 1b9cdc4 | 0 fixed / 0 rejected |
| S2 | Done | 1b9cdc4 | 86afa21 | 0 fixed / 0 rejected |
| S3 | Done | 86afa21 | ecb1e35 | 0 fixed / 0 rejected |

## Open questions
- None
