# UtilitiesKit

Domain-agnostic Swift utilities for iOS, iPadOS and macOS apps: locale-aware formatters and parsers, composable validators, and small contracts (logging, wall clock) that apps implement and inject.

> Status: package skeleton, the logger contract (`LogLevel`, `Logger`), the validators (`ValidationResult`, `ValidationRule`, `Validator`), the date formatter (`DisplayDateFormatter`: month title, weekday and month names, a day's abbreviated weekday, day and month (`dayMonth`: the day and full month name without the year) and full date with weekday, short standalone month names (`shortMonthNames`) and a year on its own (`yearText(year:)`); `WeekdayName`), the amount formatter (`AmountFormatter`, which also writes amount text and amount input text) and the wall clock with calendar dates (`WallClock`, `CalendarDate`, `CalendarDateConverter`), the payment number formatters (`AccountNumberFormatter`, `PhoneNumberFormatter`); further utilities arrive with the specs that need them (`docs/specs/`).

- Foundation only, Swift 6, strict concurrency; iOS 26 and macOS 26
- Fully unit-tested public API (Swift Testing)
- Polish and English copy (String Catalog)

```swift
.package(url: "https://github.com/DanielSumara/UtilitiesKit.git", from: "0.1.0")
```

License: see [LICENSE](LICENSE).
