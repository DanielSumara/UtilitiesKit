# Amount input text
Status: Implemented · Actual cost: $4.07 (4 sessions) · Level: capability · Repo: UtilitiesKit · Feature: formatting · Module or target: UtilitiesKit, UtilitiesKitTests · Depends on: formatting/amount, formatting/formatter-reuse

## Goal
An amount (`Decimal`) and an ISO 4217 code as the text a user would type for it, so a form can show a stored amount in an editable field: ASCII digits, the locale's decimal separator, no grouping, sign or symbol, a whole amount without a fraction and any other with the currency's fraction digits (Q-1). The text is exactly what formatting/amount parses back to the same amount; an amount it would refuse has no text (Q-2).

## Scope
- In:
  - One new output of `AmountFormatter` (formatting/amount Data): an amount's input text for a currency code
  - Swift Testing tests for it in UtilitiesKitTests and SwiftLint for the new sources
  - Owners: `UtilitiesKit/README.md`, `docs/specs/README.md` and `docs/specs/formatting/formatting.md`
- Out:
  - Parsing typed text, a currency's symbol and name: formatting/amount
  - Display text with the symbol and grouping ("2100,50 zł"): formatting/amount-text
  - Rounding or signing an amount the parser refuses, and a reason for the refusal: `nil` (Q-2)
  - Which field shows the text and when: the form, e.g. HomeBudgetApps reminders/amend-reminders/edit-form BR-4
  - Any money or amount type in UtilitiesKit: the caller passes `Money`'s amount and code (formatting/amount BR-7)
  - A release tag and `CHANGELOG.md`

## Glossary
| PL | EN | Meaning |
|---|---|---|
| Tekst do edycji kwoty | Amount input text | An amount written as a user would type it: "2100,50" in Polish, "2100.50" in English; no grouping, sign or symbol |
| Kwota całkowita | Whole amount | An amount whose value has no fraction: 2000, 2000.00 |

## User stories
- US-1 As a user I want an amount I saved to appear in an edit field as I would type it, with my language's decimal separator and the currency's decimal places, so that I can change it without deleting spaces or symbols.
- US-2 As a Core developer I want a stored `Decimal` and a currency code as editable text from the formatter I already inject, so that the text I show is exactly what the same formatter parses back.

## Data
- `AmountFormatter` gains `inputText(for amount: Decimal, isoCode: String) -> String?` — the amount's input text in the formatter's locale; `nil` for an unknown code (BR-2) or an amount the parser refuses (BR-6) (Q-3)
- Use: `AmountFormatter(locale: locale).inputText(for: 2100.5, isoCode: "PLN")` gives "2100,50" in pl_PL and "2100.50" in en_GB; 2000 gives "2000" in both

## Rules
- BR-1 The text reads only the formatter's locale and Foundation's currency data (formatting/amount BR-1): the same input gives the same text on every call, and `AmountFormatter()` follows the process language. The locale shapes only the decimal separator (BR-5).
- BR-2 A code that isn't known by formatting/amount BR-4 ("XYZ", "pln", "PL", "") gives `nil`, with no fallback.
- BR-3 The text is ASCII digits only, apart from the decimal separator of BR-4: the whole part has no grouping and no leading zero, "0" when the amount is below one; no sign, space, currency symbol or other character, whatever the locale's own digits and grouping.
- BR-4 A whole amount has no decimal separator and no fraction: 2000 and 2000.00 are "2000", zero is "0". Any other amount has the decimal separator followed by exactly the currency's fraction digits (formatting/amount BR-3), trailing zeros written (Q-1): 2100.5 PLN is "2100,50", 1.2 KWD "1,200". A currency with no fraction digits (JPY) is always whole (BR-6).
- BR-5 The decimal separator is the locale's when it is a comma or a dot, the two formatting/amount BR-2 accepts; any other locale separator gives a dot. A comma in pl_PL and de_DE; a dot in en_GB, en_US and ar_EG (whose own separator is "٫").
- BR-6 An amount the parser would refuse has no text: a negative amount, one with more fraction digits than its currency (counted by value, without trailing zeros: formatting/amount Q-4), one with more than 38 significant digits, leading zeros and trailing fraction zeros not counted (formatting/amount BR-3), or NaN gives `nil`; it is never rounded, truncated or signed (Q-2). Every text the output gives, parsed by `amount(from:isoCode:)` for the same code by a formatter in any locale, is exactly the amount.
- BR-7 Sources follow formatting/amount BR-7, and the output keeps formatting/formatter-reuse BR-1 and BR-3: any Foundation formatter it needs is created once per instance and known code and reused, and the formatter stays `Sendable`.
- BR-8 Owners are updated in the same change: `UtilitiesKit/README.md`'s status line says `AmountFormatter` also writes amount input text; `docs/specs/README.md` and `docs/specs/formatting/formatting.md` carry the formatting/amount-input-text row in sync with the spec's status.

## Screens
- HomeBudgetApps reminders/amend-reminders/edit-form: a stored amount as the form's editable text in the app locale (its BR-4, AC-3).

## Acceptance criteria
A formatter is Polish (pl_PL) and the code PLN unless a check gives another. An amount written with a fraction is built from its decimal string (`Decimal(string:)`), never from a `Double`.

- AC-1 Given the Polish formatter, when 2000, 2100.5, 0.5, 7.05, 12345678.9 and 0 are written, then they are "2000", "2100,50", "0,50", "7,05", "12345678,90" and "0" (BR-3, BR-4, BR-5).
- AC-2 Given the en_GB formatter, when the amounts of AC-1 are written, then they are "2000", "2100.50", "0.50", "7.05", "12345678.90" and "0" (BR-3, BR-4, BR-5).
- AC-3 Given the Polish formatter, when "2000.00", "12.500" and "0.00" as decimals are written, then they are "2000", "12,50" and "0" (BR-4).
- AC-4 Given the Polish formatter, when 1500 is written for JPY, 1.2 and 1250.505 for KWD and 3.1 for EUR, then they are "1500", "1,200", "1250,505" and "3,10" (BR-4).
- AC-5 Given formatters for de_DE, en_US and ar_EG, when 2100.5 is written, then it is "2100,50", "2100.50" and "2100.50" (BR-3, BR-5).
- AC-6 Given the Polish formatter, when -1, -0.5, 2.675, 0.001 and `Decimal.nan` are written for PLN, 15.5 for JPY and 1.2345 for KWD, then each is `nil` (BR-6).
- AC-7 Given the Polish formatter, when 2100.5 is written for "XYZ", "pln", "PL" and "", then each is `nil` (BR-2).
- AC-8 Given the Polish formatter, when 12345678901234567890123456789012345678 is written, then it is "12345678901234567890123456789012345678"; 1234567890123456789012345678901234567.5 is "1234567890123456789012345678901234567,50"; and 123456789012345678901234567890123456789 is `nil` (BR-6).
- AC-9 Given every text AC-1 to AC-5 and AC-8 give, when the Polish and the en_GB formatters parse it with `amount(from:isoCode:)` for its code, then each gives exactly the amount written (BR-6).
- AC-10 Given `AmountFormatter()` with no argument, when 2100.5 PLN is written, then it matches the process language: "2100,50" when `Locale.current`'s language is Polish, "2100.50" when it is English (BR-1).
- AC-11 (code review) Given `AmountFormatter`, then `inputText(for:isoCode:)` is public with the signature Data defines, any Foundation formatter it uses is reused per formatting/formatter-reuse BR-1 and BR-3, and the increment adds no public type, static or shared instance, `Locale.current` read, copy, String Catalog, resource, package dependency or money type (Data, BR-1, BR-7).
- AC-12 The lint command, the tests command (Polish and English configurations) and the `UtilitiesKit` iOS build command from `UtilitiesKit/CLAUDE.md` › Commands succeed with no warnings, and the tests run UtilitiesKitTests (BR-7).
- AC-13 (code review) Given `UtilitiesKit/README.md`, then its status line says `AmountFormatter` writes amount input text; given `docs/specs/README.md` and `docs/specs/formatting/formatting.md`, then the formatting/amount-input-text row carries the spec's status (BR-8).

## Open questions
- —

## Changelog
- 2026-11-14 Drafted from the placeholder: `AmountFormatter.inputText(for:isoCode:)`, a whole amount without a fraction and any other with the currency's fraction digits, the locale's comma or dot, `nil` for an amount the parser refuses (Q-1–Q-3) (create-spec)
- 2026-11-14 BR-6 counts the 38-digit limit in significant digits as formatting/amount BR-3 does, and NaN gives `nil`; AC-6 and AC-8 follow; Approved (review-spec revalidation)
- 2026-11-15 Implemented: [plan](../../plans/formatting/amount-input-text.md), ad0edd9..9be72b7
