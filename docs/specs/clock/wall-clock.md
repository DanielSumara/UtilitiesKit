# Wall clock
Status: Implemented · Actual cost: $7.18 (7 sessions) · Level: capability · Repo: UtilitiesKit · Feature: clock · Module or target: UtilitiesKit, UtilitiesKitTests · Depends on: —

## Goal
The wall-clock contract a Core injects instead of calling `Date()`: the current instant and a stream of time changes that may move today. Next to it, one converter configured with a time zone gives an instant's Gregorian calendar date and weekday, and a date's first instant; a date is either right or absent, never a neighbouring day (BR-5).

## Scope
- In:
  - `WallClock`: the current instant and the time-change stream, a contract the apps implement
  - `CalendarDate`: Gregorian year, month, day and weekday of an instant (Q-1, Q-3)
  - `CalendarDateConverter`: an instant's `CalendarDate`, and a date's start instant, in the Gregorian calendar and a time zone defaulting to `.autoupdatingCurrent` (Q-2, Q-3)
  - Swift Testing tests for the public API in UtilitiesKitTests and SwiftLint for the new sources
  - Owners: `UtilitiesKit/README.md`, `UtilitiesKit/CLAUDE.md` › Rules, `HomeBudgetApps/CLAUDE.md` › Structure
- Out:
  - App's system wall clock, the events it delivers as time changes, and a time zone that follows the system's: HomeBudgetApps reminders/schedule-reminders (its BR-6)
  - TestKit's `FakeWallClock`: HomeBudgetApps reminders/schedule-reminders (its BR-7)
  - Mapping `CalendarDate` to DataKit's `Day` and to `ReminderWeekday`, and `DS.DayPicker`'s `Date` to a `Day`: the Cores that need them (HomeBudgetApps reminders/configure-reminders/reminder-form, reminders/schedule-reminders)
  - Weekday and month names, and showing a date in the user's calendar: formatting/calendar-names and the date formatters
  - Date arithmetic (adding days, months or years) and comparing dates: the first spec that needs it
  - Other calendars and eras in `CalendarDate`: `HomeBudgetApps/docs/nice-to-have.md` › Non-Gregorian calendars in CalendarDate
  - Durations, timeouts and waiting: Swift's `Clock` (`ContinuousClock`), not this contract
  - A release tag and `CHANGELOG.md`

## Glossary
Terms: clock index (Wall clock).

| PL | EN | Meaning |
|---|---|---|
| Chwila | Instant | A point in time (`Date`), the same everywhere, with no calendar or time zone |
| Data kalendarzowa | Calendar date | The year, month and day the Gregorian calendar names for an instant in a time zone, with its weekday |
| Początek daty | Start instant | The first instant of a calendar date in a time zone |
| Zmiana czasu | Time change | A system event after which today may be another date: a new day, a clock change, a time zone change, waking from sleep |

## User stories
- US-1 As a Core developer I want the current instant from an injected wall clock so that tests fix the time and no Core calls `Date()`.
- US-2 As a Core developer I want to be told when today may have moved so that a screen kept open across midnight, sleep, or a clock or time zone change shows the right date without a timer.
- US-3 As a Core developer I want an instant's calendar date and weekday, and a date's first instant, in a given time zone, so that today and a date picker's `Date` convert to dates the same way everywhere.
- US-4 As a user I want a date that is either right or absent, so that an impossible date can never become the next day.

## Data
- `WallClock` (public protocol, `Sendable`):
  - `func now() -> Date` — the current instant; synchronous, non-throwing
  - `func timeChanges() -> AsyncStream<Void>` — a new stream of time changes for one consumer
- `CalendarDate` (public struct, `Equatable`, `Hashable`, `Sendable`; not `Codable`, not `Comparable`): `year: Int`, `month: Int`, `day: Int`, `weekday: Int`, each read-only; no public initializer, only the converter creates one (Q-1)
  - weekday: 1...7, 1 = Sunday, whatever the locale's first weekday
- `CalendarDateConverter` (public struct, `Sendable`): holds a time zone and no other state; computes in the Gregorian calendar (Q-3)
  - `init(timeZone: TimeZone = .autoupdatingCurrent)` — the app's Core passes the injected time zone; a caller may leave it out and take the process fallback (Q-2)
  - `date(of instant: Date) -> CalendarDate` — the instant's calendar date (BR-4)
  - `startInstant(year: Int, month: Int, day: Int) -> Date?` — the date's first instant; `nil` for a date that does not exist (BR-5)
- Use: `CalendarDateConverter(timeZone: timeZone).date(of: wallClock.now())` gives today; `converter.startInstant(year: 2026, month: 11, day: 2)` gives the `Date` a date picker shows for 2 November 2026

## Rules
- BR-1 `WallClock.now()` returns the current instant, may be called from any isolation domain and concurrently, and never throws. It is wall time: two calls may go backwards when the system clock is set back. UtilitiesKit ships no implementation; each app implements the contract and its tests use a fake.
- BR-2 Each `timeChanges()` call returns a new stream for one consumer that delivers `()` for every time change after the call. A delivery carries no value: the consumer reads `now()` again. It may come when today has not moved. Changes the consumer has not yet taken merge into one, so a consumer that falls behind receives one change for several and never none. The stream does not finish on its own; when the consumer's task is cancelled or the stream is released, it ends without an error and the implementation drops it. Which system events count as time changes is the implementation's.
- BR-3 `CalendarDateConverter` is a value type configured once with a time zone, falling back to `.autoupdatingCurrent` when omitted (Q-2). It always computes in the Gregorian calendar, whatever the process or user calendar, so from 15 October 1582 on its dates are the ones DataKit's `Day` names (Q-3). Its methods read only its time zone and a Gregorian calendar it creates itself: no `Date()`, no process calendar or time zone, and no shared or static instance.
- BR-4 `date(of:)` gives the Gregorian year, month, day and weekday of the instant in the converter's time zone: the same instant is 1 November in Europe/Warsaw and 31 October in UTC when it falls between their midnights.
- BR-5 `startInstant(year:month:day:)` gives the first instant of that Gregorian date in the converter's time zone: midnight, or the first instant that exists when a daylight-saving change skips midnight. It gives `nil` when the year is outside 1...9999, the month outside 1...12, the day not in that month, or the date has no instant in the time zone because the time zone skipped it; it never rolls into a neighbouring date or month. For every date it accepts, `date(of:)` of its start instant has that year, month and day.
- BR-6 `CalendarDate` is a Gregorian date value that only the converter creates, so its weekday always matches its date. It is not a stored day: DataKit's `Day` stays the apps' date type, and a Core builds it from `CalendarDate` (Q-1).
- BR-7 The sources import Foundation only, live under `Sources/UtilitiesKit/Clock`, and follow the repo rules: one type per file, a file named after its type, public access on the product's API, and no comments. No package dependency, product, resource or localization is added.
- BR-8 Every public API has Swift Testing tests in UtilitiesKitTests: the converter against fixed instants and time zones, and the contract through a fake `WallClock` in the test target only, which sets its instant and delivers time changes as BR-2 describes.
- BR-9 Owners are updated in the same change: `UtilitiesKit/README.md`'s status line names `WallClock`, `CalendarDate` and `CalendarDateConverter`; `UtilitiesKit/CLAUDE.md` › Rules keeps money, `Day` and providers in DataKit while allowing the Gregorian `CalendarDate`, and says the date converter takes an injected time zone defaulting to `.autoupdatingCurrent` and always computes in the Gregorian calendar; `HomeBudgetApps/CLAUDE.md` › Structure names the UtilitiesKit calendar dates next to the wall clock contract.

## Screens
- —

## Acceptance criteria
A converter is for Europe/Warsaw unless a check gives another time zone; instants are written in UTC.

- AC-1 Given the converter, when asked for the date of 2026-10-31T23:30:00Z, then it is 2026-11-01 with weekday 1 (Sunday); given a converter for UTC, then it is 2026-10-31 with weekday 7 (Saturday) (BR-4).
- AC-2 (removed, Q-3)
- AC-3 Given the converter, when asked for the start instant of 2026-03-29 and of 2026-10-25, then they are 2026-03-28T23:00:00Z and 2026-10-24T22:00:00Z (BR-5).
- AC-4 Given a converter for America/Havana, when asked for the start instant of 2026-03-08, then it is 2026-03-08T05:00:00Z, 01:00 local after midnight was skipped, and its date is 2026-03-08 (BR-5).
- AC-5 Given the converter, when asked for the start instant of 2026-02-29, 2026-02-30, 2026-04-31, 2026-01-00, 2026-00-01, 2026-13-01, 0000-01-01 and 10000-01-01, then each is `nil`; of 2028-02-29, then it is 2028-02-28T23:00:00Z; given a converter for Pacific/Apia, of 2011-12-30, the day Samoa skipped, then it is `nil` (BR-5).
- AC-6 Given converters for Europe/Warsaw, Pacific/Kiritimati (UTC+14) and Pacific/Pago_Pago (UTC−11), when asked for the start instant of every date of 2026 and 2028 and then for its date, then each gives back the same year, month and day, and the weekdays run 1...7 without a gap or repeat from one date to the next (BR-4, BR-5).
- AC-7 Given the converter and 1 January 2026 to 31 December 2026, then no date's start instant equals another's, and the date of the instant one second before each start instant is the day before (BR-4, BR-5).
- AC-8 Given UtilitiesKitTests' fake wall clock set to 2026-11-01T10:00:00Z, when `now()` is read, then it is that instant; when it is set to 2026-10-31T10:00:00Z and read again, then it is the earlier instant (BR-1, BR-8).
- AC-9 Given the fake with two consumers of `timeChanges()`, when it delivers one change, then each receives exactly one; when it delivers three before a consumer takes any, then that consumer receives one; when one consumer's task is cancelled, then its stream ends without an error and the fake holds one stream (BR-2, BR-8).
- AC-10 (code review) Given `WallClock`, `CalendarDate` and `CalendarDateConverter`, then they are public and `Sendable` as Data defines: the protocol with exactly `now()` and `timeChanges()`, the value with its four read-only properties, no public initializer and no `Codable`, the converter with `init(timeZone:)` defaulting to `.autoupdatingCurrent`, the two methods computing in `Calendar(identifier: .gregorian)` set to its time zone, and no static or shared instance (Data, BR-1, BR-3, BR-6).
- AC-11 (code review) Given this increment's sources, then they import Foundation only, live under `Sources/UtilitiesKit/Clock` with one type per file named after it and no comments, read no `Date()`, `Calendar.current` or `TimeZone.current`, and add no package dependency, product, resource or copy (BR-3, BR-7).
- AC-12 The lint command, the tests command (Polish and English configurations) and the `UtilitiesKit` iOS build command from `UtilitiesKit/CLAUDE.md` › Commands succeed with no warnings, and the tests run UtilitiesKitTests (BR-7, BR-8).
- AC-13 (code review) Given `UtilitiesKit/README.md`, then its status line names `WallClock`, `CalendarDate` and `CalendarDateConverter`; given `UtilitiesKit/CLAUDE.md` › Rules, then money, `Day` and providers stay in DataKit, the Gregorian `CalendarDate` is allowed, and the date converter takes the injected time zone with the `.autoupdatingCurrent` fallback and computes in the Gregorian calendar; given `HomeBudgetApps/CLAUDE.md` › Structure, then UtilitiesKit names calendar dates next to the wall clock contract (BR-9).

## Open questions
- —

## Changelog
- 2026-11-02 Drafted from the placeholder: `WallClock` with `now()` and `timeChanges()`, `CalendarDate` as a UtilitiesKit value, `CalendarDateConverter` with `.autoupdatingCurrent` fallbacks (Q-1, Q-2) (create-spec)
- 2026-11-02 The converter is Gregorian and takes a time zone only, AC-2 removed (Q-3); a date the time zone skipped gives `nil`; owners: README and index rows left to the workflow, `HomeBudgetApps/CLAUDE.md` › Structure added (review round 1); Approved after revalidation (review round 1)
- 2026-11-02 Implemented: [plan](../../plans/clock/wall-clock.md), d3c1c13..fc00914
