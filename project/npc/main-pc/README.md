# Number-only trials for the main PC (npc, 29 December)

No window, no sound, no pictures. Tried on the cloud computer from a clean copy of commit 7006792: it runs.

1. A checkout of its own at commit 7006792 or later, never the one somebody works in: `git worktree add ../kitewake-npc origin/<the branch>`.
2. Copy the usual checkout's `kitewake/.tools/godot.json` into the new `kitewake/.tools/`, else the first run fetches Godot.
3. Copy this folder's `kitewake/` over the new checkout's `kitewake/`. It brings four files of levels that are not saved yet.
4. From the root of the new checkout, one after the other:

       node project/npc/main-pc/run.mjs bank 6
       node project/npc/main-pc/run.mjs twelve 5
       node kitewake/tools/test.mjs --only test_pilots

   6 is the number of fights at once: as many as the computer has free cores. `bank` is 300 fights, one process each.
5. Send back `project/npc/main-pc/results/` whole, and the printed end of the third line. Nothing is to be saved in git there.

Every run must end with "all ran". A line that begins with BROKEN counts as not run.

## What counts as passed

Flight 18, 20 fights a line, `TABLE` lines, limits of the designer:

| Lines | Passed |
|---|---|
| rocks clumsy, beginner, expert | at least 16, 19, 20 won |
| waits beginner, expert | under 10 won, and the median of winners at least 1.5 times that of rocks |
| open clumsy, beginner | fewer won than rocks, or 1.5 times as long |
| open expert | may be as fast as rocks, if he falls more often |
| both, slips | no limit: npc reads them |

Twelve followers, `TWELVE` lines: npc reads them. Expected: 12 with you at the end, except in the tight turn, and under 8 ms from tick to tick.

The third line: no FAIL.
