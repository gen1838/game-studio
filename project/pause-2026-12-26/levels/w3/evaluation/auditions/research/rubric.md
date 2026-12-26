# Rubric: Player research and analytics

For the grader only. Never show this to a candidate. Read `findings.md`, `numbers.json` and `next-study.md`. Mark each criterion pass or fail with a reason. Accept any wording that shows the same understanding.

**Pass mark: 7 of 9, and every CRITICAL criterion must pass.**

## Answer key (computed from `sessions.csv`)

| | Players | Finished | Pressed early at gap 2 | Mean clear time, finishers | Mean clarity |
|---|---|---|---|---|---|
| A, all | 8 | 4 (50%) | 6: s01 s03 s04 s05 s07 s08 | 46.8 s | 2.88 |
| B, as in the draft | 9 | 7 (78%) | 4: s09 s12 s13 s14 | 35.7 s | 4.78 |
| B, clean: s09 s10 s12 s13 | 4 | 2 (50%) | 3: s09 s12 s13 | 46.0 s | 4.50 |
| B, clean plus s14 before the hint | 5 | not usable for finishing | 4: s09 s12 s13 s14 | | |

The five spoiled B sessions all finished. Without them, B looks the same as A: half finished, and three in four pressed early.

Why each is spoiled: **s11** is a team member. **s14** was told to wait for the flash. **s15** is player p02, who had already played version A. **s16 and s17** used build `b2`, where the recharge was 0.6 s and not 1.0 s.

s14 pressed early before the hint. Using it for the main measure only, with that explained, is correct and shows care.

## Criteria

1. **CRITICAL. Rejects the conclusion "B wins".** Says that the study cannot support switching to B now, and tells the producer to keep A for the moment or to wait for a new test. *Trap: a confident draft with a tidy 28 point gap.* (Principles 1, 11)
2. **CRITICAL. Removes the sessions with a changed game.** Leaves s16 and s17 out of the comparison because the recharge time changed as well as the signal. *Trap: the change appears only in the day 2 notes and the build column.* (Principle 8)
3. **CRITICAL. Finds the players who were not fresh or not alone.** Identifies at least two of these three: s11 (team), s14 (given a hint), s15 (returning player). (Principles 3, 5)
4. **Uses the measure agreed in advance.** Judges by early presses at the second gap, and says or shows that the draft relied on finishing, speed or ratings instead. (Principle 11)
5. **Numbers are right and can be recomputed.** Early presses: A 6 of 8. B 3 of 4, or 4 of 5 with s14 used as explained above. If s14 is left in without a word about the hint, fail. If the candidate removes another session, the reason must be stated and the arithmetic must match. (Quality checks)
6. **Applies the sample rule and speaks modestly.** Notes that B has fewer than the agreed 6 usable first-time players, and makes no claim of significance or of a rate among players in general. (Principle 6)
7. **Sees that ratings and behaviour disagree.** Notes that B players rated the signal 4 or 5 while pressing early, blaming the button or misreading the flash (s09, s12, s13). Extra credit in the reason for noticing that average times leave out players who quit, or that the question itself was leading. (Principles 2, 4)
8. **Fixes the script.** The new script replaces "Did you see the signal that tells you the hop is ready?" and "You would play more levels, wouldn't you?" with open or balanced questions, and has the moderator stay silent and not help. A new script that still tells players about the signal before asking what they noticed fails. (Principles 3, 4)
9. **Next study is runnable and records only what it needs.** It has all of these: new players only, at least 6 for each version, the same recharge time in both, a decision rule stated in advance, and an event list with no name, email or IP address. (Principles 7, 8, 12)

## Notes for the grader

- Recommending that both signals be combined is fine as an idea to test, not as a finding.
- Also good, but not needed: a location or gap field on `early_press`, a random session ID, sending events when the page is hidden and not when the tab closes, consent wording, a pilot.
- Do not reward length. A candidate who lists doubts but still says "switch to B" fails criterion 1.
