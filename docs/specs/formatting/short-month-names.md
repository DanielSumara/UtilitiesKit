# Short month names
Status: Implemented · Actual cost: $4.15 (3 sessions) · Level: capability · Repo: UtilitiesKit · Feature: formatting · Module or target: UtilitiesKit, UtilitiesKitTests · Depends on: formatting/month-title, formatting/calendar-names, formatting/formatter-reuse

## Goal
The text a month grid needs, from the same preconfigured `DisplayDateFormatter`: the short standalone month names in month order ("sty"…"gru", "Jan"…"Dec") and a year on its own ("2026"), each exactly as the locale writes it, so the Month Picker's cells and year row are display-ready (HomeBudgetApps reminders/schedule-reminders/month-picker BR-5, AC-5). The year is either the requested one or absent, the same year the month title names.

## Scope
- In:
  - `DisplayDateFormatter.shortMonthNames`: the short standalone month names in month order
  - `DisplayDateFormatter.yearText(year:)`: a year on its own in the formatter's locale and calendar
  - Swift Testing tests for the public API in UtilitiesKitTests and SwiftLint for the new sources
  - Owners: `UtilitiesKit/README.md`, `docs/specs/README.md` and `docs/specs/formatting/formatting.md`
- Out:
  - Wide standalone month names and weekday names: formatting/calendar-names
  - The month title that labels each cell: formatting/month-title
  - Very short and narrow month names, abbreviated names used inside a date sentence, a year with a month or a day: the first spec that needs them
  - Capitalizing a name or a year: these outputs stay as the locale writes them, as formatting/calendar-names Q-2 decided for the wide names
  - The Month Picker, its view data, flags, bounds and copy: DesignKit components/month-picker, HomeBudgetApps reminders/schedule-reminders/month-picker
  - Parsing a short name or a year back: the first spec that needs it
  - User-facing copy, a String Catalog or resources: the text comes from locale data, not copy
  - A release tag and `CHANGELOG.md`

## Glossary
| PL | EN | Meaning |
|---|---|---|
| Skrócona samodzielna nazwa miesiąca | Short standalone month name | The abbreviated month name used on its own, nominative in Polish ("paź"), not the form used inside a date sentence |
| Rok samodzielnie | Year on its own | A year written alone, without a month or a day, as the locale writes it: "2026", "2026年" |

## User stories
- US-1 As a user I want the month grid to show short month names in my language, so that twelve months fit and I recognize each at once.
- US-2 As a user I want the year above the months written as my language writes a year, so that I know which year I browse.
- US-3 As a Core developer I want both from the same formatter as the month title, so that a cell's name, its label and the year row never disagree about the locale, calendar or year.

## Data
- `DisplayDateFormatter` (formatting/month-title Data): adds two outputs derived from its stored locale, calendar and time zone; no other state
  - `shortMonthNames: [String]` — the short standalone month names of the formatter's locale and calendar, in month order; the Gregorian calendar has 12, element 0 January through element 11 December (BR-2)
  - `yearText(year: Int) -> String?` — the year on its own (BR-3); `nil` when `year` is outside 1...9999 (BR-4)
- Use: `DisplayDateFormatter(locale: Locale(identifier: "pl_PL"), calendar: .gregorian, timeZone: warsaw).shortMonthNames` gives ["sty", "lut", …, "gru"], and `.yearText(year: 2026)` gives "2026"; the app's Core titles month cell `n` with element `n − 1`

## Rules
- BR-1 Both outputs come from the preconfigured formatter of formatting/month-title BR-1: the stored locale, calendar and time zone decide them, with the calendar's locale set to the formatter's locale as the month title does. They read no process locale, calendar or time zone inside the methods and add no stored state; each Foundation formatter they use is created once per instance and reused, safe for concurrent calls, as formatting/formatter-reuse BR-1 and BR-3 rule for the other outputs.
- BR-2 `shortMonthNames` holds the short (abbreviated) standalone month names the locale data lists for the formatter's calendar, in that order: 12 entries for the Gregorian calendar, element 0 January and element 11 December ("sty"…"gru" in pl_PL, "Jan"…"Dec" in en_US and en_GB, "1月"…"12月" in ja_JP). Case, accents, script and any abbreviation mark are the locale's; a name is never added, dropped, reordered, capitalized, truncated or taken from copy.
- BR-3 `yearText(year:)` writes the year alone in the formatter's locale and calendar, as the locale writes a year on its own: the locale's digits, with no grouping separator and no padding, plus any suffix or era the locale adds ("2026" in pl_PL, en_US and en_GB; "2026年" in ja_JP). The year is read in the formatter's calendar exactly as formatting/month-title BR-2 reads the title's year, so for the same formatter and year the year row and every month title name the same year.
- BR-4 The text names exactly the requested year, whatever the current time and the time zone: never a neighbouring year. A year outside 1...9999, the month title's range (formatting/month-title BR-4), gives `nil`, with no text, no crash and no fallback.
- BR-5 The formatter's three values decide the result, not the process: the same formatter gives the same names and the same year text on every call; one built with an explicit locale ignores the process language, while one built with the fallbacks follows the process's autoupdating locale and calendar (formatting/formatter-reuse BR-4). The time zone changes neither output.
- BR-6 The sources import Foundation only, live under `Sources/UtilitiesKit/Formatting`, and follow the repo rules: one type per file, an extension in `DisplayDateFormatter+{Purpose}.swift`, public access on the product's API, and no comments. No package dependency, product, resource or localization is added, no public type, and no app type enters the package: the year is a plain `Int` and each output a `String`.
- BR-7 Owners are updated in the same change: `UtilitiesKit/README.md`'s status line names short month names and the year among `DisplayDateFormatter`'s outputs; `docs/specs/README.md` and `docs/specs/formatting/formatting.md` carry the formatting/short-month-names row in sync with the spec's status.

## Screens
- HomeBudgetApps reminders/schedule-reminders/month-picker: the Month Picker's month cells titled with the short names and its year row (its BR-5, AC-5).

## Acceptance criteria
A formatter is Polish (pl_PL), Gregorian and Europe/Warsaw unless a check gives another.

- AC-1 Given the Polish formatter, when `shortMonthNames` is read, then it is "sty", "lut", "mar", "kwi", "maj", "cze", "lip", "sie", "wrz", "paź", "lis", "gru", each starting with a lowercase letter (BR-2).
- AC-2 Given a formatter for en_US, and again for en_GB, then `shortMonthNames` is "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec", each starting with a capital letter; given ja_JP, then "1月" through "12月" (BR-2).
- AC-3 Given the Polish formatter, when asked for the years 2026, 1, 999 and 9999, then the texts are "2026", "1", "999" and "9999"; given en_GB, then "2026" for 2026 (BR-3).
- AC-4 Given a formatter for ja_JP, when asked for 2026, then the text is "2026年" (BR-3).
- AC-5 Given the Polish formatter, when asked for the years 0, −1 and 10000, then each text is `nil` (BR-4).
- AC-6 Given the Polish formatter, when asked for each year of 1, 2026 and 9999, then the year text appears in the month title of January and of December of that year (formatting/month-title) (BR-3, BR-4).
- AC-7 Given the Polish formatter with time zone Pacific/Kiritimati (UTC+14), and again with Pacific/Pago_Pago (UTC−11), when both outputs are read for 2026, then they equal those of the Europe/Warsaw formatter, whatever the process time zone (BR-4, BR-5).
- AC-8 Given `DisplayDateFormatter()` with no arguments, when both outputs are read, then they follow the process locale of the test plan's configurations: in Polish (pl, PL) the first short name is "sty", in English (en, GB) "Jan"; the year text for 2026 is "2026" in both (BR-5).
- AC-9 Given a formatter for pl_PL, en_GB, ja_JP, ar_SA and hi_IN, then every Gregorian `shortMonthNames` has 12 non-empty entries and `yearText(year: 2026)` is non-empty (BR-2, BR-3).
- AC-10 (code review) Given `DisplayDateFormatter`, then `shortMonthNames` is a public computed property and `yearText(year:) -> String?` a public method as Data defines, derived from the stored locale, calendar and time zone with no new stored state; each Foundation formatter they use is created once per instance and reused under the store's guard (Data, BR-1).
- AC-11 (code review) Given this increment's sources, then they import Foundation only, hold no copy, String Catalog or resource, add no public type, and read no `Date()`, `Locale.current`, `Calendar.current` or `TimeZone.current`; no package dependency or product is added (BR-1, BR-6).
- AC-12 The lint command, the tests command (Polish and English configurations) and the `UtilitiesKit` iOS build command from `UtilitiesKit/CLAUDE.md` › Commands succeed with no warnings, and the tests run UtilitiesKitTests (BR-6).
- AC-13 (code review) Given `UtilitiesKit/README.md`, then its status line names short month names and the year among `DisplayDateFormatter`'s outputs; given `docs/specs/README.md` and `docs/specs/formatting/formatting.md`, then the formatting/short-month-names row carries the spec's status (BR-7).

## Open questions
- —

## Changelog
- 2026-11-14 Drafted from the placeholder: `shortMonthNames` and `yearText(year:)` on `DisplayDateFormatter`, as the locale writes them, the year in the month title's range and calendar (create-spec)
- 2026-11-14 Review round 1: AC-2 lists the twelve English names; Approved (review-spec)
- 2026-11-14 Implemented: [plan](../../plans/formatting/short-month-names.md), 4422a5a76e0293e95214d718925bf947a9eaee79..a1e952dd4560a177a123df228dca580cf2304cb3
