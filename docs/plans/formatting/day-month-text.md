# Day and month text — implementation plan
Spec: UtilitiesKit/docs/specs/formatting/day-month-text.md
Repo: UtilitiesKit
Status: Done
Run base: 8f24e6a33242a7b1e298604a81541c88350158f7
Depends on: —

## Slices
### S1 — Core: day and month in the formatter's locale and calendar
- ACs: AC-1, AC-2, AC-3, AC-4, AC-5, AC-6, AC-7, AC-8, AC-9
- Area: UtilitiesKit/Sources/UtilitiesKit/Formatting, UtilitiesKit/Tests/UtilitiesKitTests
- Depends on: —
- Skills: —
- Review: full
- Builds: `DisplayDateFormatter+DayMonthText.swift` (`Sources/UtilitiesKit/Formatting`): public `dayMonth(year:month:day:) -> String?` (template "dMMMM" via `setLocalizedDateFormatFromTemplate`, so pl_PL gives the genitive "15 października"); it reuses the date building, validity guard (1583...9999, month, `isValidDate`) and GMT rendering of `gregorianDate(year:month:day:)` in `DisplayDateFormatter+DayText.swift`, whose `private` becomes `internal` (the only change to that file); no new stored state; tests `DisplayDateFormatterDayMonthTextTests.swift` for pl_PL 15 and 1 October 2026, the 15th of every month of 2026, en_GB, en_US, ja_JP, 29 February 2028, 1 January 1583, every invalid input of AC-4, Kiritimati, Pago_Pago, Apia 30 December 2011, Hebrew and Buddhist en_GB, and the no-argument `DisplayDateFormatter()` against the process language read as a stored `let locale: Locale = .current` (UtilitiesKitTests links `UtilitiesKit` only, as in DisplayDateFormatterDayTextTests.swift)
- Done when: tests `AC-1` to `AC-7` pass in both configurations of the test plan `UtilitiesKit.xctestplan`; AC-8 and AC-9 reviewed against Data, BR-1, BR-3 and BR-5 (public `String?` method, no new stored state, Gregorian date built and rendered in GMT never the stored time zone, Foundation only, no copy or resource, no `Date()`, `.current` reads); lint (`swiftlint lint --strict --quiet`) clean; `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —
- Canvas: —

### S2 — Owners and verification
- ACs: AC-10, AC-11
- Area: UtilitiesKit/README.md, UtilitiesKit/docs/specs/README.md, UtilitiesKit/docs/specs/formatting/formatting.md; review scope also UtilitiesKit/Sources/UtilitiesKit/Formatting and UtilitiesKit/Package.swift
- Depends on: S1
- Skills: —
- Review: diff-only
- Builds: `UtilitiesKit/README.md`'s status line names the day-and-month output of `DisplayDateFormatter`
- Done when: the status line names it; the `docs/specs/README.md` row and the `formatting/formatting.md` row carry the spec's status, kept in sync; AC-10: lint, the Polish and English test-plan configurations and the `UtilitiesKit` iOS build succeed with no warnings and the tests run UtilitiesKitTests
- Manual ACs: —
- Canvas: —

## AC coverage
| AC | Slice | Verified by |
|---|---|---|
| AC-1 | S1 | test `AC-1` (Polish 15 and 1 October 2026) |
| AC-2 | S1 | test `AC-2` (Polish 15th of each month of 2026, lowercase) |
| AC-3 | S1 | test `AC-3` (en_GB, en_US, ja_JP) |
| AC-4 | S1 | test `AC-4` (29 February 2028, 1 January 1583 valid; impossible dates, 1582, 1500, year 10000 `nil`) |
| AC-5 | S1 | test `AC-5` (Kiritimati, Pago_Pago, Apia 30 December 2011) |
| AC-6 | S1 | test `AC-6` (Hebrew "4 Heshvan", Buddhist "15 October") |
| AC-7 | S1 | test `AC-7` (no-argument formatter follows the process language) |
| AC-8 | S1 | review (public `String?` method, no new stored state, GMT build) |
| AC-9 | S1 | review (Foundation only, no copy or resource, no `.current` reads) |
| AC-10 | S2 | lint, Polish and English test-plan configurations, `UtilitiesKit` iOS build, no warnings |
| AC-11 | S2 | review (README status line, both index rows) |

## Manual verification
- — Every AC is automated or code review.

## Out of scope
- The year in the text and an abbreviated month: the feature index's Later
- Capitalizing the output
- A `CalendarDate` or `Date` input: `HomeBudgetApps/docs/nice-to-have.md` › Day text from a CalendarDate
- The popover subtitle and the Done rows' status line: HomeBudgetApps reminders/mark-executed/complete-item
- User-facing copy, a String Catalog or resources
- A release tag and `CHANGELOG.md`

## Progress
| Slice | Status | Base | Head | Review |
|---|---|---|---|---|
| S1 | Done | 8f24e6a | d568e48 | 0 fixed / 0 rejected |
| S2 | Done | d568e48 | d5f142d | 0 fixed / 0 rejected |

## Open questions
- None
