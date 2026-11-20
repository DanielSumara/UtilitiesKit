# Formatter reuse
Status: Implemented · Actual cost: $5.45 (4 sessions) · Level: capability · Repo: UtilitiesKit · Feature: formatting · Module or target: UtilitiesKit, UtilitiesKitTests · Depends on: formatting/month-title, formatting/calendar-names, formatting/day-text, formatting/day-month-text, formatting/amount, formatting/amount-text

## Goal
A `DisplayDateFormatter` or `AmountFormatter` builds each Foundation formatter it needs once and reuses it on every later call, so a list that formats a date and an amount per row pays the setup once. Today a new `DateFormatter` per `fullDate` and `abbreviatedWeekday` call is most of a 2.7 s Schedule rebuild (HomeBudgetApps `docs/pitfalls/unit-test-duration.md`). Every output stays as the formatting specs define it.

## Scope
- In:
  - `DisplayDateFormatter`: `monthTitle`, `weekdayNames`, `monthNames`, `abbreviatedWeekday`, `fullDate` and `dayMonth` reuse their `DateFormatter`s and the Gregorian calendar the day outputs check dates with
  - `AmountFormatter`: `currencySymbol`, `amount(from:isoCode:)` and `text(for:isoCode:)` reuse the `NumberFormatter`s they read a currency's symbol and fraction digits from
  - Swift Testing tests in UtilitiesKitTests for interleaved, copied and concurrent calls
  - Owners: `docs/specs/README.md` and `docs/specs/formatting/formatting.md`
- Out:
  - The `Decimal.FormatStyle.Currency` value inside `text(for:isoCode:)`: Foundation caches the formatter behind it, so it stays as it is
  - `currencyName(isoCode:)`: it reads locale data and builds no formatter
  - Rebuilding reused formatters after a live change of the process language, region or calendar: `HomeBudgetApps/docs/nice-to-have.md` › Formatter refresh on a settings change (Q-1)
  - A formatter shared between instances, static or process-wide: formatting/month-title BR-1 and formatting/amount BR-1 forbid it
  - The Schedule's `state` rebuilt on every read: `HomeBudgetApps/docs/nice-to-have.md` › Due items content computed once per change
  - An automated check that reuse happens (Q-2)
  - A public API change, a release tag and `CHANGELOG.md`

## Glossary
| PL | EN | Meaning |
|---|---|---|
| Formater Foundation | Foundation formatter | A `DateFormatter` or `NumberFormatter` that a UtilitiesKit formatter configures to produce or read text |
| Ponowne użycie | Reuse | One configured Foundation formatter serving every later call of the same UtilitiesKit formatter instance and its copies |

## User stories
- US-1 As a user I want a list of reminders to appear without delay, so that formatting each row's date and amount costs no visible time.
- US-2 As a Core developer I want to keep one `DisplayDateFormatter` and one `AmountFormatter` per mapper and call them per row, so that the formatting setup is paid once without a cache of my own.
- US-3 As a Core developer I want one formatter instance to stay safe to call from several tasks at once, so that a `@concurrent` preparer can use the instance its Core holds.

## Data
- `DisplayDateFormatter`, `AmountFormatter`: public API unchanged (initializers with their defaults, methods, properties, `Sendable`); new non-public state holds the reused Foundation formatters, shared by an instance and its copies
- Reused per instance: `DisplayDateFormatter` one `DateFormatter` per output format (month title, weekday and month names, abbreviated weekday, full date, day and month) and the Gregorian checking calendar; `AmountFormatter` one symbol formatter and one fraction-digit formatter per known currency code asked for

## Rules
- BR-1 Each Foundation formatter an output needs is created and configured at most once per formatter instance, at its first use or earlier, and serves every later call of that instance and its copies; no call reconfigures a reused formatter, so each output format and, for `AmountFormatter`, each known currency code (formatting/amount BR-4) has its own; an unknown code builds and keeps nothing. The Gregorian calendar the day outputs check dates with (formatting/day-text BR-4) is built once the same way. The reused formatters are derived from the stored locale, calendar and time zone and hold no configuration of their own: they are not the stored state formatting/calendar-names BR-1, day-text BR-1 and day-month-text BR-1 rule out, and no configuration value is added.
- BR-2 Outputs are unchanged: every rule of formatting/month-title, calendar-names, day-text, day-month-text, amount and amount-text holds as written, and a call's result, text or `nil`, does not depend on which outputs, dates, amounts or codes the instance or its copies served before.
- BR-3 Both formatters stay `Sendable`: any number of tasks may call any outputs of one instance or its copies at the same time, each getting what a lone call on a new formatter gives; reused state filled on first use is guarded, and no reused formatter is changed after it is configured.
- BR-4 Fallbacks (Q-1): an instance built with a fallback passes Foundation's autoupdating locale, calendar and time zone to its reused formatters as they are and adds no change detection of its own; a value it derives from them (a calendar with the time zone and locale set) is taken when the reused formatter is built. While the instance lives, the text after a live change of the process language, region or calendar is what Foundation's formatters then give. This is what "follows the process's autoupdating" values means in formatting/month-title BR-5, calendar-names BR-5, day-text BR-5, day-month-text BR-4 and amount-text BR-1; an instance built with explicit values is unaffected.
- BR-5 The sources follow formatting/day-text BR-6: Foundation only, under `Sources/UtilitiesKit/Formatting`, the repo rules; no package dependency, product, resource or localization, and no new public symbol.
- BR-6 Owners are updated in the same change: `docs/specs/README.md` and `docs/specs/formatting/formatting.md` carry the formatting/formatter-reuse row in sync with the spec's status; no other spec is edited: this spec's BR-1 and BR-4 own how the sibling rules they cite read.

## Screens
- —

## Acceptance criteria
A date formatter is Polish (pl_PL), Gregorian and Europe/Warsaw, an amount formatter Polish (pl_PL), unless a check gives another; "a new formatter" is one built with the same values just for that call.

- AC-1 Given one date formatter, when called in this order: `fullDate` 15 October 2026, `abbreviatedWeekday` 15 October 2026, `dayMonth` 15 October 2026, `monthTitle` October 2026, `fullDate` 16 October 2026, `weekdayNames`, `abbreviatedWeekday` 16 October 2026, `monthNames`, then the results are "czwartek, 15 października 2026", "czw.", "15 października", "Październik 2026", "piątek, 16 października 2026", the seven names from "poniedziałek" to "niedziela", "pt.", the twelve names from "styczeń" to "grudzień", each equal to a new formatter's (BR-1, BR-2).
- AC-2 Given one date formatter, when `fullDate` is asked for 29 February 2026, then 28 February 2026, then 29 February 2026 again, then the results are `nil`, "sobota, 28 lutego 2026" and `nil` (BR-2).
- AC-3 Given one amount formatter, when `currencySymbol` is asked for PLN, EUR, XYZ and PLN again, then "zł", "€", `nil` and "zł"; when `text` is asked for 120 in PLN, JPY, KWD and PLN again, then "120,00 zł", "120 JPY", "120,000 KWD" and "120,00 zł"; when `amount` reads "12,345" for PLN, KWD and PLN again, then `nil`, 12.345 and `nil` (BR-1, BR-2).
- AC-4 Given a date formatter and an amount formatter, each with a copy, when the copy is called after the original has served AC-1's and AC-3's calls, and again with the original called after the copy, then every result equals a new formatter's (BR-1, BR-2).
- AC-5 Given a date formatter for en_GB, when called as in AC-1, then the results equal a new en_GB formatter's: "Thursday, 15 October 2026", "Thu", "15 October", "October 2026", "Friday, 16 October 2026", the names from "Monday" to "Sunday", "Fri", the names from "January" to "December" (BR-1, BR-2).
- AC-6 Given one date formatter and one amount formatter not yet called, when 100 tasks run at once, each calling every output of both for dates of October 2026 and the codes PLN, EUR, JPY and KWD, then every result equals that of a new formatter called alone (BR-3).
- AC-7 Given the existing tests of the six formatting specs in UtilitiesKitTests, then they pass in the Polish and English configurations with none changed or removed (BR-2, BR-4).
- AC-8 (manual) Given a loop that is not committed, calling `fullDate`, `abbreviatedWeekday`, `dayMonth`, `monthTitle`, `weekdayNames`, `currencySymbol`, `amount` and `text` 100,000 times each on one instance, when the process is sampled (`sample <pid>`), then no `DateFormatter` or `NumberFormatter` creation and no `setLocalizedDateFormatFromTemplate` appears under an output after its first call (BR-1, Q-2).
- AC-9 (manual) Given HomeBudgetApps built against this change through its local UtilitiesKit path, when a RemindersCoreTests test reading the Schedule's `state` is sampled as `docs/pitfalls/unit-test-duration.md` describes, then `DueItemsMapper.content` shows no `DateFormatter` creation; the rebuild time before and after is written in the plan's Progress (BR-1, Q-2).
- AC-10 (code review) Given both formatters, then their public initializers with defaults, methods, properties and `Sendable` conformance are unchanged and no public symbol is added; no formatter is static or shared between instances; an unknown currency code keeps nothing; no reused formatter is changed after it is configured; state filled on first use is guarded (Data, BR-1, BR-3, BR-5).
- AC-11 (code review) Given both formatters, then neither observes a locale, calendar or time zone change nor reads a process value; the stored fallback values reach the reused formatters as they are (BR-4).
- AC-12 The lint command, the tests command (Polish and English configurations) and the `UtilitiesKit` iOS build command from `UtilitiesKit/CLAUDE.md` › Commands succeed with no warnings, and the tests run UtilitiesKitTests (BR-5).
- AC-13 (code review) Given `docs/specs/README.md` and `docs/specs/formatting/formatting.md`, then the formatting/formatter-reuse row carries the spec's status, and no other formatting spec is changed (BR-6).

## Open questions
- —

## Changelog
- 2026-11-12 Drafted from the placeholder: each Foundation formatter created once per instance and reused, outputs unchanged, safe for concurrent calls; fallbacks keep Foundation's autoupdating behavior (Q-1); reuse verified manually (Q-2) (create-spec)
- 2026-11-12 Review round 1: reused formatters are not stored configuration (BR-1), only known currency codes reused (BR-1, Data), no Changelog notes in sibling specs (BR-6, AC-13); Approved (review-spec)
- 2026-11-12 Implemented: [plan](../../plans/formatting/formatter-reuse.md), cf8d63d..3f1ea06
