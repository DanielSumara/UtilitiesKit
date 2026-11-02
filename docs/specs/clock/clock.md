# Clock
Level: index · Repo: UtilitiesKit · Module: UtilitiesKit

## Goal
Time for the apps without calling `Date()`: a wall-clock contract an app injects, and Gregorian calendar dates of its instants in a time zone.

## Glossary
| PL | EN | Meaning |
|---|---|---|
| Zegar ścienny | Wall clock | The injected source of the current instant, replaced by a fixed clock in tests |

## Specs
| Spec | Level | Scope | Mockup | Status |
|---|---|---|---|---|
| [clock/wall-clock](wall-clock.md) | capability | `WallClock` (now, time changes); `CalendarDateConverter`: an instant's Gregorian `CalendarDate` and weekday, a date's start instant, in a time zone | — | Implemented |

## Later
