# Day text — implementation plan
Spec: UtilitiesKit/docs/specs/formatting/day-text.md
Repo: UtilitiesKit
Status: Done
Run base: f0b1a7debdbf4b71f51221673a435fcdbf154477
Depends on: —

## Slices
### S1 — Core: abbreviated weekday and full date in the formatter's locale and calendar
- ACs: AC-1, AC-2, AC-3, AC-4, AC-7, AC-9
- Area: UtilitiesKit/Sources/UtilitiesKit/Formatting, UtilitiesKit/Tests/UtilitiesKitTests
- Depends on: —
- Skills: —
- Review: full
- Builds: `DisplayDateFormatter+DayText.swift` (`Sources/UtilitiesKit/Formatting`): public `abbreviatedWeekday(year:month:day:) -> String?` (template "ccc") and `fullDate(year:month:day:) -> String?` (`dateStyle .full`, `timeStyle .none`); the date is built from a Gregorian calendar in GMT, rendered with the existing `makeFormatter(calendar:)` taking the stored calendar (with its locale), then its `timeZone` set to GMT so the stored time zone is never used (BR-4); no new stored state, no static or shared instance; an internal helper for the GMT date and formatter shared by both outputs; tests `DisplayDateFormatterDayTextTests.swift` for pl_PL 15 and 1 October 2026, en_GB, en_US, ja_JP, the Polish weekdays 12 through 18 October 2026 (lowercase initial) and the Buddhist en_GB formatter
- Done when: tests `AC-1`, `AC-2`, `AC-3`, `AC-4`, `AC-7` pass in both configurations of the test plan `UtilitiesKit.xctestplan`; AC-9 reviewed against Data (public methods returning `String?`, no new stored state, Gregorian date built and rendered in GMT, never the stored time zone); lint (`swiftlint lint --strict --quiet`) clean; `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —

### S2 — Core: validity, time zones and process fallback
- ACs: AC-5, AC-6, AC-8
- Area: UtilitiesKit/Sources/UtilitiesKit/Formatting, UtilitiesKit/Tests/UtilitiesKitTests
- Depends on: S1
- Skills: —
- Review: full
- Builds: in `DisplayDateFormatter+DayText.swift` an explicit guard returning `nil` from both outputs for a year outside 1...9999 (year 10000 is a valid Foundation date; S4 narrows it to 1583...9999) or a month outside 1...12, and `DateComponents.isValidDate(in:)` on the Gregorian GMT calendar for a day the month lacks (29 February 2026, 31 April 2026, day 0 and 32), before any rendering (BR-4); tests in `DisplayDateFormatterDayTextTests.swift` for 29 February 2028 ("wt.", "wtorek, 29 lutego 2028"), every invalid input of AC-5, Pacific/Kiritimati and Pacific/Pago_Pago against the Europe/Warsaw formatter, Pacific/Apia 30 December 2011 ("pt.", "piątek, 30 grudnia 2011"), and the no-argument `DisplayDateFormatter()` compared against the process language read as a stored `let locale: Locale = .current` (UtilitiesKitTests links `UtilitiesKit` only, so no TestUtilitiesKit helper and no `Package.swift` change)
- Done when: tests `AC-5`, `AC-6`, `AC-8` pass in both configurations (Polish expects "czw." and "czwartek, 15 października 2026", English "Thu" and "Thursday, 15 October 2026"); S1 tests still pass; lint clean; `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —

### S3 — Owners and verification
- ACs: AC-10, AC-11, AC-12
- Area: UtilitiesKit/README.md, UtilitiesKit/docs/specs/README.md, UtilitiesKit/docs/specs/formatting/formatting.md; review scope also UtilitiesKit/Sources/UtilitiesKit/Formatting and UtilitiesKit/Package.swift (AC-10)
- Depends on: S1, S2
- Skills: —
- Review: diff-only
- Builds: `UtilitiesKit/README.md`'s status line names the day outputs of `DisplayDateFormatter`
- Done when: `UtilitiesKit/README.md`'s status line names the day outputs of `DisplayDateFormatter`; the `docs/specs/README.md` row and the `formatting/formatting.md` row carry the spec's status, kept in sync (AC-12); AC-10 reviewed (Foundation-only imports in the new sources, no copy, String Catalog or resource, no `Date()`, `Locale.current`, `Calendar.current` or `TimeZone.current` read, `Package.swift` unchanged); AC-11: lint, the Polish and English test-plan configurations and the `UtilitiesKit` iOS build succeed with no warnings and the tests run UtilitiesKitTests
- Manual ACs: —

### S4 — Core: narrow valid years to 1583...9999
- ACs: AC-5, AC-11
- Area: UtilitiesKit/Sources/UtilitiesKit/Formatting, UtilitiesKit/Tests/UtilitiesKitTests
- Depends on: S2, S3
- Skills: —
- Review: full
- Builds: in `DisplayDateFormatter+DayText.swift` the year guard `(1...9999).contains(year)` becomes `(1583...9999).contains(year)` for both outputs (BR-4, Q-5); in `DisplayDateFormatterDayTextTests.swift` the `AC-5` test gains 1 January 1583 ("sob.", "sobota, 1 stycznia 1583") as valid and 15 October 1582, 31 December 1582, 29 February 1500 and 1 January 10000 as `nil` from both outputs
- Done when: tests `AC-5` (all cases of the spec's AC-5 as now worded) pass in both configurations of the test plan; S1 to S3 tests still pass; AC-11 re-verified for the change: lint clean, Polish and English configurations pass with UtilitiesKitTests run, `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —

## AC coverage
| AC | Slice | Verified by |
|---|---|---|
| AC-1 | S1 | tests `AC-1` (Polish 15 and 1 October 2026) |
| AC-2 | S1 | tests `AC-2` (en_GB and en_US 15 October 2026) |
| AC-3 | S1 | test `AC-3` (ja_JP "木", "2026年10月15日 木曜日") |
| AC-4 | S1 | tests `AC-4` (Polish weekdays 12 through 18 October 2026, lowercase initial) |
| AC-5 | S2, S4 | tests `AC-5` (S2: 29 February 2028 valid, impossible dates `nil`; S4: 1 January 1583 valid, 15 October 1582, 31 December 1582, 29 February 1500, 1 January 10000 `nil`) |
| AC-6 | S2 | tests `AC-6` (Kiritimati, Pago_Pago, Apia 30 December 2011) |
| AC-7 | S1 | test `AC-7` (Buddhist en_GB "Thursday, 15 October 2569 BE", "Thu") |
| AC-8 | S2 | tests `AC-8` (no-argument formatter follows the process language) |
| AC-9 | S1 | review (public methods returning `String?`, no new stored state, Gregorian GMT build and render) |
| AC-10 | S3 | review (grep for imports, copy and catalogs, `Date()`, `.current` reads, `Package.swift`) |
| AC-11 | S3, S4 | lint, Polish and English test-plan configurations, `UtilitiesKit` iOS build, no warnings |
| AC-12 | S3 | review (README status line, both index rows) |

## Manual verification
- — Every AC is automated or code review.

## Out of scope
- Other date outputs (short date, medium date, date and time) and parsing date strings: the feature index's Later
- Wide or narrow weekday names in a date column: formatting/calendar-names and the first spec that needs narrow ones
- Capitalizing either output
- A `CalendarDate` or `Date` input: `HomeBudgetApps/docs/nice-to-have.md` › Day text from a CalendarDate
- The date column, the today marker and the VoiceOver label: HomeBudgetApps reminders/due-items/list
- User-facing copy, a String Catalog or resources: the text comes from locale data, not copy
- A release tag and `CHANGELOG.md`

## Progress
| Slice | Status | Base | Head | Review |
|---|---|---|---|---|
| S1 | Done | f0b1a7d | 3007a5d | 0 fixed / 0 rejected |
| S2 | Done | 3007a5d | 32eb79f | 0 fixed / 0 rejected |
| S3 | Done | 32eb79f | 8f3c64f | 0 fixed / 0 rejected |
| S4 | Done | caae5de | 9910f06 | 0 fixed / 0 rejected |

## Open questions
- None
