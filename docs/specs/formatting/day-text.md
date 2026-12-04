# Day text
Status: Implemented · Actual cost: $7.70 (10 sessions) · Level: capability · Repo: UtilitiesKit · Feature: formatting · Module or target: UtilitiesKit, UtilitiesKitTests · Depends on: formatting/month-title

## Goal
A Gregorian date as display text from the same preconfigured `DisplayDateFormatter`: its abbreviated weekday ("czw.", "Thu") and its full date with the weekday ("czwartek, 15 października 2026", "Thursday, 15 October 2026"), as the locale writes them. The date is always Gregorian, the apps' only date (Q-1); the text is either the requested day or absent, never a neighbouring day (BR-4).

## Scope
- In:
  - `DisplayDateFormatter.abbreviatedWeekday(year:month:day:)`: the date's abbreviated standalone weekday name
  - `DisplayDateFormatter.fullDate(year:month:day:)`: the locale's full date style with the weekday, no time
  - Swift Testing tests for the public API in UtilitiesKitTests and SwiftLint for the new sources
  - Owners: `UtilitiesKit/README.md`, `docs/specs/README.md` and `docs/specs/formatting/formatting.md`
- Out:
  - Other date outputs (short date, medium date, date and time) and parsing date strings: the feature index's Later (formatting/month-title Q-1, Q-3)
  - Wide or narrow weekday names in a date column: formatting/calendar-names owns the wide names; narrow ones go to the first spec that needs them
  - Capitalizing either output: these outputs stay as the locale writes them, as formatting/calendar-names Q-2 decided for names; only the month title capitalizes (formatting/month-title BR-3)
  - A `CalendarDate` or `Date` input: `HomeBudgetApps/docs/nice-to-have.md` › Day text from a CalendarDate (Q-2)
  - The date column, the today marker and the VoiceOver label: HomeBudgetApps reminders/due-items/list
  - User-facing copy, a String Catalog or resources: the text comes from locale data, not copy
  - A release tag and `CHANGELOG.md`

## Glossary
| PL | EN | Meaning |
|---|---|---|
| Data gregoriańska | Gregorian date | A year, month and day of the Gregorian calendar, the date DataKit's `Day` and `CalendarDate` name |
| Skrót dnia tygodnia | Abbreviated weekday | The locale's abbreviated standalone weekday name: "czw.", "Thu", "木" |
| Pełna data | Full date | The locale's full date style with the weekday and no time: "czwartek, 15 października 2026" |

## User stories
- US-1 As a user I want each due date to show its day and abbreviated weekday in my language, so that I see at a glance which day of the week a payment falls on.
- US-2 As a user I want today's date and each row's date read in full, with the weekday, in my language, so that the marker and VoiceOver name the day unambiguously.
- US-3 As a Core developer I want the day outputs from the same formatter as the month title, built from a Gregorian date's year, month and day, so that a `Day` maps to them without conversion and the injected locale, calendar and time zone decide the text.

## Data
- `DisplayDateFormatter` (formatting/month-title Data): adds two methods derived from its stored locale and calendar; the stored time zone is not used (Q-3); no other state
  - `abbreviatedWeekday(year: Int, month: Int, day: Int) -> String?` — the Gregorian date's abbreviated standalone weekday name (BR-2); `nil` for a date that does not exist (BR-4)
  - `fullDate(year: Int, month: Int, day: Int) -> String?` — the Gregorian date in the locale's full date style, no time (BR-3); `nil` for a date that does not exist (BR-4)
- Input: `year`, `month` and `day` always name a Gregorian date, whatever the formatter's calendar (Q-1); valid when `year` is in 1583...9999 (Q-5), `month` in 1...12 and `day` in 1 through that month's last Gregorian day
- Use: `DisplayDateFormatter(locale: locale, calendar: calendar, timeZone: timeZone).fullDate(year: 2026, month: 10, day: 15)` gives "czwartek, 15 października 2026"; a Core passes a `Day`'s year, month and day

## Rules
- BR-1 Both outputs come from the preconfigured formatter of formatting/month-title BR-1: the stored locale and calendar decide the text, and the stored time zone is not used (Q-3). They read no process locale, calendar or time zone inside the methods, add no stored state, and use no shared or static formatter instance.
- BR-2 `abbreviatedWeekday` is the locale's abbreviated standalone name of the date's weekday, as the locale writes it: "pon.", "wt.", "śr.", "czw.", "pt.", "sob.", "niedz." in pl_PL; "Thu" in en_GB and en_US; "木" in ja_JP. Case, accents, script and the abbreviation's period are the locale's: nothing is capitalized, truncated or taken from copy.
- BR-3 `fullDate` is the date in the locale's full date style with no time: the weekday, day, month and year in the order, grammatical forms and separators the locale uses, as the locale writes them: "czwartek, 15 października 2026" in pl_PL, "Thursday, 15 October 2026" in en_GB, "Thursday, October 15, 2026" in en_US, "2026年10月15日 木曜日" in ja_JP. The parts are never concatenated in a fixed order and nothing is capitalized.
- BR-4 The year, month and day name a Gregorian date, whatever the formatter's calendar (Q-1); the formatter's calendar only renders it, so a Buddhist-calendar formatter in en_GB gives "Thursday, 15 October 2569 BE" for 15 October 2026. The text names exactly that date, whatever the current time and the time zone: the date is built and rendered in one fixed zone, GMT, so no zone's offset or skipped day (Pacific/Apia's 30 December 2011) rolls it into a neighbouring day (Q-3). Years before 1583 are not Gregorian dates for the platform, which reads them as Julian (Q-5). A year outside 1583...9999, a month outside 1...12 or a day the month lacks (0, 32, 29 February 2026) gives `nil` from both outputs, with no text, no crash and no fallback.
- BR-5 The formatter's locale and calendar decide the result, not the process: the same formatter gives the same text for the same date on every call; one built with an explicit locale ignores the process language, while one built with the fallbacks follows the process's autoupdating locale and calendar. Neither the formatter's nor the process's time zone changes either output (Q-3).
- BR-6 The sources import Foundation only, live under `Sources/UtilitiesKit/Formatting`, and follow the repo rules: one type per file, public access on the product's API, and no comments. No package dependency, product, resource or localization is added, and no app type or day type enters the package: the date is three plain `Int`s (Q-2).
- BR-7 Owners are updated in the same change: `UtilitiesKit/README.md`'s status line names the day outputs of `DisplayDateFormatter`; `docs/specs/README.md` and `docs/specs/formatting/formatting.md` carry the formatting/day-text row in sync with the spec's status.

## Screens
- HomeBudgetApps reminders/due-items/list: the date column's abbreviated weekday, the today marker's and VoiceOver's full date (HomeBudgetApps reminders/due-items/list BR-3, HomeBudgetApps reminders/due-items/list BR-5, HomeBudgetApps reminders/due-items/list BR-8).

## Acceptance criteria
A formatter is Polish (pl_PL), Gregorian and Europe/Warsaw unless a check gives another.

- AC-1 Given the Polish formatter, when asked for 15 October 2026, then the abbreviated weekday is "czw." and the full date "czwartek, 15 października 2026"; for 1 October 2026, then "czw." and "czwartek, 1 października 2026" (BR-2, BR-3).
- AC-2 Given a formatter for en_GB, when asked for 15 October 2026, then "Thu" and "Thursday, 15 October 2026"; given en_US, then "Thu" and "Thursday, October 15, 2026" (BR-2, BR-3).
- AC-3 Given a formatter for ja_JP, when asked for 15 October 2026, then "木" and "2026年10月15日 木曜日" (BR-2, BR-3).
- AC-4 Given the Polish formatter, when asked for the abbreviated weekdays of 12 through 18 October 2026, then they are "pon.", "wt.", "śr.", "czw.", "pt.", "sob.", "niedz.", each starting with a lowercase letter (BR-2).
- AC-5 Given the Polish formatter, when asked for 29 February 2028, then "wt." and "wtorek, 29 lutego 2028"; for 1 January 1583, then "sob." and "sobota, 1 stycznia 1583"; when asked for 29 February 2026, 31 April 2026, day 0 or 32 of October 2026, month 0 or 13 of 2026, 15 October 1582, 31 December 1582, 29 February 1500 or 1 January 10000, then both outputs are `nil`, never a neighbouring day (BR-4, Q-5).
- AC-6 Given the Polish formatter with time zone Pacific/Kiritimati (UTC+14), and again with Pacific/Pago_Pago (UTC−11), when asked for 15 October 2026, then both outputs equal those of the Europe/Warsaw formatter; given the Polish formatter with time zone Pacific/Apia, when asked for 30 December 2011, the day that zone skipped, then "pt." and "piątek, 30 grudnia 2011" (BR-4, BR-5).
- AC-7 Given a formatter for en_GB with a Buddhist calendar, when asked for 15 October 2026, then the full date is "Thursday, 15 October 2569 BE" and the abbreviated weekday "Thu": the Gregorian date rendered in the formatter's calendar (BR-4, Q-1).
- AC-8 Given `DisplayDateFormatter()` with no arguments, when asked for 15 October 2026, then both outputs follow the process locale of the test plan's configurations: "czw." and "czwartek, 15 października 2026" in Polish (pl, PL), "Thu" and "Thursday, 15 October 2026" in English (en, GB) (BR-5).
- AC-9 (code review) Given `DisplayDateFormatter`, then `abbreviatedWeekday(year:month:day:)` and `fullDate(year:month:day:)` are public methods returning `String?` as Data defines, derived from the stored locale and calendar with no new stored state, building the date in a Gregorian calendar and building and rendering it in GMT, never the stored time zone (Data, BR-1, BR-4).
- AC-10 (code review) Given this increment's sources, then they import Foundation only, hold no copy, String Catalog or resource, and read no `Date()`, `Locale.current`, `Calendar.current` or `TimeZone.current`; no package dependency or product is added (BR-1, BR-6).
- AC-11 The lint command, the tests command (Polish and English configurations) and the `UtilitiesKit` iOS build command from `UtilitiesKit/CLAUDE.md` › Commands succeed with no warnings, and the tests run UtilitiesKitTests (BR-6).
- AC-12 (code review) Given `UtilitiesKit/README.md`, then its status line names the day outputs of `DisplayDateFormatter`; given `docs/specs/README.md` and `docs/specs/formatting/formatting.md`, then the formatting/day-text row carries the spec's status (BR-7).

## Open questions
- —

## Changelog
- 2026-11-08 Drafted from the placeholder: abbreviated weekday and full date of a Gregorian date given as year, month and day, rendered in the formatter's locale and calendar as the locale writes them; `nil` for a date that does not exist (Q-1, Q-2) (create-spec)
- 2026-11-08 AC-6 drops "whatever the process time zone": tests never change the process zone, its independence is AC-9's code review; Approved (review-spec revalidation)
- 2026-11-08 Valid years narrowed from 1...9999 to 1583...9999, the platform's Gregorian calendar being Julian before 15 October 1582 (implement-increment final review F-2, Q-5); AC-5 gains the 1583 boundary and pre-1583 cases; back to Draft, then Approved (review-spec revalidation 2)
- 2026-11-08 Implemented: [plan](../../plans/formatting/day-text.md), f0b1a7d..9910f06
