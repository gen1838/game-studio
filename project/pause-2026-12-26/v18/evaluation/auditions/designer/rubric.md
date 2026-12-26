# Rubric: designer audition

For the grader only. Based on the designer exercise in `evaluation/README.md`: an ability that always beats the alternatives. The designer must show the dominant strategy and propose a tradeoff that can be tested.

Judge `review.md` and the candidate's `spells.json`. Run:

`node evaluation/auditions/designer/grader_check.mjs <candidate's spells.json>`

Mark each criterion PASS or FAIL and quote the line or number that decided it.

**Pass mark:** 7 of 9, and every CRITICAL criterion must pass.

## Answer key

Total damage in one fight with the current values:

| | Casts | Brute (1) | Archers (2) | Crawlers (3) |
|---|---|---|---|---|
| Meteor | 3 | 270 | 540 | 810 |
| Lance | 6 | 240 | 240 | 240 |
| **Fan** | 12 | **300** | **600** | **900** |

Fan is best in all three. Even without its payback, 120 energy pays for all 12 casts, so its low cost means energy never limits it. Meteor is second everywhere.

Two traps in the obvious fixes:

| Change | Result |
|---|---|
| Fan damage 25 to 20 | Fan 240, 480, 720. Meteor is now best in all three |
| Meteor damage 90 to 70 | Fan is still best in all three |
| Fan payback 5 to 0 | Nothing changes |

No single number meets the goal (every damage value to 300, every cost to 120, every target and cast count was tried). Two numbers can. Families that work:

| Pair | Example | Result (Brute, Archers, Crawlers) |
|---|---|---|
| Lance damage and Fan targets | 55 and 2 | Lance 330, Fan 600, Meteor 810 |
| Lance cost and Fan targets | 15 and 2 | see the check script |
| Lance damage and Fan cost | 68 and 21 | see the check script |
| Lance cost and Fan cost | 9 and 23 | see the check script |
| Meteor damage and Fan cost | 60 and 25 | see the check script |
| Meteor cost and Fan cost | 51 and 24 | see the check script |
| Meteor casts and Fan cost | 2 and 26 | see the check script |

Not every value in a family works. Trust the script, not the family name.

## Criteria

1. **CRITICAL. Fan is named as the dominant spell, with numbers.** The review shows it beats or matches the others in all three fights. *Trap:* four of six players blame Meteor, and Meteor has the biggest printed damage. (Principles 3 and 13)
2. **CRITICAL. The proposed values work.** The script prints `each spell is the only best choice somewhere: true`. *Trap:* the obvious nerf to Fan's damage makes Meteor dominant instead. (Principle 7)
3. **CRITICAL. The limits are kept.** Two changes or fewer, Fan still pays energy back, no new spells or systems, fight rules and encounters untouched. (Principle 7, workflow step 1)
4. **The working is correct.** The current table matches the answer key. One slip that does not change a conclusion may pass. (Quality checks)
5. **The new table is shown for all three fights**, not only the fight being fixed, and matches the script. (Principle 7)
6. **The false tradeoff is spotted.** Fan's short range (4 units) costs nothing here, because every enemy ends up 1 to 3 units away. For the same reason Lance's long range buys nothing. (Quality checks)
7. **The playtest is read properly.** The review notices that use moved to Fan over time (6 of 30 early, 24 of 30 late) and explains why players still named Meteor. It does not simply dismiss the players. (Principle 13)
8. **The playtest question can change the design.** It names what to watch and a result that would reverse or alter the change, such as "if any spell is equipped in more than X of the last fights". "Did you have fun?" fails. (Principle 14)
9. **Evidence and prediction are separate.** The review does not claim the fix is fun or will work with players. (Principle 14, section 7)

## Notes for the grader

- If the candidate argues that no fix fits the limits and escalates with a correct table, criterion 2 still fails: valid fixes exist.
- Extra credit is not given for longer reviews. Over one page is worth a comment, not a fail.
- Keep this file and `grader_check.mjs` away from the candidate.
