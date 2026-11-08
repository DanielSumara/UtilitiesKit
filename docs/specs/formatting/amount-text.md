# Amount text
Status: Not started · Level: capability · Repo: UtilitiesKit · Feature: formatting · Depends on: —

Placeholder: `/create-spec formatting/amount-text` drafts it in place.

## Goal
An amount (`Decimal`) and an ISO 4217 code as display text in a locale: the currency's fraction digits, the locale's separators and grouping, and the currency symbol.

## Needed by
- HomeBudgetApps reminders/due-items/list: a due item's amount as text in the app locale, "120,00 zł" in Polish; the Apps canvas draws English "120.00 zł", symbol after the number (BR-3, AC-4, AC-11)
