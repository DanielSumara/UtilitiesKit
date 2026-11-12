# Formatter reuse — implementation plan
Spec: UtilitiesKit/docs/specs/formatting/formatter-reuse.md
Repo: UtilitiesKit
Status: Done
Run base: cf8d63dc6ac26e167e6dd81177999c5c0bcba571
Depends on: —

## Slices
### S1 — Core: DisplayDateFormatter reuses its DateFormatters and checking calendar
- ACs: AC-1, AC-2, AC-5
- Area: UtilitiesKit/Sources/UtilitiesKit/Formatting, UtilitiesKit/Tests/UtilitiesKitTests
- Depends on: —
- Skills: —
- Review: full
- Builds: internal reference-type holder (own file, e.g. `Sources/UtilitiesKit/Formatting/FormatterStore.swift`, `final class`, `@unchecked Sendable`, guarded by `NSLock` from Foundation; no `Synchronization`, BR-5) created in `DisplayDateFormatter.init` and shared by copies; lazily builds and keeps, once each, one `DateFormatter` per output (month title, weekday names, month names, abbreviated weekday, full date, day and month) and the Gregorian checking calendar of `DisplayDateFormatter+DayText.swift`; formatters derived from the stored locale, calendar and time zone, never reconfigured after first configuration (BR-1, BR-3, BR-4); `monthTitle`, `weekdayNames`, `monthNames`, `abbreviatedWeekday`, `fullDate`, `dayMonth` read from it; public API unchanged; tests `DisplayDateFormatterReuseTests.swift` (interleaved order of AC-1, AC-2 sequence, en_GB of AC-5)
- Done when: tests `AC-1`, `AC-2`, `AC-5` pass in both configurations of the test plan `UtilitiesKit`; existing DisplayDateFormatter tests unchanged and passing; lint clean; `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —
- Canvas: —

### S2 — Core: AmountFormatter reuses its NumberFormatters per known currency code
- ACs: AC-3
- Area: UtilitiesKit/Sources/UtilitiesKit/Formatting, UtilitiesKit/Tests/UtilitiesKitTests
- Depends on: S1
- Skills: —
- Review: full
- Builds: `AmountFormatter` holds an internal guarded store shared by copies (same pattern as S1's holder; reuse or a sibling type, one type per file) keeping per known code one symbol `NumberFormatter` (`currencySymbol`, `text` fraction digits via `AmountFormatter+Text.swift`) and one fraction-digit `NumberFormatter` (`AmountFormatter+FractionDigits.swift`, used by `AmountFormatter+Amount.swift`); an unknown code builds and keeps nothing (BR-1); `currencyName` untouched; the `Decimal.FormatStyle.Currency` value in `text(for:isoCode:)` stays; public API unchanged; tests `AmountFormatterReuseTests.swift` (interleaved PLN, EUR, XYZ, JPY, KWD sequences of AC-3)
- Done when: tests `AC-3` pass in both configurations; existing AmountFormatter tests unchanged and passing; lint clean; `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —
- Canvas: —

### S3 — Tests: copies and concurrent calls
- ACs: AC-4, AC-6, AC-7
- Area: UtilitiesKit/Tests/UtilitiesKitTests
- Depends on: S1, S2
- Skills: —
- Review: full
- Builds: `FormatterReuseCopyTests.swift` (original and copy served in both orders, date and amount formatter, against new formatters) and `FormatterReuseConcurrencyTests.swift` (100 tasks in a task group on one not-yet-called date formatter and one amount formatter, every output for October 2026 dates and PLN, EUR, JPY, KWD, compared with a new formatter called alone); no source change expected; a defect found goes back as a fix to S1 or S2 files
- Done when: tests `AC-4`, `AC-6`, `AC-7` pass in both configurations, AC-7 meaning the existing tests of the six formatting specs pass with none changed or removed; lint clean; `UtilitiesKit` builds for iOS and macOS with no warnings
- Manual ACs: —
- Canvas: —

### S4 — Owners and verification
- ACs: AC-8, AC-9, AC-10, AC-11, AC-12, AC-13
- Area: UtilitiesKit/docs/specs/README.md, UtilitiesKit/docs/specs/formatting/formatting.md, UtilitiesKit/docs/plans/formatting/formatter-reuse.md; review scope also UtilitiesKit/Sources/UtilitiesKit/Formatting
- Depends on: S1, S2, S3
- Skills: —
- Review: diff-only
- Builds: the `formatting/formatter-reuse` rows in `docs/specs/README.md` and `docs/specs/formatting/formatting.md` carry the spec's status, in sync, no other formatting spec changed; AC-9's before and after rebuild time written in this plan's Progress
- Done when: both rows in sync; AC-10 and AC-11 reviewed (public API unchanged, no public symbol, no static or shared formatter between instances, unknown code keeps nothing, no reused formatter changed after configuration, first-use state guarded, no change observation, no process value read); lint, the Polish and English test-plan configurations and the `UtilitiesKit` iOS build succeed with no warnings and run UtilitiesKitTests
- Manual ACs: AC-8, AC-9
- Canvas: —

## AC coverage
| AC | Slice | Verified by |
|---|---|---|
| AC-1 | S1 | test `AC-1` |
| AC-2 | S1 | test `AC-2` |
| AC-3 | S2 | test `AC-3` |
| AC-4 | S3 | test `AC-4` |
| AC-5 | S1 | test `AC-5` |
| AC-6 | S3 | test `AC-6` |
| AC-7 | S3 | existing formatting tests, both configurations |
| AC-8 | S4 | manual: sample |
| AC-9 | S4 | manual: sample in HomeBudgetApps |
| AC-10 | S4 | code review |
| AC-11 | S4 | code review |
| AC-12 | S4 | lint, tests, iOS build |
| AC-13 | S4 | code review |

## Manual verification
- AC-8 — uncommitted loop calling `fullDate`, `abbreviatedWeekday`, `dayMonth`, `monthTitle`, `weekdayNames`, `currencySymbol`, `amount`, `text` 100,000 times each on one instance (macOS); `sample <pid>` shows no `DateFormatter` or `NumberFormatter` creation and no `setLocalizedDateFormatFromTemplate` after the first call
- AC-9 — HomeBudgetApps built against the local UtilitiesKit path; a RemindersCoreTests test reading the Schedule's `state` sampled as `HomeBudgetApps/docs/pitfalls/unit-test-duration.md` describes: `DueItemsMapper.content` shows no `DateFormatter` creation; rebuild time before and after written in Progress

## Out of scope
- `Decimal.FormatStyle.Currency` inside `text(for:isoCode:)`, `currencyName(isoCode:)`
- Rebuilding on a live settings change (nice-to-have, Q-1), shared or static formatters, the Schedule `state` rebuilt on every read, an automated reuse check (Q-2)
- Public API change, release tag, `CHANGELOG.md`

## Progress
| Slice | Status | Base | Head | Review |
|---|---|---|---|---|
| S1 | Done | cf8d63d | 4eb4b8a (+ review fix) | 1 fixed / 0 rejected |
| S2 | Done | 1709f72 | c0cbfb2 | 0 fixed / 0 rejected |
| S3 | Done | c0cbfb2 | df90a6a (+ review fix) | 1 fixed / 0 rejected |
| S4 | Done | 3f1ea06 | 3f1ea06 | docs only; AC-8, AC-9 manual pending |

Rebuild time (AC-9): before —, after —

## Open questions
- None
