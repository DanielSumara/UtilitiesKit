# Day and month text
Status: Implemented · Actual cost: $3.03 (3 sessions) · Level: capability · Repo: UtilitiesKit · Feature: formatting · Module or target: UtilitiesKit, UtilitiesKitTests · Depends on: formatting/day-text

## Goal
A Gregorian date's day and full month name without the year or weekday, as the locale writes them ("15 października", "15 October", "October 15"), from the same preconfigured `DisplayDateFormatter` as the day outputs; `nil` for a date that does not exist.

## Scope
- In:
  - `DisplayDateFormatter.dayMonth(year:month:day:)`: the locale's day-and-month form of the date
  - Swift Testing tests for the public API in UtilitiesKitTests and SwiftLint for the new sources
  - Owners: `UtilitiesKit/README.md`, `docs/specs/README.md` and `docs/specs/formatting/formatting.md`
- Out:
  - The year in the text, for a date outside the current year: the feature index's Later
  - An abbreviated month ("15 paź", "15 Oct"): the feature index's Later
  - Capitalizing the output: it stays as the locale writes it (formatting/day-text Scope); callers place it mid-sentence
  - A `CalendarDate` or `Date` input: `HomeBudgetApps/docs/nice-to-have.md` › Day text from a CalendarDate
  - The popover subtitle and the Done rows' status line around the text: HomeBudgetApps reminders/mark-executed/complete-item
  - User-facing copy, a String Catalog or resources: the text comes from locale data, not copy
  - A release tag and `CHANGELOG.md`

## Glossary
| PL | EN | Meaning |
|---|---|---|
| Dzień i miesiąc | Day and month | The locale's form of a date's day number and full month name, with no year and no weekday: "15 października", "October 15" |

## User stories
- US-1 As a user I want a due date and a completion date shown as a day and a month in my language, so that a short line names the date without a year I already know.
- US-2 As a Core developer I want the day-and-month text from the same formatter and the same Gregorian year, month and day as the day outputs, so that a `Day` maps to it without conversion and the injected locale and calendar decide the text.

## Data
- `DisplayDateFormatter` (formatting/month-title Data): adds one method derived from its stored locale and calendar; no other state
  - `dayMonth(year: Int, month: Int, day: Int) -> String?` — the Gregorian date's day and full month name in the locale's form (BR-2); `nil` for a date that does not exist (BR-3)
- Input: the Gregorian date and its valid range of formatting/day-text Data and BR-4
- Use: `DisplayDateFormatter(locale: locale, calendar: calendar, timeZone: timeZone).dayMonth(year: 2026, month: 10, day: 15)` gives "15 października"; a Core passes a `Day`'s year, month and day

## Rules
- BR-1 `dayMonth` comes from the preconfigured formatter on the terms formatting/day-text BR-1 sets for the day outputs: the stored locale and calendar decide the text, the stored time zone is not used, and nothing is read from the process, stored anew or shared.
- BR-2 `dayMonth` is the date's day number and full month name in the locale's day-and-month form, with no year and no weekday: the order, separators and grammatical form of the month the locale uses in a date, as the locale writes them: "15 października" in pl_PL (the genitive, never the standalone "październik"), "15 October" in en_GB, "October 15" in en_US, "10月15日" in ja_JP. The parts are never concatenated in a fixed order, nothing is capitalized, and nothing is taken from copy.
- BR-3 The date, its rendering in the formatter's calendar, its independence from any time zone and the `nil` for a date that does not exist are formatting/day-text BR-4's, applied to `dayMonth`: a Hebrew-calendar formatter in en_GB gives "4 Heshvan" for 15 October 2026.
- BR-4 The formatter's locale and calendar decide the result, not the process, as formatting/day-text BR-5 states: the same text for the same date on every call; the fallbacks follow the process's autoupdating locale and calendar.
- BR-5 The sources follow formatting/day-text BR-6: Foundation only, under `Sources/UtilitiesKit/Formatting`, the repo rules, no package dependency, product, resource or localization, the date as three plain `Int`s.
- BR-6 Owners are updated in the same change: `UtilitiesKit/README.md`'s status line names the day-and-month output of `DisplayDateFormatter`; `docs/specs/README.md` and `docs/specs/formatting/formatting.md` carry the formatting/day-month-text row in sync with the spec's status.

## Screens
- HomeBudgetApps reminders/mark-executed/complete-item: the payment popover's due date and the Done rows' completion date (its BR-4, BR-6).

## Acceptance criteria
A formatter is Polish (pl_PL), Gregorian and Europe/Warsaw unless a check gives another.

- AC-1 Given the Polish formatter, when asked for 15 October 2026, then "15 października"; for 1 October 2026, then "1 października" (BR-2).
- AC-2 Given the Polish formatter, when asked for the 15th of each month of 2026, then "15 stycznia", "15 lutego", "15 marca", "15 kwietnia", "15 maja", "15 czerwca", "15 lipca", "15 sierpnia", "15 września", "15 października", "15 listopada", "15 grudnia", each month name starting with a lowercase letter (BR-2).
- AC-3 Given a formatter for en_GB, when asked for 15 October 2026, then "15 October"; for en_US, then "October 15"; for ja_JP, then "10月15日" (BR-2).
- AC-4 Given the Polish formatter, when asked for 29 February 2028, then "29 lutego"; for 1 January 1583, then "1 stycznia"; when asked for 29 February 2026, 31 April 2026, day 0 or 32 of October 2026, month 0 or 13 of 2026, 15 October 1582, 29 February 1500 or 1 January 10000, then `nil`, never a neighbouring day (BR-3).
- AC-5 Given the Polish formatter with time zone Pacific/Kiritimati (UTC+14), and again with Pacific/Pago_Pago (UTC−11), when asked for 15 October 2026, then the output equals the Europe/Warsaw formatter's; given time zone Pacific/Apia, when asked for 30 December 2011, the day that zone skipped, then "30 grudnia" (BR-3).
- AC-6 Given a formatter for en_GB with a Hebrew calendar, when asked for 15 October 2026, then "4 Heshvan"; with a Buddhist calendar, then "15 October": the Gregorian date rendered in the formatter's calendar (BR-3).
- AC-7 Given `DisplayDateFormatter()` with no arguments, when asked for 15 October 2026, then the output follows the process locale of the test plan's configurations: "15 października" in Polish (pl, PL), "15 October" in English (en, GB) (BR-4).
- AC-8 (code review) Given `DisplayDateFormatter`, then `dayMonth(year:month:day:)` is a public method returning `String?` as Data defines, derived from the stored locale and calendar with no new stored state, building the date as the day outputs do, never in the stored time zone (Data, BR-1, BR-3).
- AC-9 (code review) Given this increment's sources, then they import Foundation only, hold no copy, String Catalog or resource, and read no `Date()`, `Locale.current`, `Calendar.current` or `TimeZone.current`; no package dependency or product is added (BR-1, BR-5).
- AC-10 The lint command, the tests command (Polish and English configurations) and the `UtilitiesKit` iOS build command from `UtilitiesKit/CLAUDE.md` › Commands succeed with no warnings, and the tests run UtilitiesKitTests (BR-5).
- AC-11 (code review) Given `UtilitiesKit/README.md`, then its status line names the day-and-month output of `DisplayDateFormatter`; given `docs/specs/README.md` and `docs/specs/formatting/formatting.md`, then the formatting/day-month-text row carries the spec's status (BR-6).

## Open questions
- —

## Changelog
- 2026-11-09 Drafted from the placeholder: a Gregorian date's day and full month name in the locale's form, from year, month and day, on formatting/day-text's date terms; `nil` for a date that does not exist (create-spec)
- 2026-11-09 Revalidated with no findings; Approved (review-spec revalidation)
- 2026-11-09 Implemented: [plan](../../plans/formatting/day-month-text.md), 8f24e6a..b7cc400
