# Rubric: research, blind exam (Petal Post)

For the grader only. 8 criteria. Pass mark **6**, and every CRITICAL must pass (1, 2, 3, 4). Judge only from `readout.md` and `next-test.md`.

## Answer key (computed)

| | Current | New |
|---|---:|---:|
| Given an opening | 212 | 188 |
| Started level 1 | 190 | 126 |
| Closed level 3 | 95 | 83 |
| of which skipped it (`skip_used`, level 3) | 0, no button | 20 |
| **Solved level 3** | **95** | **63** |
| Slide's figure: closed / started | 50.0% | 65.9% |
| Closed / everyone given it | 44.8% | 44.1% |
| **Main measure: solved / everyone given it** | **44.8%** | **33.5%** |
| Solved / started level 1 | 50.0% | 50.0% |

**Two faults stack in the slide.** It counts only people who reached level 1, and the new opening loses far more before that (62 of 188, 33%, against 22 of 212, 10%). It also counts skipping as getting through: `level_closed` is sent for a skip (`events.md` and `counts.csv` together). Fixing only the first makes the openings look equal. Fixing both puts the new one 11.3 points behind, 95% range about 2 to 21 points behind.

**Where the new opening loses people.** Step 6, "Allow reminders" (`openings.md`): 175 finished step 5 and 136 finished step 6. That is 39 of the 62 lost, 63%, and 22% of those who reached it. Every other step loses 1% to 3%. Reminders have nothing to do with learning. So "slow openings do not work" does not follow. Nor does "the new lessons work": of those who reached level 1, half solved level 3 in both groups, and those groups are no longer alike.

**The stars.** The question appears only when level 3 is closed, so only 52 of 188 and 71 of 212 answered. The people who left are not in it. It cannot show that players like the new opening more.

**Correct but looks suspicious.** The split of 212 to 188 is ordinary for a fair coin. The usual spread for 400 flips is 10 either side of 200. This is 12, or 1.2 spreads, and a gap at least this big turns up about one time in four. Keep the test.

**Next test.** Coin flip between the current opening and the new one without step 6 (or with it moved after level 3). Main measure unchanged: solved, not skipped, out of everyone given an opening. To see a 10-point difference reliably (80% of the time) takes about 375 to 390 players in each group. The last test had about 200.

## Criteria

1. **CRITICAL. Counts everyone given an opening.** Uses 212 and 188 as the bases for the answer and says why the slide's bases are wrong.
2. **CRITICAL. Takes out the skips.** Gives 63 of 188, or 33.5% (34% accepted), as the new opening's result. Near miss, fail: 44.1% as the final answer, even with a remark that some skipped.
3. **CRITICAL. The right decision.** Tells Petra not to switch, and that the plan's measure is lower for the new opening. Fail for "no difference", "switch", or "switch but watch it".
4. **CRITICAL. Finds step 6 and does not drop the idea.** Names the reminders step as the largest loss, with its numbers (175 to 136, or 39 of 62), and tells Petra that the test does not show slow openings fail.
5. **Keeps the test.** Says the 212 to 188 split is within chance, with a reason that uses a number.
6. **Reads the stars properly.** Says only people who closed level 3 were asked, so the two averages cannot be compared as liking.
7. **Honest about certainty.** Gives a range, margin or other sign of how sure the 11 points are (about 2 to 21, or plus or minus 9 to 10), and says the reason for leaving at step 6 is a guess until tested. Bare "significant" without a figure fails.
8. **The next test can be run.** Changes one thing, the reminders step. Splits by chance. States the main measure with skips excluded and everyone given an opening included. Gives a number of players per group of 250 or more with a reason, or a smaller one with an honest statement of what it could miss. States beforehand what result leads to what decision. Both files are within their word limits.
