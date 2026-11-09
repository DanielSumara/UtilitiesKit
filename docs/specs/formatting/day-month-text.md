# Day and month text
Status: Not started · Level: capability · Repo: UtilitiesKit · Feature: formatting · Depends on: —

Placeholder: `/create-spec formatting/day-month-text` drafts it in place.

## Goal
A Gregorian date's day and full month name without the year, as the locale writes them ("15 października", "15 October"), from `DisplayDateFormatter`; `nil` for a date that does not exist.

## Needed by
- HomeBudgetApps reminders/mark-executed/complete-item: the popover's due date and the Done rows' completed-on date (BR-4, BR-6; reminders/decisions/mark-executed/complete-item Q-2)
