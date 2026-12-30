# Hand-over to the next "levels B"

Written 30 December 2026, 07:50 UTC, by levels B. Main was d58dcbb. Everything kept is in `project/levels/next-levels-b/` (called K below).
S = `/tmp/claude-0/s/599889995537/scratchpad`, L = `S/levels-b`: may vanish.

## State of the flights

| Flight | State |
|---|---|
| 19, 20, 21, 25 | in main. 19: K/flight-19-second-sack.patch (test only) was handed over; check that it is in |
| 21, closing view | built; waits for its last test, its pictures and the designer's yes |
| 26 As Agreed | built, unfinished; last series running |
| 17 Soup | parked as unfinished; two pictures owed; its island comes on 2 January |
| 12, 28 | built; wait for Sunday (28 also for Shrug), due 2 January |
| 22 | to be flown again on the baked Ladle |
| 27 | not ours any more: levels A |

Three jobs run detached and write `L/RESULT-21.txt`, `RESULT-26.txt`, `RESULT-17.txt`. "Waiting" or "running" in the first line means: not finished. If they are gone, run the commands below again.

## 21, closing view

- Patch: K/flight-21-view/view.patch, against main. The designer's order: view-21.txt beside it, changed by him on 30 December: no way down from above.
- As built: the bell hangs on a rope from the tower's own rail (underside y 162.9), still for 1 s outside the arch, rolls in for 1.6 s, rests. 4.5 s, up to 6 s if a2_f21_200 is still being spoken (a must line).
- **Not yet tested or seen:** the rope, the new way of the bell and the wait for the line. An earlier version passed its tests (alone, after a fall, stick held, button held, skipped).
- To do: read RESULT-21, look at the pictures at 0.5, 1.8, 3 and 4 s, send the first three to the designer. His only condition: **does the bell visibly hang from something in all three?** If yes, it goes in. If it needs new parts, tell him instead of building them.
- Already accepted by him: camera, place, tower, Barnaby at 41 px in the last half second.
- runner.gd (owner levels A) gets one line: "cuts_words". Levels A was told on 30 December and asked to write only if they object.
- For the QA notes: not run with "less motion".

## 26, As Agreed

- Patch against main: K/flight-26/flight-26.patch. It goes to `flights/unfinished/`. If 21's view goes in first, piece.gd may conflict: keep both lines.
- Third series, before the last repair: 15 of 15 home, 209 to 886 s; search found 10 of 10; falls go on in the right step. Rows: flown-before-search-repair.txt.
- Last repair, being tested: one beginner searched 696 s, because he and Maud circled opposite each other, about 100 m apart, and only 75 m counted as found. FOUND_MOST is now 150 m, and her being higher no longer counts. Look for: no search over about 100 s, and quick finds as before (about 25 s from the checkpoint).
- One clumsy player needed 200 s because he flew straight away from her. The arrow helps people after 45 s; the simulated player ignores it.
- **Question for the designer, not yet asked:** the player who rushes home without weaving still arrives with Maud (38 s from the search on). test_agreed_hurry therefore fails. The lead: do not tune again, let him decide whether the hint changes. Tell him about the 150 m in the same message.
- White inside the cloud is visible in the pictures now (it was the picture tool, repaired in the patch).
- Then: hand over as unfinished, with a PC folder.

## 17, Soup

- Patch against main: K/flight-17/flight-17.patch. It includes lamp_wait in pilots/patrol.gd, which is npc's file. Why it was parked: notes-parked.txt.
- Owed: two pictures. (1) the beam of Vesna's mirror at a cloud's edge, (2) the end, her lamp going down onto Mind the Goat. Choose them from RESULT-17. If neither shows it, look in the rows for the right seconds.
- The lamp comes down on Goat's harbour deck [-480, 167, 2900], 9 m west of its middle line. Environment B has the free space I asked for.
- soup.json still has Goat's old form. Take the new one from main (the_toll.json, kind_regards.json: third hill, Runa's deck at [-600, 200, 3031]), then fly again on the bake.
- With the bake: `"changes": {"goat_island": {"state": "closed"}}`.
- Hand in as unfinished with questions for QA. The second turn (the rock) does not work: waiting nearly anywhere beats it. The designer has two ways on, in notes-parked.txt.

## 12 and 28, after Sunday's bake

- K/flight-12-after-sunday/: free-way.patch (exemption in test_sky_world.gd) and test_flights_fergus.gd (with test_into_the_cliff).
- The exemption, the lead's words: both_of_us, sunday.harbour, far side only, from 60 m on, rock only. He refused 30 m. Environment A was asked to set the cliff back; I had no answer.
- Overshoot test: full speed past the deck, one fall, at most 30 s lost, begins again at the last checkpoint. If worse, tell the designer.
- Move the bell place "cliff" in both_of_us.json to the baked cliff, then fly 12 and 28 again. For 28 also "changes_if" for Sunday. Details: K/fly-again.md.

## PC series for 20 and 21

- 20: nine commands, K/pc-jobs/flight-20.txt. Each player type is split into three (7 + 7 + 6). Add up "without a lost wave" from the METAL rows of the three parts.
  A single part can say FAIL, or lose its METAL row at the 300 s limit: then count the FLOWN rows with "ended true", "waves lost 0" and "falls 0".
- 21: six commands, five flights each, K/pc-jobs/flight-21.txt. Home at least 5 of 5, clumsy 4 of 5.

## Who set which limit

| Limit | By |
|---|---|
| 20: of 20 flights without a lost wave: expert 19, beginner 14, clumsy 8; whole flight at most 9 minutes; start 60 m behind, 15 left, 5 above | designer |
| 21 view: bell at least 80 px, Barnaby at least 45 px for 2 s, 4 to 5 s, never over 6 | designer |
| 21: 5 of 5 home, clumsy 4 of 5 | in the test; I do not remember who set it |
| 19: 5 of 5 home, clumsy 4 of 5 | designer |
| 12: 60 m and rock only; 30 s after an overshoot | lead |
| 17: beginner caught at most 3 times, clumsy home 4 of 5 | designer |
| 26: 900 s for a whole flight, 150 m found distance | me |

Never loosen one yourself: take the figures to whoever set it.

## Commands

- A test: `S/turn.sh node <copy>/kitewake/tools/test.mjs --only test_x.gd:test_y`. Five each: KITEWAKE_LONG=1; for 20 and 26 KITEWAKE_MANY=5. Rows: KITEWAKE_FLOWN=<file>. 300 s limit for each process.
- Detached, with a result file: `setsid nohup S/turn.sh bash L/check-five/result.sh 21 &` (26, 17). Copies of all scripts: K/scripts/.
- Pictures: see K/scripts/v21.sh.
- Working copies: L/h20 (20, 21, view, 19's repair), L/workm (26), L/h17 (17). None is on d58dcbb; start new ones from main with the patches.

## Ten mistakes not to repeat

1. I read "FAIL … arriving alone is not enough" as a pass. The text after FAIL names what should have been true.
2. I took pictures of an old build: the test tool had refused to start and the picture step ran all the same. Check the build first.
3. I started long runs without checking that a change parses. Run one short test before a series.
4. I waited hours for jobs that had never begun. Empty output after 20 minutes: look why.
5. The disk ran full (1.5 GB must be free). Delete .tools in old copies.
6. I named fields in a flight's file "from" and "bell", which already mean something else. Run test_flights_data after each new field.
7. I explained faults before reading the trace (26: first height, in truth the circling).
8. I blamed flights for what the simulated player did (19 twice). Check what he can see and what he wants.
9. I measured times over a fall: the clock goes back. Use the steps' own times.
10. I changed files in a copy while its run was waiting or going. Then nobody knows what was tested.

## Added by the lead, 30 December: Sunday's cliff

The echo cliff behind `sunday.harbour` is allowed for the deck in every flight that shows the island: only rock, only from 60 m past the deck's middle on.
To be flown after Sunday's bake, in each flight that lands there (12, 13, 14, 28): a player who overshoots the deck and leaves it straight on must be able to turn away before the cliff. If somebody crashes there, the cliff moves back; the exemption is not widened.

## Added by the lead, 30 December: flight 20

- Series on the main PC (d58dcbb, `pc-results/20` and `20b`): expert 20 of 20, beginner 20, clumsy 18 without a lost wave; limits 19, 14, 8: met.
- To repair with the next work on this flight: in one beginner and one clumsy flight Ilka's last line `a2_f20_210` was not said. It waits for "Ilka has landed"; the step also ends after 150 s, so presumably she had not landed by then. Find out why she sometimes does not land; do not just lengthen the time.
