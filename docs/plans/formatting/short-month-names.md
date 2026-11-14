# Short month names — implementation plan
Spec: UtilitiesKit/docs/specs/formatting/short-month-names.md
Repo: UtilitiesKit
Status: Done
Run base: 4422a5a76e0293e95214d718925bf947a9eaee79
Depends on: —

## Slices
### S1 — Core: shortMonthNames
- ACs: AC-1, AC-2
- Area: UtilitiesKit/Sources/UtilitiesKit/Formatting, UtilitiesKit/Tests/UtilitiesKitTests
- Depends on: —
- Skills: —
- Review: full
- Builds: `DisplayDateFormatter.shortMonthNames` in `DisplayDateFormatter+ShortMonthNames.swift`: the short standalone month names of the formatter's calendar and locale in month order, calendar's locale set to the formatter's locale, no capitalization, no stored state beyond a reused Foundation formatter under the store's guard (BR-1, BR-2); tests in `DisplayDateFormatterShortMonthNamesTests.swift` for pl_PL, en_US, en_GB and ja_JP
- Done when: tests `AC-1`, `AC-2` pass in both configurations of `UtilitiesKit.xctestplan`; lint clean; `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —
- Canvas: —

### S2 — Core: yearText and its range
- ACs: AC-3, AC-4, AC-5, AC-6, AC-10
- Area: UtilitiesKit/Sources/UtilitiesKit/Formatting, UtilitiesKit/Tests/UtilitiesKitTests
- Depends on: S1
- Skills: —
- Review: full
- Builds: `DisplayDateFormatter.yearText(year:) -> String?` in `DisplayDateFormatter+YearText.swift`: the year alone in the formatter's locale and calendar, read as the month title reads its year, `nil` outside 1...9999, no stored state beyond a reused Foundation formatter under the store's guard (BR-1, BR-3, BR-4); tests in `DisplayDateFormatterYearTextTests.swift` for pl_PL, en_GB, ja_JP, the range edges and the month-title cross-check for 1, 2026 and 9999; AC-10 reviewed: public computed property and public method as Data defines, derived from stored locale, calendar and time zone, formatters created once per instance
- Done when: tests `AC-3`, `AC-4`, `AC-5`, `AC-6` pass in both configurations; S1 tests still pass; AC-10 reviewed against Data; lint clean; `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —
- Canvas: —

### S3 — Core: time zones, process fallback and locale robustness
- ACs: AC-7, AC-8, AC-9
- Area: UtilitiesKit/Tests/UtilitiesKitTests (Sources/UtilitiesKit/Formatting only if a test exposes a defect)
- Depends on: S1, S2
- Skills: —
- Review: full
- Builds: tests in `DisplayDateFormatterShortMonthNamesTests.swift` and `DisplayDateFormatterYearTextTests.swift` for Pacific/Kiritimati and Pago_Pago against Europe/Warsaw (BR-5), the no-argument formatter against the process language, and pl_PL, en_GB, ja_JP, ar_SA, hi_IN: 12 non-empty names and non-empty year text; no `Locale.current`, `Calendar.current` or `TimeZone.current` call
- Done when: tests `AC-7`, `AC-8`, `AC-9` pass in the Polish (pl, PL) and English (en, GB) configurations; S1 and S2 tests still pass; lint clean; `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —
- Canvas: —

### S4 — Owners and verification
- ACs: AC-11, AC-12, AC-13
- Area: UtilitiesKit/README.md, UtilitiesKit/docs/specs/README.md, UtilitiesKit/docs/specs/formatting/formatting.md; review scope also UtilitiesKit/Sources/UtilitiesKit/Formatting and UtilitiesKit/Package.swift
- Depends on: S1, S2, S3
- Skills: —
- Review: diff-only
- Builds: `UtilitiesKit/README.md` status line naming short month names and the year among `DisplayDateFormatter`'s outputs (BR-7); the two spec index rows kept in sync with the spec's status
- Done when: AC-11 reviewed (Foundation-only imports, no copy, String Catalog or resource, no public type, no `Date()`, `Locale.current`, `Calendar.current` or `TimeZone.current` read, `Package.swift` unchanged); AC-12: lint, the Polish and English test-plan configurations and the `UtilitiesKit` iOS build succeed with no warnings and run UtilitiesKitTests; AC-13 reviewed (README status line, both index rows)
- Manual ACs: —
- Canvas: —

## AC coverage
| AC | Slice | Verified by |
|---|---|---|
| AC-1 | S1 | tests `AC-1` (Polish short names, lowercase) |
| AC-2 | S1 | tests `AC-2` (en_US, en_GB, ja_JP) |
| AC-3 | S2 | tests `AC-3` (pl_PL years 2026, 1, 999, 9999; en_GB) |
| AC-4 | S2 | tests `AC-4` (ja_JP "2026年") |
| AC-5 | S2 | tests `AC-5` (0, −1, 10000 give nil) |
| AC-6 | S2 | tests `AC-6` (year text inside January and December titles) |
| AC-7 | S3 | tests `AC-7` (Kiritimati, Pago_Pago equal Warsaw) |
| AC-8 | S3 | tests `AC-8` (no-argument formatter, Polish and English configurations) |
| AC-9 | S3 | tests `AC-9` (pl_PL, en_GB, ja_JP, ar_SA, hi_IN) |
| AC-10 | S2 | review (public API shape, no new stored state, formatters reused) |
| AC-11 | S4 | review (imports, no copy or resources, no process reads) |
| AC-12 | S4 | lint, Polish and English test-plan runs, iOS build |
| AC-13 | S4 | review (README status line, both index rows) |

## Manual verification
- — Every AC is automated or code review.

## Out of scope
- Wide names, very short and narrow names, abbreviated names inside a date sentence, a year with a month or day, capitalization, parsing back, the Month Picker (spec Scope: Out)

## Progress
| Slice | Status | Base | Head | Review |
|---|---|---|---|---|
| S1 | Done | 4422a5a | d5e304b | 0 fixed / 0 rejected |
| S2 | Done | d5e304b | 7ed9e1e | 0 fixed / 0 rejected |
| S3 | Done | 7ed9e1e | c8c7a1b | 0 fixed / 0 rejected |
| S4 | Done | c8c7a1b | a1e952d | 0 fixed / 0 rejected |

## Open questions
- None
