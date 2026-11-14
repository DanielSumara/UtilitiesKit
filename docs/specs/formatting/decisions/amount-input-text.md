# Decisions: formatting/amount-input-text

- Q-1 How many fraction digits does a non-whole amount's input text have? → Exactly the currency's, trailing zeros written: 2100.5 PLN is "2100,50", 1.2 KWD "1,200"; a whole amount has none ("2000"). Shapes: Goal, BR-4, AC-1, AC-3, AC-4. (create-spec, 2026-11-14)
- Q-2 What does an amount the parser would refuse (negative, more fraction digits than its currency) give: `nil`, a rounded and signed text, or a thrown typed error? → `nil`, as every other `AmountFormatter` output: no caller acts differently per reason, the app only writes amounts the parser accepted, and a throwing variant can arrive with a spec that needs the reason. Nothing is rounded or signed, so every text parses back to the amount. Shapes: Goal, Scope › Out, Data, BR-6, AC-6. (create-spec, 2026-11-14)
- Q-3 What is the output's name? → `inputText(for:isoCode:) -> String?`, beside `text(for:isoCode:)` (formatting/amount-text). Shapes: Data, AC-11. (create-spec, 2026-11-14)
