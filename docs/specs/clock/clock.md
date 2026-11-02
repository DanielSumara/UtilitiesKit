# Clock
Level: index · Repo: UtilitiesKit · Module: UtilitiesKit

## Goal
Time for the apps without calling `Date()`: a wall-clock contract an app injects, and calendar dates of its instants in a calendar and time zone.

## Glossary
| PL | EN | Meaning |
|---|---|---|
| Zegar ścienny | Wall clock | The injected source of the current instant, replaced by a fixed clock in tests |

## Specs
| Spec | Level | Scope | Mockup | Status |
|---|---|---|---|---|
| [clock/wall-clock](wall-clock.md) | capability | `WallClock` (now, time changes); `CalendarDateConverter`: an instant's `CalendarDate` and weekday, a date's start instant, in a calendar and time zone | — | Draft |

## Later
