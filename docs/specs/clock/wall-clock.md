# Wall clock
Status: Not started · Level: capability · Repo: UtilitiesKit · Feature: clock · Depends on: —

Placeholder: `/create-spec clock/wall-clock` drafts it in place.

## Goal
The wall-clock contract a Core injects instead of calling `Date()`, and the calendar date (year, month, day, weekday) of an instant and the start instant of a calendar date, in a given calendar and time zone, and the time changes that may move today.

## Needed by
- HomeBudgetApps reminders/configure-reminders/reminder-form: today's date and weekday for the opening values, and a `Day` to and from the `Date` of `DS.DayPicker` (its BR-3, Data)
- HomeBudgetApps reminders/schedule-reminders: today's `Day` from the current instant in a calendar and time zone, and a stream of time changes carrying no value, which a fake delivers on demand (its BR-1, BR-3)
