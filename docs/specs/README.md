# Specs

Spec Driven Development index of this repo. Workflow: skills `create-spec` and `review-spec`.
Layout: `docs/specs/{feature}/{name}.md` (spec id `{feature}/{name}`); answered questions in `docs/specs/{feature}/decisions/{name}.md`, cited by id (`Q-n`).
Status: `Not started` → `Draft` → `Approved` → `Planned` → `Implemented`. No code before `Approved`.
A spec covers one screen or one capability of one feature; behavior spanning two features is one spec per side.

| Feature | Spec | Scope | Status |
|---|---|---|---|
| logging | [logging/logger](logging/logger.md) | Package skeleton, logger contract: four levels, English message, category from the caller | Implemented |
| testing | [testing/test-utilities](testing/test-utilities.md) | TestUtilitiesKit product: language-keyed `match` on the test plan's Polish and English configurations, Difference diffs | Implemented |
| formatting | [formatting/formatting](formatting/formatting.md) | Formatting feature map: date text and typed amounts in a locale, with a process fallback | — |
| formatting | [formatting/month-title](formatting/month-title.md) | `DisplayDateFormatter`: month and year as one title in a locale, calendar and time zone, first character capitalized | Implemented |
| formatting | [formatting/short-month-names](formatting/short-month-names.md) | `DisplayDateFormatter`: short standalone month names and a year on its own (1...9999), as the locale writes them | Implemented |
| formatting | [formatting/calendar-names](formatting/calendar-names.md) | `DisplayDateFormatter`: seven weekday names paired with their weekday numbers in the locale's week order, standalone month names | Implemented |
| formatting | [formatting/amount](formatting/amount.md) | `AmountFormatter`: typed amounts for a currency code (comma or dot, grouping spaces, the currency's fraction digits); currency symbol and localized name | Implemented |
| formatting | [formatting/amount-text](formatting/amount-text.md) | `AmountFormatter`: an amount and a currency code as text in the locale's own currency format, the currency's fraction digits rounded half away from zero | Implemented |
| formatting | [formatting/amount-input-text](formatting/amount-input-text.md) | `AmountFormatter`: an amount as input text for a currency code, the locale's comma or dot, the currency's fraction digits unless whole, no grouping or symbol, parsed back to the same amount | Implemented |
| formatting | [formatting/day-text](formatting/day-text.md) | `DisplayDateFormatter`: a Gregorian date's abbreviated weekday and full date with weekday, as the locale writes them; `nil` for a date that does not exist | Implemented |
| formatting | [formatting/day-month-text](formatting/day-month-text.md) | `DisplayDateFormatter`: a Gregorian date's day and full month name without the year, as the locale writes them; `nil` for a date that does not exist | Implemented |
| formatting | [formatting/formatter-reuse](formatting/formatter-reuse.md) | `DisplayDateFormatter`, `AmountFormatter`: each configured Foundation formatter created once per instance and reused across calls, safe for concurrent calls; output unchanged | Implemented |
| formatting | [formatting/payment-numbers](formatting/payment-numbers.md) | `AccountNumberFormatter`, `PhoneNumberFormatter`: Polish account numbers (NRB, check digits) and phone numbers, typed text read to digits or refused, digits as grouped text | Implemented |
| clock | [clock/clock](clock/clock.md) | Clock feature map: wall-clock contract and calendar dates of instants | — |
| clock | [clock/wall-clock](clock/wall-clock.md) | `WallClock` (now, time changes); `CalendarDateConverter`: an instant's Gregorian `CalendarDate` and weekday, a date's start instant, in a time zone | Implemented |
| validation | [validation/validation](validation/validation.md) | Validation feature map: rules, validation result and focus-aware validator | — |
| validation | [validation/validators](validation/validators.md) | Validation result, focus-aware validator, text rules (required, length) and composition; locale only when a rule is built | Implemented |
