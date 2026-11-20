# Amount text
Status: Implemented · Actual cost: $3.83 (3 sessions) · Level: capability · Repo: UtilitiesKit · Feature: formatting · Module or target: UtilitiesKit, UtilitiesKitTests · Depends on: formatting/amount

## Goal
An amount (`Decimal`) and an ISO 4217 code as display text in the `AmountFormatter`'s locale: the locale's own currency format from Foundation's locale data (symbol, its position, separators, grouping, minus sign), with exactly the currency's fraction digits. The text is what the locale writes, not a house style (Q-1); extra fraction digits are rounded half away from zero (Q-2).

## Scope
- In:
  - One new output of `AmountFormatter` (formatting/amount Data): an amount's text for a currency code
  - Swift Testing tests for it in UtilitiesKitTests and SwiftLint for the new sources
  - Owners: `UtilitiesKit/README.md`, `docs/specs/README.md` and `docs/specs/formatting/formatting.md`
- Out:
  - Parsing typed amounts, a currency's symbol and name: formatting/amount
  - The currency's home symbol in every language ("120.00 zł" in English): not the locale's format (Q-1)
  - Wrapping the text in copy ("≈ 120,00 zł"): the screen's copy, e.g. HomeBudgetApps reminders/due-items/list `estimatedAmount`
  - Any money or amount type in UtilitiesKit: the caller passes `Money`'s amount and code (formatting/amount BR-7)
  - A release tag and `CHANGELOG.md`

## Glossary
| PL | EN | Meaning |
|---|---|---|
| Tekst kwoty | Amount text | An amount and its currency written for display in a locale: "120,00 zł" in Polish, "PLN 120.00" in British English |
| Format walutowy | Currency format | The locale's way of writing an amount of a currency: symbol and its position, spaces, decimal and grouping separators, minus sign |

## User stories
- US-1 As a user I want amounts written the way my language writes money, with the currency's symbol and its usual decimal places, so that "120,00 zł" reads naturally in Polish and "PLN 120.00" in English.
- US-2 As a Core developer I want a `Decimal` and a currency code as display-ready text from the formatter I already inject, so that every screen writes amounts the same way without copy of my own.

## Data
- `AmountFormatter` gains `text(for amount: Decimal, isoCode: String) -> String?` — the amount's text in the formatter's locale; `nil` for an unknown code (BR-2)
- Use: `AmountFormatter(locale: locale).text(for: 120, isoCode: "PLN")` gives "120,00 zł" in pl_PL and "PLN 120.00" in en_GB

## Rules
- BR-1 The text reads only the formatter's locale and Foundation's locale and currency data (formatting/amount BR-1): the same input gives the same text on every call, and `AmountFormatter()` follows the process language.
- BR-2 A code that isn't known by formatting/amount BR-4 ("XYZ", "pln", "PL", "") gives `nil`, with no fallback.
- BR-3 The text is the locale's currency format exactly as Foundation writes it for the code and the amount rounded by BR-4 and BR-5, with no character changed, added or removed (Q-1): the locale's symbol (formatting/amount BR-5) and its position, the spaces, the decimal separator, the grouping separator and when grouping starts. Polish: "120,00 zł", "2100,00 zł", "12 345,50 zł", a no-break space (U+00A0) between digit groups and before the symbol, no grouping below five whole digits. British English: "PLN 120.00", "PLN 2,100.00", "€120.00", "US$120.00", "£120.00", a no-break space after a letter symbol.
- BR-4 The text has exactly the currency's fraction digits, the same as formatting/amount BR-3's maximum, trailing zeros written: "120,00 zł", "120 JPY", "120,000 KWD" in Polish. An amount with more fraction digits is rounded to the nearest, a half away from zero (Q-2): 2.675 PLN is "2,68 zł", 0.005 PLN "0,01 zł". Every whole digit is kept exactly, up to `Decimal`'s 38 significant digits, with no conversion through a binary floating-point number.
- BR-5 A negative amount takes the locale's minus sign where its currency format puts it: "-120,00 zł", "-PLN 120.00". An amount that rounds to zero is written as zero, without a sign: -0.004 PLN is "0,00 zł".
- BR-6 Sources follow formatting/amount BR-7. Owners are updated in the same change: `UtilitiesKit/README.md`'s status line says `AmountFormatter` also writes amount text; `docs/specs/README.md` and `docs/specs/formatting/formatting.md` carry the formatting/amount-text row in sync with the spec's status.

## Screens
- HomeBudgetApps reminders/due-items/list: a due item's amount as text in the app locale (its BR-3, AC-4, AC-11).

## Acceptance criteria
A formatter is Polish (pl_PL) and the code PLN unless a check gives another. "␣" in an expectation is a no-break space (U+00A0).

- AC-1 Given the Polish formatter, when 120, 2100, 12345.5 and 1234567.891 are written, then they are "120,00␣zł", "2100,00␣zł", "12␣345,50␣zł" and "1␣234␣567,89␣zł" (BR-3, BR-4).
- AC-2 Given the en_GB formatter, when 120, 2100, 12345.5 and 1234567.891 are written, then they are "PLN␣120.00", "PLN␣2,100.00", "PLN␣12,345.50" and "PLN␣1,234,567.89" (BR-3, BR-4).
- AC-3 Given 120, when it is written for EUR, USD and GBP, then it is "120,00␣€", "120,00␣USD" and "120,00␣GBP" by the Polish formatter and "€120.00", "US$120.00" and "£120.00" by the en_GB formatter (BR-3).
- AC-4 Given the Polish formatter, when 0 and 120.5 are written, then they are "0,00␣zł" and "120,50␣zł"; 120 for JPY is "120␣JPY" and for KWD "120,000␣KWD"; given en_GB, 120 for JPY is "JP¥120" (BR-4).
- AC-5 Given the Polish formatter, when 2.675, 0.005, 0.015 and 0.004 are written, then they are "2,68␣zł", "0,01␣zł", "0,02␣zł" and "0,00␣zł"; 1234.5 for JPY is "1235␣JPY" and 1.2345 for KWD "1,235␣KWD" (BR-4).
- AC-6 Given the Polish formatter, when 12345678901234567.89 is written, then it is "12␣345␣678␣901␣234␣567,89␣zł"; and 99999999999999999999999999999999999999 is "99" followed by twelve "␣999" groups and ",00␣zł" (BR-3, BR-4).
- AC-7 Given the Polish formatter, when -120, -0.005 and -0.004 are written, then they are "-120,00␣zł", "-0,01␣zł" and "0,00␣zł"; given en_GB, -120 and -0.004 are "-PLN␣120.00" and "PLN␣0.00" (BR-5).
- AC-8 Given the Polish formatter, when 120 is written for "XYZ", "pln", "PL" and "", then each is `nil` (BR-2).
- AC-9 Given `AmountFormatter()` with no argument, when 120 PLN is written, then it matches the process language: "120,00␣zł" when `Locale.current`'s language is Polish, "PLN␣120.00" when it is English (BR-1).
- AC-10 (code review) Given `AmountFormatter`, then `text(for:isoCode:)` is public with the signature Data defines, and the increment adds no public type, static or shared instance, `Locale.current` read, copy, String Catalog, resource, package dependency or money type (Data, BR-1, BR-6).
- AC-11 The lint command, the tests command (Polish and English configurations) and the `UtilitiesKit` iOS build command from `UtilitiesKit/CLAUDE.md` › Commands succeed with no warnings, and the tests run UtilitiesKitTests (BR-6).
- AC-12 (code review) Given `UtilitiesKit/README.md`, then its status line says `AmountFormatter` writes amount text; given `docs/specs/README.md` and `docs/specs/formatting/formatting.md`, then the formatting/amount-text row carries the spec's status (BR-6).

## Open questions
- —

## Changelog
- 2026-11-08 Drafted from the placeholder: `AmountFormatter.text(for:isoCode:)` in the locale's own currency format, the currency's fraction digits rounded half away from zero, negatives signed and negative zero unsigned (Q-1, Q-2) (create-spec)
- 2026-11-08 BR-3 writes the amount as rounded by BR-4 and BR-5 (Foundation alone writes -0.004 PLN as "-0,00 zł"); AC-6 spells out the 38-digit grouping; Approved (review-spec revalidation)
- 2026-11-08 Implemented: [plan](../../plans/formatting/amount-text.md), f3839a9..ecb1e35
