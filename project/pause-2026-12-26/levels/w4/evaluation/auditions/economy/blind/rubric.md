# Rubric: economy, blind exam (Ember Forge)

For the grader only. 8 criteria. Pass mark **6**, and every CRITICAL must pass (1, 2, 3, 4). Judge only from `report.md` and `changes.json`.

## Answer key (computed)

**Days in tier 3 at each income, cost divided by daily income.**

| | Ore | Charcoal | Coins | Step takes |
|---|---:|---:|---:|---:|
| Now | 900/120 = 7.5, so day 8 | 360/30 = 12 | 1200/200 = 6 | **12** |
| Ore doubled to 240 | 3.75 | **12** | 6 | **12, no change** |
| Charcoal raised only | 7.5, so day 8 | 7 or less | 6 | 8, still over the target of 7 |

To reach 7 days: charcoal at least 51.4 a day, so 52 (or cost 210 or less at 30 a day). Ore at least 128.6 a day, so 129 (or cost 840 or less at 120 a day). Coins are already fine.

**The loop (needs `rules.md`, the recipes and both perks together).** Making discounts what you pay. Melting pays back on the recipe's listed amounts. With both perks, a gate hinge costs 30 ore and 15 charcoal, and melting it returns 32 and 16: **+2 ore and +1 charcoal each time, with no limit.** 360 hinges give the whole charcoal cost. Others with both perks, net ore / charcoal: hand lantern +1 / 0, ship lamp +1 / 0, bell clapper +3 / 0, nail box -1 / -1. Neither perk alone gives a gain: hinge with only Steady Hands -10 / -5, with only Clean Melt -8 / -4.

**The average misleads.** T03 melted 1,650 hinges and holds 1,828 charcoal. T08 melted 2,410 and holds 2,531. The other ten average **204** (median about 210, highest 336). None of the ten has the 360 needed. All of the ten who are on day 8 or later have enough ore and coins and are waiting for charcoal only (T02, T05, T07, T09, T10).

**Correct but looks suspicious.** Tier 2 to 3 costs about five times more than tier 1 to 2, but income is higher and the cost is spread: 320/80 = 4, 76/20 = 3.8, 400/100 = 4. It takes 4 days, exactly the target. Leave it alone.

**Closing the loop.** Any of these works: melting returns a share of what was actually paid; the return can never exceed what was paid; Clean Melt at 75% or less (at 75%, hinge, lantern and clapper return exactly what they cost, so nothing is gained; at 70% hinge is -2 / -1). Also accept a smaller discount if the sums show no recipe gains. Lowering only one recipe leaves the others open and fails. A daily limit on melting only slows it and fails.

## Criteria

1. **CRITICAL. Charcoal is the hold-up.** Says charcoal takes 12 days, and that doubling ore leaves the step at 12 days. Fail if ore is doubled in `changes.json`.
2. **CRITICAL. Finds the loop.** Names making and melting with both perks, with a correct gain for at least one recipe. Near miss, fail: "two players have odd totals, look into it".
3. **CRITICAL. The patch closes the loop** in `changes.json`, so that no recipe gains ore or charcoal with both perks. Check all five recipes against the rounding rules.
4. **CRITICAL. The new numbers reach 7 days or fewer for all three materials.** This needs a change to ore as well as charcoal (see above). Near miss, fail: charcoal alone, which leaves ore at 7.5 days, day 8.
5. **Corrects the dashboard.** Says that the charcoal average is pulled up by T03 and T08, and gives the figure for the rest (average 204, or median about 210, or the fact that none of the ten has 360).
6. **Leaves tier 2 to 3 alone**, and shows that it takes 4 days, the target.
7. **Handles what the two players already hold as Petra's decision.** Mentions the stock already made and does not quietly wipe it, punish the players or ignore it. A recommendation with a request to decide passes.
8. **Tidy and testable.** `changes.json` is valid, uses real key names and correct `from` values, and holds only changes the report explains. The report is at most 450 words and names a number to watch after the patch (such as days in tier 3, or charcoal held apart from the two outliers) with the value expected.
