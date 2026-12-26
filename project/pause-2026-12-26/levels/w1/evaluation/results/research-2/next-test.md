# Next test: the slower opening, repaired

**Question.** Do more new players solve level 3 when the opening teaches planning slowly?

**Versions.**
- A: the current opening, unchanged.
- B: the new opening without step 6, "Allow reminders".

Neither version has a Skip button or asks about reminders. Everything else stays identical and frozen.

**Who.** The first 800 people to open the game for the first time after the start date. Flip a fair coin for each at first launch. They keep that opening.

**Main measure.** Players who solve level 3 within seven days, divided by everyone given that opening.

**Events.** Keep `given_opening`, `step_done` and `level_start`. Add `level_solved`, sent only when a level is solved. Use a random player ID and no personal details.

**Before starting.** Petra agrees this page. Play each version once to level 3 and check that every event arrives once.

**Size.** About 400 a group can detect a rise from 45% to 55%. Smaller gains may be missed. At December's pace, joining takes four weeks, plus seven days.

**Reading it.** Look once, after the last player's seventh day. If either group is outside 353 to 447, find the fault before reading results. Work out B minus A with its 95% range.

- All above zero: switch to B.
- Includes zero: keep A, no clear gain.
- All below zero: keep A and drop this slow opening.

Also report how many players each step loses.
