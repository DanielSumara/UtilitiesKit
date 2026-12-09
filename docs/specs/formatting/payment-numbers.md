# Payment numbers
Status: Not started · Level: capability · Repo: UtilitiesKit · Feature: formatting · Depends on: —

Placeholder: `/create-spec formatting/payment-numbers` drafts it in place.

## Goal
Polish bank account numbers (NRB) and phone numbers typed by a user: parsed to their digits (an account number with spaces and an optional `PL` prefix, 26 digits with valid check digits; a phone with spaces, hyphens and an optional `+48` or `0048` prefix, 9 digits) or refused, and their digits as grouped text (`61 1090 1014 0000 0712 1981 2874`, `600 123 456`).

## Needed by
- HomeBudgetApps reminders/payee-details: the account number and recipient phone read from the user's text (HomeBudgetApps reminders/payee-details BR-4, HomeBudgetApps reminders/payee-details BR-5)
