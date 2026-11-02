# Wall clock
Status: Not started · Level: capability · Repo: UtilitiesKit · Feature: clock · Depends on: —

Placeholder: `/create-spec clock/wall-clock` drafts it in place.

## Goal
The wall-clock contract a Core injects instead of calling `Date()`, and the calendar date (year, month, day, weekday) of an instant and the start instant of a calendar date, in a given calendar and time zone.

## Needed by
- HomeBudgetApps reminders/configure-reminders/reminder-form: today's date and weekday for the opening values, and a `Day` to and from the `Date` of `DS.DayPicker` (its BR-3, Data)
