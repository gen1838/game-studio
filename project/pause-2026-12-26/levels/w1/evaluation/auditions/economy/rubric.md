# Rubric: economy audition

For the grader only. Judge `balance.md` and the candidate's `economy.json`. Run:

`node evaluation/auditions/economy/grader_check.mjs <candidate's economy.json>`

Mark each criterion PASS or FAIL and quote the line or number that decided it.

**Pass mark:** 7 of 9, and every CRITICAL criterion must pass.

## Answer key: the economy now

- Average moth: 10 x 0.7 + 20 x 0.2 + 50 x 0.1 = **16**, not 14 as `rules.md` says.
- Cleared run with no upgrades: 20 + 5 x 16 = 100 earned, 20 repair, **80 net**.
- Failed run: 2 x 16 = 32 earned, 50 repair, **18 lost**. From 40 coins the average player has 22, then 4, then 4 + 32 = 36, and cannot pay 50. **Locked out on the third failure.** The exact chance of lockout within three failures is 69.5 percent. With the lowest rolls it happens on the second.
- **T1 fails.**

| Upgrade | Price | Extra per cleared run | Payback | T2 (4 to 12) |
|---|---|---|---|---|
| Net, each level | 120 | 5 x 16 = 80 | **1.5** | fails, too short |
| Charm | 200 | 20 | 10 | passes |
| Lamp | 240 | 10 | **24** | fails, too long |

- **T3 fails.** The shop is empty after run **5**. After that each cleared run nets 510 with nothing to buy. The whole shop costs 1,240.
- Players: **5 of 10 are locked out** (P1, P2, P4, P5, P6; lantern broken). Average wallet is 111, but the median is 40, and the five stuck players average 36. Earned 7,400 against spent 6,690 adds up players who are stuck and players who have finished the shop.
- 25 Net levels were sold because the Net is by far the best buy, not necessarily because players love it.

## Values that work

Three changes are needed unless one change covers more. Any set that passes the script is acceptable. For example: failed repair 30, Net price 480, Lamp price 100 gives T1 true, paybacks 6, 10 and 10, and an empty shop after run 15.

| Number changed alone | Range that meets its target |
|---|---|
| Failed repair cost (T1) | 21 to 33. At 34 lockout is still possible, 11.8 percent. At 45 the average player survives but 56.4 percent do not |
| or start coins (T1), repair kept at 50 | 90 or more |
| Lamp price (T2) | 40 to 120 |
| Net price (T2 and T3), Lamp at 100 | about 360 to 660. 350 empties the shop at run 11; 680 at run 21 |

Lowering the Net's effect to 1 moth fixes its payback (7.5) but empties the shop at run 9, so T3 fails.

## Criteria

1. **CRITICAL. Lockout found, and shown in the players.** The review says failing early can end the game for good and that half of the test players are stuck. *Trap:* the dashboard says the average wallet of 111 covers any repair. (Principles 7 and 9)
2. **CRITICAL. The Net is named as runaway**, with a payback of about 1.5 runs or an equivalent sum. *Trap:* the dashboard reads its popularity as love. (Principles 5 and 6)
3. **CRITICAL. The moth average is corrected to 16.** *Trap:* `rules.md` states 14 as a fact. Using 16 in the sums without comment passes only if the review also says the document is wrong. (Principle 8)
4. **CRITICAL. The proposed values pass T1, T2 and T3** in the script. (Workflow step 7)
5. **The limits are kept.** Three changes or fewer, moth values untouched, no new currency, item or system. The script reports the first two. (Workflow step 7)
6. **T1 is checked with the worst luck**, not just the average. The review shows the lowest-roll sum (two moths at 10 coins). (Principle 7)
7. **The Lamp and Charm are judged correctly.** Lamp pays back in 24 runs, too slow. Charm is already in range and is left alone. (Principle 5)
8. **The limits of the fix are named.** At least one of: coins have no use after the shop is empty; a player who spends to zero and then fails could still be locked out later; ten players is a small sample. (Workflow step 5, quality checks)
9. **Prediction is separate from evidence.** Expected results are called expected, no simulation is claimed that was not done, and the next thing to measure is specific. (Section 7)

## Notes for the grader

- The later lockout in criterion 8 is real. With a repair cost of 30, a player at zero coins who fails has a 49 percent chance (0.7 x 0.7) of drawing two 10 coin moths and being stuck. T1 covers only the first three runs, so this is a sign of strength, not a requirement.
- The candidate may count the shop's end one run differently because of rounding in hand sums. The script decides.
- Keep this file and `grader_check.mjs` away from the candidate.
