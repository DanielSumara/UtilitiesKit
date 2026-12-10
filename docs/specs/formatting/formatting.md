# Formatting
Level: index · Repo: UtilitiesKit · Module: UtilitiesKit

## Goal
Text for the apps: dates, starting with the month title, and amounts typed by a user with their currencies' symbols and names, produced by formatters configured with a locale (and, for dates, a calendar and time zone), with a process fallback when a caller leaves them out; and Polish account and phone numbers read from typed text and written grouped, the same in every locale.

## Glossary
| PL | EN | Meaning |
|---|---|---|
| Formatowanie | Formatting | Turning a value into display-ready text for a locale, a calendar and a time zone |
| Formater | Formatter | A value type configured once with a locale, calendar and time zone that produces text; no shared instance |

## Specs
| Spec | Level | Scope | Mockup | Status |
|---|---|---|---|---|
| [formatting/month-title](month-title.md) | capability | Month and year as one title in a locale, calendar and time zone, with a process fallback | — | Implemented |
| [formatting/short-month-names](short-month-names.md) | capability | Short standalone month names and a year on its own, as the locale writes them | — | Implemented |
| [formatting/calendar-names](calendar-names.md) | capability | Weekday names with their weekday numbers in the locale's week order and standalone month names, as the locale writes them | — | Implemented |
| [formatting/amount](amount.md) | capability | `AmountFormatter`: typed amounts for a currency code with a comma or a dot and grouping spaces; currency symbol and localized name | — | Implemented |
| [formatting/amount-text](amount-text.md) | capability | `AmountFormatter`: an amount and a currency code as text in the locale's own currency format, the currency's fraction digits rounded half away from zero | — | Implemented |
| [formatting/amount-input-text](amount-input-text.md) | capability | `AmountFormatter`: an amount as input text for a currency code, the locale's comma or dot, the currency's fraction digits unless whole, no grouping or symbol, parsed back to the same amount | — | Implemented |
| [formatting/day-text](day-text.md) | capability | A Gregorian date's abbreviated weekday and full date with weekday, as the locale writes them | — | Implemented |
| [formatting/day-month-text](day-month-text.md) | capability | A Gregorian date's day and full month name without the year, as the locale writes them | — | Implemented |
| [formatting/formatter-reuse](formatter-reuse.md) | capability | Each configured Foundation formatter created once per instance and reused across calls, safe for concurrent calls; output unchanged | — | Implemented |
| [formatting/payment-numbers](payment-numbers.md) | capability | `AccountNumberFormatter`, `PhoneNumberFormatter`: Polish account numbers (NRB, check digits) and phone numbers, typed text read to digits or refused, digits as grouped text | — | Implemented |

## Later
- Other date outputs (short date, date and time) and parsing date strings in several formats: each arrives with the first spec that needs it (formatting/month-title Q-1, formatting/month-title Q-3)
- Day and month with the year for a date outside the current year, and with an abbreviated month: each arrives with the first spec that needs it (day-month-text Scope)
