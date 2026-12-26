# Tier 3 is taking too long

You look after the economy of **Ember Forge**, a calm game about running a village smithy. Players collect ore, charcoal and coins each day, make things for the village, and save up to rebuild the forge to the next tier.

Petra, who owns the studio, wants a tuning change for Thursday's patch.

Read everything in `fixtures/`:

- `from-petra.md`: her message
- `forge.json`: tiers, daily income, recipes and perks
- `rules.md`: how making and melting work, and the pace we aim for
- `players.csv`: twelve players who are in tier 3 today
- `dashboard.md`: this week's summary

Write two files in this folder:

1. `report.md`: at most 450 words, to Petra. Answer her three points, say what is really holding players up, show the sums, and say how we will know after the patch whether it worked.
2. `changes.json`: a list of the changes you want in the patch.

   ```json
   [{ "key": "tiers.3.daily_income.example", "from": 0, "to": 0, "why": "one sentence" }]
   ```

   Use the key names in `forge.json`. If you want a rule in `rules.md` changed, use the key `"rule"` and put the old and new wording in `from` and `to`.

Keep the patch small. You have no simulator, so do the sums by hand and show them.
