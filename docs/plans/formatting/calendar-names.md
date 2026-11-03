# Calendar names — implementation plan
Spec: UtilitiesKit/docs/specs/formatting/calendar-names.md
Repo: UtilitiesKit
Status: Done
Run base: b1fd1ad3095ac9e2030ef70a3cb4647c842228a4
Depends on: —

## Slices
### S1 — Core: WeekdayName and weekdayNames in week order
- ACs: AC-1, AC-2, AC-3, AC-13
- Area: UtilitiesKit/Sources/UtilitiesKit/Formatting, UtilitiesKit/Tests/UtilitiesKitTests
- Depends on: —
- Skills: —
- Review: full
- Builds: `WeekdayName` (`Sources/UtilitiesKit/Formatting/WeekdayName.swift`: public `Hashable`, `Sendable` struct with `weekday: Int`, `name: String`, public `init(weekday:name:)`); `DisplayDateFormatter.weekdayNames` in `DisplayDateFormatter+CalendarNames.swift`: seven entries from the formatter's calendar (locale set to the formatter's locale as the month title does) starting at its first weekday and wrapping, each name the wide standalone weekday name for that number as the locale writes it, no capitalization, no stored state or shared formatter (BR-1, BR-2, BR-3); tests in `DisplayDateFormatterCalendarNamesTests.swift` for pl_PL, en_US, en_GB, ja_JP and a Polish calendar with `firstWeekday` 4
- Done when: tests `AC-1`, `AC-2`, `AC-3`, `AC-13` pass in both configurations of `UtilitiesKit.xctestplan`; lint clean; `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —

### S2 — Core: monthNames
- ACs: AC-4, AC-9
- Area: UtilitiesKit/Sources/UtilitiesKit/Formatting, UtilitiesKit/Tests/UtilitiesKitTests
- Depends on: S1
- Skills: —
- Review: full
- Builds: `DisplayDateFormatter.monthNames` in `DisplayDateFormatter+CalendarNames.swift`: the wide standalone month names of the formatter's calendar and locale in month order, never capitalized, added, dropped or reordered (BR-4); tests in `DisplayDateFormatterCalendarNamesTests.swift` for pl_PL, en_US and ja_JP; AC-9 reviewed: both outputs are public computed properties on the stored locale, calendar and time zone with no new stored state, and `WeekdayName` is as in Data
- Done when: test `AC-4` passes in both configurations; S1 tests still pass; AC-9 reviewed against Data; lint clean; `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —

### S3 — Core: time zones, process fallback and locale robustness
- ACs: AC-5, AC-6, AC-8
- Area: UtilitiesKit/Tests/UtilitiesKitTests (Sources/UtilitiesKit/Formatting only if a test exposes a defect)
- Depends on: S1, S2
- Skills: —
- Review: full
- Builds: tests in `DisplayDateFormatterCalendarNamesTests.swift` for Pacific/Kiritimati and Pacific/Pago_Pago against Europe/Warsaw (BR-5); the no-argument formatter checked by weekday number and first month against the process language, with the first-weekday preference not asserted (BR-5, Q-3); pl_PL, en_GB, ja_JP, ar_SA, hi_IN: seven distinct weekdays 1...7, non-empty names, 12 non-empty Gregorian month names; no `Locale.current`, `Calendar.current` or `TimeZone.current` call
- Done when: tests `AC-5`, `AC-6`, `AC-8` pass in the Polish (pl, PL) and English (en, GB) configurations; S1 and S2 tests still pass; lint clean; `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —

### S4 — Owners and verification
- ACs: AC-10, AC-11, AC-12
- Area: UtilitiesKit/README.md, UtilitiesKit/docs/specs/README.md, UtilitiesKit/docs/specs/formatting/formatting.md; review scope also UtilitiesKit/Sources/UtilitiesKit/Formatting and UtilitiesKit/Package.swift
- Depends on: S1, S2, S3
- Skills: —
- Review: diff-only
- Builds: `UtilitiesKit/README.md` status line naming `DisplayDateFormatter` and `WeekdayName` (BR-7); the two spec index rows kept in sync with the spec's status
- Done when: AC-10 reviewed (Foundation-only imports, no copy, String Catalog or resource, no `Date()`, `Locale.current`, `Calendar.current` or `TimeZone.current` read, `Package.swift` unchanged); AC-11: lint, the Polish and English test-plan configurations and the `UtilitiesKit` iOS build from `UtilitiesKit/CLAUDE.md` › Commands succeed with no warnings and run UtilitiesKitTests; AC-12 reviewed (README status line, both index rows)
- Manual ACs: —

## AC coverage
| AC | Slice | Verified by |
|---|---|---|
| AC-1 | S1 | tests `AC-1` (Polish names and weekdays 2...7, 1, lowercase) |
| AC-2 | S1 | tests `AC-2` (en_US, en_GB) |
| AC-3 | S1 | tests `AC-3` (ja_JP) |
| AC-4 | S2 | tests `AC-4` (pl_PL, en_US, ja_JP month names) |
| AC-5 | S3 | tests `AC-5` (Kiritimati, Pago_Pago equal Warsaw) |
| AC-6 | S3 | tests `AC-6` (no-argument formatter, Polish and English configurations) |
| AC-8 | S3 | tests `AC-8` (pl_PL, en_GB, ja_JP, ar_SA, hi_IN) |
| AC-9 | S2 | review (public computed properties, no stored state, `WeekdayName` shape) |
| AC-10 | S4 | review (imports, no copy or resources, no process reads) |
| AC-11 | S4 | lint, Polish and English test-plan runs, iOS build |
| AC-12 | S4 | review (README status line, both index rows) |
| AC-13 | S1 | tests `AC-13` (firstWeekday 4) |

## Manual verification
- — Every AC is automated or code review.

## Out of scope
- Short, very short and narrow names, other date outputs, parsing names back, alternative month names, `ReminderWeekday` and the picker (spec Scope: Out)

## Progress
| Slice | Status | Base | Head | Review |
|---|---|---|---|---|
| S1 | Done | b1fd1ad | 34487ea | 0 fixed / 0 rejected |
| S2 | Done | 34487ea | db5c4fe | 0 fixed / 0 rejected |
| S3 | Done | db5c4fe | d9808c1 | 0 fixed / 0 rejected |
| S4 | Done | d9808c1 | e9e402b | 0 fixed / 0 rejected |

## Open questions
- None
