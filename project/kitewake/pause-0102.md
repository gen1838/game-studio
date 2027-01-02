# Pause of 2 January 2027, 11:36 UTC

The owner wrote "pause the work". Everything was stopped. Takes the place of `pause-0101.md`. No helper on the PC (D74).

In main (593130e and later): 30 of 31 flights (all but 18), all islands, Sunday's new cliff and lamp, Jory's camp, flight 17's clouds, Fergus, lamps on the mirror. Checked: 543 of 548; the other 5 came from one outdated class list in the test tool and passed after it was renewed.

| What | Stopped at | First step |
|---|---|---|
| Painted flight display | Joined on main: branch `claude/display-0102`, patch `ui/handover-display/`. 83 chosen tests passed. Big test was stopped early, no failure until then, so it proves nothing | `full.sh "ui,tests"` in the clean copy, then land |
| Version for the owner | Nothing built since 1 January | After the display: build for Windows, zip, send |
| Flight 18 | Second and last idea (`comes_to_see` 14 -> 22 s): between the rocks 18, 20, 20 of 20 won, no falls: met. But who only waits wins 14 and 11 of 20 (clumsy, beginner), which breaks "under 10". `land-18/series-0102.txt`, `draft.patch`, branch `claude/flight18-0102`. The designer had not judged it yet | A designer judges: what a waiting player must lose, without touching the rocks again |
| Main menu A | First version built (`ui/handover-menu-a/`, 92 tests passed), falls short of the painting. D76: improve the scene. The environment artist had only just begun: branch `claude/menu-a-0102` | Same brief again: light, clouds, island, Tam, kite, in this order; rendered in advance, so no limits for triangles |
| Main menu B | Not begun. What it needs: `handover-menu-a/NOTES.txt` | After A |

WATCH OUT
- `tools/lib.mjs` (exportStage) renews the list of class names only when there is none. After a file with a new `class_name` the test and the RELEASE build go wrong. Until somebody mends the tool: delete `.tools/stage` and `.tools/own` before the big test and before every build.
- `tests/flights_pilots.gd` switches the sky off: pictures taken through it show clear weather inside clouds. `test_flights_pictures.gd` still needs `Game.world.sky.set_process(true)` every tick.

Also open: Fergus on the rope in 12 (268 triangles too many, a crate shows), four characters, Tam's torn wing, film for the reel, 27's twelve more visible, "Whistle!" W touches the edge, leaves through the white in 17, Sunday's cleft (1 of 12 aims loses 40 s).

3 January: a firm answer to the owner about 8 January (told on 1 January: probably not).
