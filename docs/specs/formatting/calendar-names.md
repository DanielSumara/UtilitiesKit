# Calendar names
Status: Implemented · Actual cost: $4.39 (3 sessions) · Level: capability · Repo: UtilitiesKit · Feature: formatting · Module or target: UtilitiesKit, UtilitiesKitTests · Depends on: formatting/month-title

## Goal
The names a picker offers, from the same preconfigured `DisplayDateFormatter`: the seven weekdays in the order the locale's calendar starts its week, each paired with the weekday it names, and the standalone month names. The formatter's locale and calendar decide them, not copy, and each name is exactly as the locale writes it (Q-2), so the Reminder form's Execution pickers are display-ready (BR-2, BR-3, BR-4).

## Scope
- In:
  - `DisplayDateFormatter.weekdayNames`: seven weekday names with their weekday numbers, in the locale's week order
  - `DisplayDateFormatter.monthNames`: the standalone month names in month order
  - `WeekdayName`: the public value pairing a weekday number with its name (Q-1)
  - Swift Testing tests for the public API in UtilitiesKitTests and SwiftLint for the new sources
  - Owners: `UtilitiesKit/README.md`, `docs/specs/README.md` and `docs/specs/formatting/formatting.md`
- Out:
  - Short, very short and narrow names, and names used inside a date sentence: the first spec that needs them
  - Other date outputs (day, short date, date and time) and parsing date strings: formatting/month-title Q-1, Q-3
  - The month title: formatting/month-title
  - Capitalizing a name: the month title's own rule (formatting/month-title BR-3); these outputs stay as the locale writes them (Q-2)
  - A weekday or month type of the apps (`ReminderWeekday`), option types and the picker: HomeBudgetApps reminders/configure-reminders, DesignKit components/choice-pickers
  - The Reminder form's rows, option order and copy: HomeBudgetApps reminders/configure-reminders/reminder-form
  - Parsing a name back into a weekday or a month, and a locale's alternative month names: the first spec that needs them
  - User-facing copy, a String Catalog or resources: the names come from locale data, not copy
  - A release tag and `CHANGELOG.md`

## Glossary
| PL | EN | Meaning |
|---|---|---|
| Dzień tygodnia | Weekday | One of the seven days the calendar's week is made of |
| Numer dnia tygodnia | Weekday number | Foundation's calendar numbering: 1 is Sunday, 2 Monday, through 7 Saturday |
| Kolejność tygodnia | Week order | The seven weekdays from the calendar's first weekday, around the week back to the day before it |
| Nazwa dnia tygodnia | Weekday name | The wide standalone name of a weekday in a locale: "poniedziałek", "Monday", "日曜日" |
| Samodzielna nazwa miesiąca | Standalone month name | The month name used on its own, nominative in Polish ("styczeń"), not the genitive used inside a date ("stycznia") |

## User stories
- US-1 As a user I want the weekday picker to list the weekdays in the order my week starts and names them in my language, so that I find Thursday without translating.
- US-2 As a user I want the month picker to show the month names my language uses, so that I recognize them at once.
- US-3 As a Core developer I want each weekday name paired with the weekday it names, so that I map the options to `ReminderWeekday` without parsing text.
- US-4 As a Core developer I want the names from locale data rather than copy, so that the app adds no translation for them.

## Data
- `DisplayDateFormatter` (formatting/month-title Data): adds two computed outputs derived from its stored locale, calendar and time zone; no other state
  - `weekdayNames: [WeekdayName]` — seven entries in the formatter's week order: the first is the calendar's first weekday, the last the day before it (BR-2, Q-1, Q-3)
  - `monthNames: [String]` — the wide standalone month names of the formatter's locale and calendar, in month order; the Gregorian calendar has 12, element 0 January through element 11 December (BR-4)
- `WeekdayName` (public struct, `Hashable`, `Sendable`): one weekday and its name
  - `weekday: Int` — the weekday number 1...7 (BR-2)
  - `name: String` — the wide standalone name in the formatter's locale, as the locale writes it (BR-3)
  - `init(weekday: Int, name: String)` — public, so the apps' tests and fakes build expected values
- Use: `DisplayDateFormatter(locale: Locale(identifier: "pl_PL"), calendar: .gregorian, timeZone: warsaw).weekdayNames` gives [(2, "poniedziałek"), (3, "wtorek"), …, (1, "niedziela")], and `.monthNames` gives ["styczeń", …, "grudzień"]; the app's Core maps each `weekday` to its own weekday type and keeps the name as the option's title

## Rules
- BR-1 Both outputs come from the preconfigured formatter of formatting/month-title BR-1: the stored locale, calendar and time zone decide them, with the calendar's locale set to the formatter's locale as the month title does. They read no process locale, calendar or time zone inside the methods, add no stored state, and use no shared or static formatter instance.
- BR-2 `weekdayNames` holds exactly seven entries, one per weekday number 1...7, in the formatter's week order: starting at the calendar's first weekday, as set on the calendar or else given by the formatter's locale (2, Monday, in pl_PL; 1, Sunday, in en_US; 2, Monday, in en_GB; 4, Wednesday, for a calendar set so), and wrapping around the week (Q-3). The weekdays are never ordered alphabetically or by a fixed Sunday-to-Saturday sequence (Q-1).
- BR-3 Each name is the locale's wide standalone weekday name for that weekday's number, as the locale writes it: "poniedziałek" through "niedziela" in pl_PL, "Sunday" through "Saturday" in en_US, "日曜日" through "土曜日" in ja_JP. Case, accents and script are the locale's: nothing is capitalized, abbreviated or taken from copy (Q-2).
- BR-4 `monthNames` holds the wide standalone month names the locale data lists for the formatter's calendar, in that order: 12 entries for the Gregorian calendar, element 0 January and element 11 December ("styczeń"…"grudzień" in pl_PL, "January"…"December" in en_US, "1月"…"12月" in ja_JP); a name is never added, dropped, reordered or capitalized (Q-2).
- BR-5 The formatter's three values decide the result, not the process: the same formatter gives the same entries for the same values on every call; a formatter built with an explicit locale ignores the process language, while one built with the fallbacks follows the process's autoupdating locale and calendar. The time zone changes neither order nor names.
- BR-6 The sources import Foundation only, live under `Sources/UtilitiesKit/Formatting`, and follow the repo rules: one type per file, a file named after its type (`WeekdayName.swift`), public access on the product's API, and no comments. No package dependency, product, resource or localization is added, and no app type, money, amount or day type enters the package: `weekday` is a plain `Int` and each name a `String`.
- BR-7 Owners are updated in the same change: `UtilitiesKit/README.md`'s status line names the date formatter as `DisplayDateFormatter` and `WeekdayName`; `docs/specs/README.md` and `docs/specs/formatting/formatting.md` carry the formatting/calendar-names row in sync with the spec's status.

## Screens
- HomeBudgetApps reminders/configure-reminders/reminder-form: the weekday and month options of Execution, weekdays from the first weekday and months as standalone names (its BR-5, AC-2).

## Acceptance criteria
A formatter is Polish (pl_PL), Gregorian and Europe/Warsaw unless a check gives another.

- AC-1 Given the Polish formatter, when `weekdayNames` is read, then it has seven entries whose weekdays are 2, 3, 4, 5, 6, 7, 1 and whose names are "poniedziałek", "wtorek", "środa", "czwartek", "piątek", "sobota", "niedziela", each starting with a lowercase letter (BR-2, BR-3).
- AC-2 Given a formatter for en_US, then the weekdays are 1...7 and the names "Sunday" through "Saturday", each starting with a capital letter; given en_GB, then the names run "Monday" through "Sunday" with the weekdays 2, 3, 4, 5, 6, 7, 1 (BR-2, BR-3).
- AC-3 Given a formatter for ja_JP, then the names are "日曜日", "月曜日", "火曜日", "水曜日", "木曜日", "金曜日", "土曜日" with the weekdays 1...7 (BR-2, BR-3).
- AC-4 Given the Polish formatter, when `monthNames` is read, then it has 12 entries, element 0 "styczeń" and element 11 "grudzień", each starting with a lowercase letter; given en_US, then "January" through "December" with capital letters; given ja_JP, then "1月" through "12月" (BR-4).
- AC-5 Given the Polish formatter with time zone Pacific/Kiritimati (UTC+14), and again with Pacific/Pago_Pago (UTC−11), when both outputs are read, then they equal those of the Europe/Warsaw formatter, whatever the process time zone (BR-5).
- AC-6 Given `DisplayDateFormatter()` with no arguments, when both outputs are read, then they follow the process locale of the test plan's configurations: in Polish (pl, PL) the entry for weekday 2 is named "poniedziałek" and the first month "styczeń", in English (en, GB) "Monday" and "January"; the order is not checked here, as a first-weekday preference set on the machine is kept (BR-5, Q-3).
- AC-8 Given a formatter for pl_PL, en_GB, ja_JP, ar_SA and hi_IN, then `weekdayNames` always has seven entries with distinct weekdays 1...7 and non-empty names, and every Gregorian `monthNames` has 12 non-empty entries (BR-2, BR-3, BR-4).
- AC-9 (code review) Given `DisplayDateFormatter`, then `weekdayNames` and `monthNames` are public computed properties derived from the stored locale, calendar and time zone with no new stored state; given `WeekdayName.swift`, then `WeekdayName` is a public `Hashable`, `Sendable` struct with `weekday: Int`, `name: String` and a public `init(weekday:name:)` (Data, BR-1, BR-2, BR-6).
- AC-10 (code review) Given this increment's sources, then they import Foundation only, hold no copy, String Catalog or resource, and read no `Date()`, `Locale.current`, `Calendar.current` or `TimeZone.current`; no package dependency or product is added (BR-1, BR-6).
- AC-11 The lint command, the tests command (Polish and English configurations) and the `UtilitiesKit` iOS build command from `UtilitiesKit/CLAUDE.md` › Commands succeed with no warnings, and the tests run UtilitiesKitTests (BR-6).
- AC-12 (code review) Given `UtilitiesKit/README.md`, then its status line names `DisplayDateFormatter` and `WeekdayName`; given `docs/specs/README.md` and `docs/specs/formatting/formatting.md`, then the formatting/calendar-names row carries the spec's status (BR-7).
- AC-13 Given the Polish formatter whose Gregorian calendar has `firstWeekday` set to 4, when `weekdayNames` is read, then the weekdays are 4, 5, 6, 7, 1, 2, 3 and the first name "środa" (BR-2).

## Open questions
- —

## Changelog
- 2026-11-03 Drafted from the placeholder: weekday names paired with their weekday numbers in the locale's week order through `WeekdayName`, standalone month names, both as the locale writes them; parsing names back, short names and other date outputs deferred (Q-1, Q-2) (create-spec)
- 2026-11-03 AC-6 checks names by weekday number, not the first entry, so a machine's first-weekday preference cannot fail it; approved (review-spec revalidation)
- 2026-11-03 Implemented: [plan](../../plans/formatting/calendar-names.md), b1fd1ad..84840ff
