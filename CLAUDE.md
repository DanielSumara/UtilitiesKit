# UtilitiesKit repo

Public Swift package of domain-agnostic utilities for the HomeBudget apps. Workspace rules: `../CLAUDE.md`.

## Rules
- Two products, iOS 26 and macOS 26: `UtilitiesKit`, Foundation only; no UI, no domain types (money, days and providers live in the apps' DataKit; the Gregorian `CalendarDate` is allowed)
- Second product `TestUtilitiesKit` (test helpers; Foundation, Testing, Difference), tests in `TestUtilitiesKitTests`, run in both language configurations (Polish, English) of the test plan `UtilitiesKit.xctestplan`; dependency Difference pinned exactly 1.1.0; test targets only link it, never the `UtilitiesKit` target
- Date formatters take an injected `Locale`, `Calendar` and `TimeZone`, each defaulting to `.autoupdatingCurrent`; the date converter takes an injected `TimeZone` defaulting to `.autoupdatingCurrent` and always computes in the Gregorian calendar; other formatters and parsers take an injected `Locale`, except those whose output is the same in every locale (`AccountNumberFormatter`, `PhoneNumberFormatter`), a validator's rule when it is built; a singleton may be passed or stored as a value, never have members called on it; clocks, logging and image scaling are contracts the apps implement
- Every public API has Swift Testing tests (`Tests/UtilitiesKitTests`)
- Copy in its String Catalog (`utilities.{area}.{element}`), pl and en (spec tables in `{spec id}-copies.md`), read with `String(localized:)`, never selected by a passed `Locale`
- Public API is the product: SemVer tags, `CHANGELOG.md` per release

## Commands
- Lint: `swiftlint lint --strict --quiet`
- Tests: `xcodebuild -scheme UtilitiesKit-Package -testPlan UtilitiesKit -destination 'platform=macOS' test` (Polish and English configurations)
- iOS: `xcodebuild -scheme UtilitiesKit -destination 'generic/platform=iOS' build`; `xcodebuild -scheme TestUtilitiesKit -destination 'generic/platform=iOS' build`
