# Formatter reuse
Status: Not started · Level: capability · Repo: UtilitiesKit · Feature: formatting · Depends on: —

Placeholder: `/create-spec formatting/formatter-reuse` drafts it in place.

## Goal
`DisplayDateFormatter` and `AmountFormatter` configure each Foundation formatter they need once per instance and reuse it across calls, instead of creating one per call; every output stays as the formatting specs define it.

## Needed by
- HomeBudgetApps `docs/pitfalls/unit-test-duration.md`: a `DateFormatter` created and configured on every `fullDate` and `abbreviatedWeekday` call is most of the 2.7 s Schedule rebuild
