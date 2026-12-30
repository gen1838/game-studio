# Hand-over of the flights 11, 13, 14, 15, 16, 18, 23 and 27

Written 30 December 2026 on main d797f2d. All figures come from scripted pilots, not people.

Short names: **HO** = `/home/user/game-studio/project/levels`, **S** = `/tmp/claude-0/s/599889995537/scratchpad/levels` (scratch, can vanish).
Environment A bakes Sunday and Doorstep, environment B Goat island, the five rocks and Long Breath.
Older detail: `HO/kitewake.md` section 6. Limits of the designer: `project/kitewake/design/second-turns.md`.

## At a glance

| Flight | Ready | Where | Waits for |
|---|---|---|---|
| 11 Wrong Note | files; five fixed checks pass | `HO/flight-11/` | 60 fights on the PC; no island |
| 13 Nobody Saw | flown on plain sky | main, `flights/unfinished/nobody_saw.json` | Sunday's new bake (A) |
| 14 Lamp at Sunday | flown on plain sky | main, `flights/unfinished/lamp_at_sunday.json` | Sunday's new bake (A); raiders' pale edge at night before qa |
| 15 The Toll | flown | main, `flights/unfinished/the_toll.json` | Goat island and five rocks (B), aim 2 January, evening |
| 16 Kind Regards | flown on Halfloaf's bake | main, `flights/unfinished/kind_regards.json` | Goat island (B) |
| 18 Please Bank Left | accepted by the designer, ready to land in `unfinished/` | `HO/flight-18/` | Goat island and `five_rocks_1`–`5` (B) |
| 23 The Crack | built but for the way through the rock | `HO/flight-23/` | Doorstep's second part and Jory's ledge (A) |
| 27 Worst Pilot's Pace | first version; final run queued | `HO/handover-27/` | the result; then Long Breath's last bake (B), due 2 January |

`sunday.res` and `goat_island.res` already lie in `kitewake/sky/baked/`. Ask A and B whether they are the final bakes before you count a flight on them.

## Commands

From the root, after the files are in place (your own copy of main, never the shared tree):

    node kitewake/tools/test.mjs --only test_flights_data,<test of the flight>

| Flight | Test in `kitewake/tests/` | | Flight | Test |
|---|---|---|---|---|
| 11 | `test_flights_wrong_note` | | 16 | `test_flights_regards` |
| 13 | `test_flights_nobody_saw` | | 18 | `test_flights_bank` |
| 14 | `test_flights_lamp` | | 23 | `test_flights_the_crack` |
| 15 | `test_flights_toll` | | 27 | `test_flights_crossing` |

Heavy runs go to the main PC (decision D72). Here they go through `/tmp/claude-0/s/599889995537/scratchpad/turn.sh`, one at a time.
**Moving up** means: JSON from `flights/unfinished/` to `flights/`, the old one deleted, the path in its test changed, `next` of the flight before it set, and `test_flights_data` run, because only then does it look at the flight.

## 11

- Copy order: `project/npc/flight-11/kitewake/` first, then `HO/flight-11/kitewake/`. Not npc's `left-out.patch`. `facts.gd` is main 8712013 plus the condition `trap`; 27 carries the same three additions, so merge, do not copy one over the other.
- **What the PC series must show** (`node project/levels/flight-11/run.mjs 6 20`, after flight 20's; designer's limits, 20 fights a line, first half, 300 s):
  - Clumsy goes and beginner goes: in each at least 18 fights in which he strikes and 15 s or more pass from that whistle to the player's first opening. No opening counts as more; no strike counts as missed.
  - Clumsy goes: at least 15 reach his half hull, a fall in at most 6.
  - Beginner goes: at least 18 reach his half hull.
  - Clumsy refuses: at least 19 without one such attack.
- `results/series.txt` must be whole and the screen must end with "all ran". The series is NOT_RUN with the new Fergus.
- A miss: change nothing. The series goes to the designer, the choice to the owner through the lead.

## 13 and 14

- 13: careful 137, beginner 139, clumsy 140 s, no falls. Whoever rushes must be caught, 4 of 4 from the start and from each cloud. Clouds must be 220 m wide; 140 is too small to circle in. The patrols' starts at the checkpoints are measured: do not shift them without flying again.
- 14, limits by the designer, five runs a line: beginner's median 65–150 s (he lowered 70 to 65 after the measurement) and all light the lamp; clumsy 4 of 5; two whistles in every run; straight up outside the column never reaches 260 m in 150 s. Both raiders are herons. Never slipping: five runs, write down time and hull, no limit.
- Narrative's lines `a2_f14_190`, `a2_f14_200` and hint 2 are not used. Nobody has told narrative.

## 15, 16 and 18

- B sends the path of the bake. The rocks must nearly fill the outlines I sent (at most 4 m thinner), otherwise the fights must be flown again. All three are flown on it, then moved up.
- 15: careful 97–98, beginner 99–104, clumsy 117–122 s. The wrong side must cost clearly more; it cost 27–36 s.
- 16: 156–256 s, once 387 s. That one long run is unexplained.
- 18, designer's limits, 20 fights a line, 240 s: between the rocks clumsy at least 16, beginner 19, expert 20 won; waits under 10 s; in the open, clumsy and beginner win less often or need 1.5 times as long; the expert may be as fast there if he falls more. Last here: 15 of 15 won between the rocks. `HO/flight-18/JOB.txt` says how to land it. Line 140 must be said in every run.

## 23

- Its files are based on an old main (e6c8ec7). Merge with `git merge-file`, never copy over: `piece.gd`, `facts.gd`, `runner.gd` and `bells.gd` have grown since, and 27 changes the same four.
- Jory's ledge: centre (-300, 122, -320), cloth (-300, 134, -320). A was waiting for a permission.
- Search: 15 of 15 found him in 30–72 s. Always fast or always ringing must not find him in 100 s. Plan: one to two minutes for people.
- The way through the rock with houses is NOT_RUN. With A's lighter rock alone 12 of 12 got through, 8–25 s, clumsy 3–5 knocks. Free space: `HO/crack-gorge/`.

## 27

- Files, patch and shortfalls: `HO/handover-27/NOTES.txt`. Result: `S/f27/RESULT.txt`. No such file means the run has not ended; `S/h27.log` shows the queue. Do not land it unless all lines say PASS.
- What must hold (`test_flights_crossing.gd`; the numbers are mine, the lead set those in `rules/numbers.json`): expert, beginner and clumsy bring all home and wait for the missing at most once (falls are printed, not checked); whoever rushes loses kites and still gets them back; a fall sets the line behind the player again.
- **How the line joins.** The first four stand in line behind the player from the start. The other two groups circle beside the way as ready lines of four: only the first kite waits, the other three follow him. The circle (radius 70, centre 72 m west of the way) runs in the direction of the way where it touches it. The piece `gather` takes a whole group at once, within 100 m of its first kite or 60 m of its place, with 45 s of strong wind.
- **Why, so nobody undoes it.** Twelve single kites from circles left gaps up to about 240 m. All flew the same 38 m/s, so only one gap closed at a time, and the first kite lost took all behind it along. Therefore groups, a hurry that lasts while the kite ahead still hurries, and up to 54 m/s for those behind.
- Missing kites come back on the player's own trail (from 30 m behind, 15 m apart). Elsewhere they sat in front of him or turned him round.
- **Mirror lamps:** the interface agent (ux, a4303e804caa0362c) promised a patch before 1 January, evening. It reads `Game.world.runner.facts`: `roll`, `lit`, `rolled_at` against `seconds`. A full lamp has answered, an empty ring is lost, shown until 3 s after the last answer. Those four names must stay.
- Then: fly again on Long Breath's last bake; put a rock at Vesna's gap; see pictures. The great bell is struck at [1000, 300, 1200].
- For qa: rushing loses everyone. Does a person understand from the lamps and the bells who is missing, and that slowing down helps?

## Open besides

1. npc (a2c4fee8002950873) must read the later changes in `pilots/follower.gd`; they are listed in 27's NOTES.
2. Row 27 is missing in `HO/kitewake.md` section 6.
3. Levels B's field `cuts_words` for flight 21 comes into `_finish` in `runner.gd`. I agreed.
4. Flight 4 must be flown again after Shrug's kiln is built. Flight 8 once took 159 s on the PC (limit 90): the check now prints where he was.
5. Never touch flights 1 and 2 except for faults the lead sends. Commit nothing unless asked. Do not open `evaluation/`.

## Ten mistakes not to repeat

1. **A script without the execute bit.** Its turn came, nothing ran, hours were lost. `chmod +x`, then `bash -n`.
2. **A script that waited with `pgrep` for a name in its own command line.** It held the turn for 77 minutes.
3. **Limits judged on five fights.** Fights are chaotic; near the limit, five pass by chance. Twenty a line, one process each.
4. **The median alone.** In 11 it hid that few pay a lot and most nothing. Fix limits before the series, and look at all values.
5. **Guessing causes.** Twice wrong in 27. A trace every 2 s (`KITEWAKE_TRACE`) showed it at once. Trace first.
6. **Trusting the data test on unfinished flights.** It does not read `unfinished/`. Run it on the moved-up copy.
7. **Editing on an old main.** Shared files had grown meanwhile. Compare with HEAD before editing and before handing over.
8. **A needed line behind a rare event.** Line 140 in 18 was often never said. Give it a cue everyone meets, and test that it is said.
9. **Clearing up too early or too much.** I deleted a merge folder before copying from it. In `.tools`, keep `godot.json`.
10. **A place that sends the player back.** A target behind him turned him round and broke the line in 27. Targets lie ahead, checkpoints never face rock, and kites in sight are never moved.

**Lamps (from ux, 30 December):** `project/kitewake/ui/handover-lamps/` (patch, notes, picture); 34 of 34 tests on e1ce1bb. Land them together with 27 and fly 27 once with them.
