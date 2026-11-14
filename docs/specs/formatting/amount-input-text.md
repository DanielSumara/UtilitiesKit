# Amount input text
Status: Not started · Level: capability · Repo: UtilitiesKit · Feature: formatting · Depends on: formatting/amount

Placeholder: `/create-spec formatting/amount-input-text` drafts it in place.

## Goal
`AmountFormatter` writes an amount as the text a user would type for a currency: the locale's decimal separator, no grouping, no symbol, so formatting/amount BR-2 parses it back to the same amount.

## Needed by
- HomeBudgetApps reminders/amend-reminders/edit-form: a stored amount as the form's editable text, a whole amount with no fraction ("2000"), any other with two fraction digits ("2100,50" in `pl_PL`, "2100.50" in `en`) (BR-4, AC-3)
