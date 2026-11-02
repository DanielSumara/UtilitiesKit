# Amount
Status: Not started · Level: capability · Repo: UtilitiesKit · Feature: formatting · Depends on: —

Placeholder: `/create-spec formatting/amount` drafts it in place.

## Goal
Amounts typed by a user: parsing text with a comma or a dot as the decimal separator into a `Decimal` in a locale, its fraction digits, and a currency's display-ready symbol and localized name for an ISO 4217 code.

## Needed by
- HomeBudgetApps reminders/configure-reminders/reminder-form: the amount's rule (above zero, at most two fraction digits) and the currency options PLN, EUR, USD, GBP (its BR-7, BR-11, Data)
