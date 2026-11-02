# Wall clock — implementation plan
Spec: UtilitiesKit/docs/specs/clock/wall-clock.md
Repo: UtilitiesKit
Status: In progress
Run base: d3c1c13a4a2283b9310964ea5465747461fd5c5a
Depends on: —

## Slices
### S1 — Contract: `WallClock` and its fake
- ACs: AC-8, AC-9
- Area: `Sources/UtilitiesKit/Clock/WallClock.swift`, `Tests/UtilitiesKitTests/FakeWallClock.swift`, `Tests/UtilitiesKitTests/WallClockTests.swift`
- Depends on: —
- Skills: —
- Review: full
- Builds: `WallClock` (`Sources/UtilitiesKit/Clock/WallClock.swift`: public `Sendable` protocol, `func now() -> Date`, `func timeChanges() -> AsyncStream<Void>`); `FakeWallClock` (`Tests/UtilitiesKitTests/FakeWallClock.swift`: test target only, settable instant, per-consumer streams with `.bufferingNewest(1)` merge semantics, drops a stream when its consumer ends, exposes the held stream count, a method delivering one time change); `WallClockTests.swift` (tests named `AC-8`, `AC-9`)
- Done when: tests `AC-8` and `AC-9` pass (two consumers receive one each, three deliveries before a take give one, a cancelled consumer ends without error and the fake holds one stream); lint clean; the package builds for iOS and macOS
- Manual ACs: —
- Canvas: —

### S2 — Converter: `CalendarDate`, `CalendarDateConverter`, gates
- ACs: AC-1, AC-3, AC-4, AC-5, AC-6, AC-7, AC-10, AC-11, AC-12
- Area: `Sources/UtilitiesKit/Clock/CalendarDate.swift`, `Sources/UtilitiesKit/Clock/CalendarDateConverter.swift`, `Tests/UtilitiesKitTests/CalendarDateConverterTests.swift`
- Depends on: S1
- Skills: —
- Review: full
- Builds: `CalendarDate` (public `Equatable`, `Hashable`, `Sendable` struct, `year`, `month`, `day`, `weekday` read-only, creatable by the converter only); `CalendarDateConverter` (public `Sendable` struct, `init(timeZone: TimeZone = .autoupdatingCurrent)`, `date(of:)`, `startInstant(year:month:day:)`, Gregorian calendar set to its time zone); `CalendarDateConverterTests.swift` (tests named `AC-1`, `AC-3` to `AC-7`)
- Done when: tests `AC-1`, `AC-3`, `AC-4`, `AC-5`, `AC-6`, `AC-7` pass; AC-10 and AC-11 reviewed against all `Clock` sources (WallClock from S1 included); AC-12 lint, tests (Polish and English) and iOS build commands pass with no warnings and UtilitiesKitTests run
- Manual ACs: —
- Canvas: —

### S3 — Owners: README, CLAUDE.md rules, Apps structure
- ACs: AC-13
- Area: `UtilitiesKit/README.md`, `UtilitiesKit/CLAUDE.md`, `HomeBudgetApps/CLAUDE.md`
- Depends on: S2
- Skills: —
- Review: diff-only
- Builds: —
- Done when: AC-13 reviewed: README status line names `WallClock`, `CalendarDate`, `CalendarDateConverter`; `UtilitiesKit/CLAUDE.md` › Rules keeps money, `Day` and providers in DataKit, allows the Gregorian `CalendarDate`, states the injected time zone with `.autoupdatingCurrent` fallback and Gregorian computation; `HomeBudgetApps/CLAUDE.md` › Structure names calendar dates next to the wall clock contract
- Manual ACs: —
- Canvas: —

## AC coverage
| AC | Slice | Verified by |
|---|---|---|
| AC-1 | S2 | test `AC-1` |
| AC-3 | S2 | test `AC-3` |
| AC-4 | S2 | test `AC-4` |
| AC-5 | S2 | test `AC-5` |
| AC-6 | S2 | test `AC-6` |
| AC-7 | S2 | test `AC-7` |
| AC-8 | S1 | test `AC-8` |
| AC-9 | S1 | test `AC-9` |
| AC-10 | S2 | code review of the three Clock sources |
| AC-11 | S2 | code review of imports, location, file names, no comments, no `Date()`/`Calendar.current`/`TimeZone.current`; `swiftlint lint --strict --quiet` |
| AC-12 | S2 | lint, tests (Polish and English) and iOS build commands of `UtilitiesKit/CLAUDE.md` › Commands |
| AC-13 | S3 | review of the README status line and the two CLAUDE.md files |

## Manual verification
- None: every AC is a package test, a build command or a static review.

## Out of scope
- App's system wall clock, time change events, system time zone: HomeBudgetApps reminders/schedule-reminders
- TestKit's `FakeWallClock`; mapping to `Day` and `ReminderWeekday`; weekday and month names; date arithmetic; other calendars; durations; release tag and `CHANGELOG.md`

## Progress
| Slice | Status | Base | Head | Review |
|---|---|---|---|---|
| S1 | Done | d3c1c13 | 2e4eada | 0 fixed / 0 rejected |
| S2 | Done | 8198e0e | 5f90b1c | 0 fixed / 0 rejected |
| S3 | Done | 066fcb6 | f60fa53 (HomeBudgetApps 9d8f873..c405438) | 0 fixed / 0 rejected |

## Open questions
- None
