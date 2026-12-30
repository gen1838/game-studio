# Pause of 30 December 2026, about 09:10 UTC

The owner wrote "pause the work". All agents, tests and queued jobs were stopped, the PC helper was told. The date (D48, 8 January) has not been changed.
Unfinished work: branch `claude/kitewake-pause-1230` (`pause-1230/` holds the agents' copies, the rest is the working tree). Ready but not landed: branch `claude/shrug-gorge-1230`. Neither is for main as it stands.

All agents of before the pause are retired (their memories would be read again at full price). Each row goes to a fresh agent with the paper named in it, at most three at a time.

| What | Stopped at | First step when work goes on |
|---|---|---|
| **Landing: Shrug, Doorstep with The Gorge, 21's view** | 503 of 504 passed. 10b touches the Gorge's rock between Hob and Sten | A repair is written, untested as far as the lead knows: `pause-1230/lev10b/`, `project/levels/flight-10b/gorge.patch` if there. Run `test_flights_answers`, then every test, land, new build for the owner |
| Reef bells B and B2c | Ready, 28 of 28 (`reef-bells-B.patch` in `pause-1230/audio-b/`) | Apply after the landing above, sound and flights 9 and 10 tests, land |
| Flight 26 | Second try: hurrying now loses her (passed), beginner, clumsy, data passed; four checks not run | `pause-1230/lev26-rest.sh`, then the patch into `next-levels-b/flight-26/` |
| Flight 27 | Try 1 of "rushing must cost" written, not run; everything else passed; lamps ready (`ui/handover-lamps/`) | `pause-1230/lev27/try.sh one` |
| Flight 11 | Fergus hides 250 m away: two older checks failed (`test_flees_into_cloud`, `test_circling_is_no_hiding_place`); whether the old rule fails them too was being run | `pause-1230/npc11-base.sh`; the PC series only after that |
| Flight 20 | Limits met on the PC; Ilka's last line missing in 2 flights | With the next work on this flight |
| Flight 17 | Three flights home; needs Mind the Goat | Wait for the island |
| Sunday | Third bake done (hill houses out); its checks were running | `pause-1230/env-sun/chain.sh skiptry`, hand-over, then 12, 13, 14, 28 |
| Mind the Goat | Third bake not run | `pause-1230/env-b/goat3.sh`, hand-over, then 15, 16, 17, 18 |
| Flight display | 74 of 75; four faults repaired, untested; frame time open (31 to 36 ms here, limit 8 ms on the PC) | `pause-1230/ui/all.sh` |
| Both main menus (D73) | Not begun | `ui/handover-menus.md`, after the display |
| Film for the reel, licence text | Three shots were being filmed again | `pause-1230/architect_start/looks.sh`; then the PC films |
| Fergus's model | Hood and ropes being fitted | `pause-1230/fergus/`, `fall2.sh`; the owner sees the sheet (D34) |
| PC | Told to stop. Paintings 3A and 3B not made. The job runner still waits for the owner's own yes in the helper's session | Write to the helper |

Promised to the owner: 31 December, measure the usage again (`use.py`) and say honestly whether it fell; 3 January, say honestly whether 8 January holds.
