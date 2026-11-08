# Decisions: formatting/amount-text

- Q-1 Which form does an amount take in English, where Foundation writes 120 PLN as "PLN 120.00" in en_GB while the HomeBudget Apps canvas draws "120.00 zł"? → The locale's own currency format exactly as Foundation writes it: "120,00 zł" in Polish, "PLN 120.00" in British English; no house style with the currency's home symbol after the number. The canvas pages that draw English amounts follow this text. Shapes: Goal, Scope › Out, BR-3, AC-1–AC-3. (create-spec, 2026-11-08)
- Q-2 How is an amount with more fraction digits than its currency rounded for display? → To the nearest, a half away from zero, as Polish accounting rounds: 2.675 PLN is "2,68 zł", 0.005 PLN "0,01 zł". Shapes: Goal, BR-4, AC-5. (create-spec, 2026-11-08)
