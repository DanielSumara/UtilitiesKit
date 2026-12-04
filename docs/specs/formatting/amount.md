# Amount
Status: Implemented · Actual cost: $5.31 (6 sessions) · Level: capability · Repo: UtilitiesKit · Feature: formatting · Module or target: UtilitiesKit, UtilitiesKitTests · Depends on: —

## Goal
Amounts typed by a user and the currencies they are in: one preconfigured `AmountFormatter` turns typed text into a `Decimal` for an ISO 4217 code, with a comma or a dot as the decimal separator and optional spaces between thousands, and gives a currency's display-ready symbol and localized name in its locale. An amount is either exactly what was typed or absent: never rounded, never guessed (BR-2, BR-3). Fraction digits come from the currency, not from the caller (Q-1).

## Scope
- In:
  - `AmountFormatter`: one formatter configured with a `Locale`, defaulting to `.autoupdatingCurrent`
  - Its outputs: a typed amount for a currency code, a currency's symbol and a currency's localized name
  - Swift Testing tests for the public API in UtilitiesKitTests and SwiftLint for the new sources
  - Owners: `UtilitiesKit/README.md`, `docs/specs/README.md` and `docs/specs/formatting/formatting.md`
- Out:
  - Formatting a `Decimal` and a code for display ("1234,50 zł"): the first screen that shows an amount (formatting index › Later)
  - Whether an amount is required or above zero, and its message: the form's rule, e.g. HomeBudgetApps reminders/configure-reminders/reminder-form BR-7, built with validation/validators' `ValidationRule`
  - Which currencies a screen offers: the app (HomeBudgetApps reminders/configure-reminders/reminder-form Data)
  - A currency's fraction digits as public API or on `DK.CurrencyOption`: `HomeBudgetApps/docs/nice-to-have.md` "Currency fraction digits"
  - Signs, arithmetic, exponents, digits of other scripts and grouping with a dot, a comma or an apostrophe: rejected (BR-2, Q-3)
  - Any money or amount type in UtilitiesKit: `Money` stays in DataKit (formatting/month-title Q-2)
  - User-facing copy, a String Catalog or resources: symbols and names come from locale data, not copy
  - A release tag and `CHANGELOG.md`

## Glossary
| PL | EN | Meaning |
|---|---|---|
| Kwota | Amount | A non-negative decimal number of a currency's units, typed by a user |
| Kod waluty | Currency code | An ISO 4217 code of three uppercase letters, e.g. "PLN" |
| Separator dziesiętny | Decimal separator | A comma or a dot between the whole part and the fraction of a typed amount |
| Spacja grupująca | Grouping space | A space, no-break space (U+00A0) or narrow no-break space (U+202F) between groups of three digits of the whole part |
| Miejsca po przecinku | Fraction digits | The digits after the decimal separator, without trailing zeros; their maximum is the currency's |
| Symbol waluty | Currency symbol | The locale's short mark for a currency: "zł" in Polish, "PLN" in British English |
| Nazwa waluty | Currency name | The locale's name of a currency: "złoty polski" in Polish, "Polish Zloty" in English |

## User stories
- US-1 As a user I want to type an amount with a comma or a dot, with or without spaces between thousands, so that "12,5", "12.5" and "1 234,50" each mean what I typed, whatever the app's language.
- US-2 As a user I want an amount with more decimal places than its currency has, or with a sign or letters, to be refused rather than rounded or guessed, so that I never save an amount I didn't mean.
- US-3 As a Core developer I want a currency's symbol and name in the app's language from its ISO code so that a currency picker is display-ready without copy of my own.

## Data
- `AmountFormatter` (public struct, `Sendable`): one preconfigured amount formatter; holds a locale and no other state
  - `init(locale: Locale = .autoupdatingCurrent)` — the app's Core passes the injected locale; a caller may leave it out and take the process fallback
  - `amount(from text: String, isoCode: String) -> Decimal?` — the typed amount; `nil` when the text isn't an amount (BR-2), has more fraction digits than the currency (BR-3) or the code is unknown (BR-4)
  - `currencySymbol(isoCode: String) -> String?` — the locale's symbol; `nil` for an unknown code (BR-4, BR-5)
  - `currencyName(isoCode: String) -> String?` — the locale's name; `nil` for an unknown code (BR-4, BR-6)
- A currency's fraction digits are internal to the formatter (Q-1)
- Use: `AmountFormatter(locale: locale).amount(from: "1 234,50", isoCode: "PLN")` gives 1234.5; `currencySymbol(isoCode: "PLN")` gives "zł" and `currencyName(isoCode: "PLN")` "złoty polski" in pl_PL

## Rules
- BR-1 `AmountFormatter` is a value type configured once with a locale, falling back to `.autoupdatingCurrent` when omitted. It reads only that locale and Foundation's currency data: no process locale read inside its methods and no shared or static formatter instance. The same formatter gives the same result for the same input on every call.
- BR-2 Typed text is an amount only in this form, the same in every locale; anything else gives `nil`:
  - whitespace and newlines around it are ignored;
  - a whole part of ASCII digits, either plain ("1234") or grouped: one to three digits, then groups of exactly three digits each after one grouping space ("1 234", "12 345 678") (Q-2);
  - then optionally one decimal separator, a comma or a dot, followed by ASCII digits with no spaces; either part may be empty but not both, so ",5" is 0.5 and "5," is 5;
  - no sign, letter, currency symbol, second separator, exponent or other character (Q-3). So "1,234" is 1.234 for a currency with three fraction digits, while PLN refuses it (BR-3), and "1.234,5" is `nil` in every locale.
- BR-3 An amount keeps every digit typed: never rounded or truncated. Its fraction digits, trailing zeros not counted, are at most the currency's from Foundation's currency data (PLN, EUR, USD and GBP 2, JPY 0, KWD 3; this data may differ from ISO 4217's minor unit), otherwise `nil` (Q-4). Text with more than 38 significant digits, which `Decimal` can't always hold exactly, gives `nil`. Leading zeros are allowed and zero is an amount.
- BR-4 A known currency code is three uppercase ASCII letters in Foundation's `Locale.Currency.isoCurrencies`. For any other code ("XYZ", "pln", "PL", "") each output gives `nil`, with no fallback.
- BR-5 The symbol is the formatter's locale's symbol for the code, from locale data: "zł", "€", "USD", "GBP" in pl_PL; "PLN", "€", "US$", "£" in en_GB for PLN, EUR, USD and GBP.
- BR-6 The name is the formatter's locale's name for the code, from locale data and as the locale writes it, with no change of case: "złoty polski", "euro", "dolar amerykański", "funt szterling" in pl_PL; "Polish Zloty", "Euro", "US Dollar", "British Pound" in en_GB.
- BR-7 The sources import Foundation only, live under `Sources/UtilitiesKit/Formatting`, and follow the repo rules: one type per file, a file named after its type, public access on the product's API, and no comments. No package dependency, product, resource or localization is added, and no money or amount type enters the package: the formatter takes and returns `String` and `Decimal`.
- BR-8 Owners are updated in the same change: `UtilitiesKit/README.md`'s status line names `AmountFormatter`; `docs/specs/README.md` and `docs/specs/formatting/formatting.md` carry the formatting/amount row in sync with the spec's status.

## Screens
- HomeBudgetApps reminders/configure-reminders/reminder-form: the amount is parsed for the chosen currency, and the currency options take their symbol and name (HomeBudgetApps reminders/configure-reminders/reminder-form BR-7, HomeBudgetApps reminders/configure-reminders/reminder-form BR-11, Data, HomeBudgetApps reminders/configure-reminders/reminder-form AC-8).

## Acceptance criteria
A formatter is Polish (pl_PL) and the code PLN unless a check gives another.

- AC-1 Given the Polish formatter and one for en_GB, when "12,5", "12.5" and " 12,5\n" are parsed, then each is 12.5 (BR-1, BR-2).
- AC-2 Given the Polish formatter, when "1234,50", "1 234,50", "1\u{00A0}234,50", "1\u{202F}234.50" and "12 345 678" are parsed, then they are 1234.5, 1234.5, 1234.5, 1234.5 and 12345678 (BR-2).
- AC-3 Given the Polish formatter, when "12 34", "1234 567", "1 23", "1  234", " 1 234,5 0" and "1 234 ,5" are parsed, then each is `nil` (BR-2).
- AC-4 Given the Polish formatter, when ",5", "5," and "1,234" are parsed, then they are 0.5, 5 and `nil`; when "1.234,5", "1,234.5", "1,2,3", ",", ".", "" and "   " are parsed, then each is `nil` (BR-2, BR-3).
- AC-5 Given the Polish formatter, when "-3", "+3", "−3", "abc", "12zł", "zł 12", "1e3", "١٢" and "１２" are parsed, then each is `nil` (BR-2).
- AC-6 Given the Polish formatter, when "12,34", "12,500" and "12,345" are parsed for PLN, then they are 12.34, 12.5 and `nil`; for JPY "1500", "15,0" and "15,5" are 1500, 15 and `nil`; for KWD "1,234" and "1,2345" are 1.234 and `nil` (BR-3).
- AC-7 Given the Polish formatter, when "0", "0,00", "007,50" and "1 250,505" for KWD are parsed, then they are 0, 0, 7.5 and 1250.505; "12345678901234567890123456789012345678" is that number exactly, and "123456789012345678901234567890123456789" is `nil` (BR-3).
- AC-8 Given the Polish formatter, when "12,5" is parsed for "XYZ", "pln", "PL" and "", then each is `nil`, and the symbol and name of each of those codes are `nil` (BR-4).
- AC-9 Given the Polish formatter, when asked for the symbols of PLN, EUR, USD and GBP, then they are "zł", "€", "USD" and "GBP"; given en_GB, then "PLN", "€", "US$" and "£" (BR-5).
- AC-10 Given the Polish formatter, when asked for the names of PLN, EUR, USD and GBP, then they are "złoty polski", "euro", "dolar amerykański" and "funt szterling"; given en_GB, then "Polish Zloty", "Euro", "US Dollar" and "British Pound" (BR-6).
- AC-11 Given `AmountFormatter()` with no argument, when asked for the name of PLN, then it matches the process language: "złoty polski" when `Locale.current`'s language is Polish, "Polish Zloty" when it is English (BR-1).
- AC-12 (code review) Given `AmountFormatter`, then it is a public `Sendable` struct with `init(locale:)` defaulting to `.autoupdatingCurrent` and the three methods Data defines, a currency's fraction digits are not public, and it has no static or shared instance (Data, BR-1).
- AC-13 (code review) Given this increment's sources, then they import Foundation only, follow `CLAUDE.md` › Code style with one type per file named after its type and no comments, hold no copy, String Catalog or resource, read no `Locale.current`, and add no package dependency, product or money type (BR-1, BR-7).
- AC-14 The lint command, the tests command (Polish and English configurations) and the `UtilitiesKit` iOS build command from `UtilitiesKit/CLAUDE.md` › Commands succeed with no warnings, and the tests run UtilitiesKitTests (BR-7).
- AC-15 (code review) Given `UtilitiesKit/README.md`, then its status line names `AmountFormatter`; given `docs/specs/README.md` and `docs/specs/formatting/formatting.md`, then the formatting/amount row carries the spec's status (BR-8).

## Open questions
- —

## Changelog
- 2026-11-02 Drafted from the placeholder: one `AmountFormatter` with `amount(from:isoCode:)`, `currencySymbol(isoCode:)` and `currencyName(isoCode:)`; fraction digits from the currency and counted without trailing zeros; grouping spaces accepted, no sign (Q-1–Q-4) (create-spec)
- 2026-11-02 Revalidated: the known-code list named as `Locale.Currency.isoCurrencies` (BR-4), the "1,234" example tied to BR-3 (BR-2) and the 38-digit reason corrected (BR-3); Approved (review-spec round 2)
- 2026-11-02 Implemented: [plan](../../plans/formatting/amount.md), 4867d5e..9814df1
