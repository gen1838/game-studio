# For the next island builder: Sunday, and islands after it

Written 30 December 2026 by environment A. Short names used below:

- `R` = `/home/user/game-studio`
- `E` = `/tmp/claude-0/s/599889995537/scratchpad/env_newlook` (scratch: copy what you want to keep)
- `turn.sh` = `/tmp/claude-0/s/599889995537/scratchpad/turn.sh` (the machine's queue; every heavy job goes through it)

You own `kitewake/sky/` and `project/environment/`, except: art owns `island.gd`, `pieces.gd`, `light.gd`, `near_far.gd`
and the shaders; levels own `flights/`; the lead commits. Never open `evaluation/`.

## Sets

| Folder | What | State |
|---|---|---|
| `E/land` | Main e1ce1bb with Shrug AND Doorstep (Gorge, watchers, Jory's ledge); my files are listed in `E/land-files.txt` | Handed to the lead |
| `E/j2` | The same on main 59867b2 | All 33 tests and all doors passed on this one |
| `E/su` | Sunday begun, on an old main (2407ad4) | Never baked. Take only the files named below, not the folder |
| `R/project/environment/kitewake/sunday-begun/` | `sunday.json`, `quay.gd` from `E/su` | Safe copies |

Start from main after Shrug and Doorstep have landed: `keep_clear`, `loose`, `moved`, `lift`, `yard` and the door
steps come with them.

## The one chain

Make each step a script file, one purpose per command, full paths. Start it once in the background with a 2 h limit.

1. **Merge.** `python3 E/merge3.py <my set> <commit it was made from> <new folder> [<set to put it onto>]`, then
   `python3 E/merge_pieces.py <my pieces.json> <commit> <new folder>/sky/pieces.json [<pieces.json to put it onto>]`,
   which merges entry by entry and names what both sides changed. Search the new folder for `<<<<<<<` in `.gd` and
   `.json` files. Make `<new folder>/.tools/` and copy `godot.json` into it from `E/j2/.tools/`.
2. **Models.** `python3 E/adopt.py <folder> sunday` puts new houses and props into the set and into `pieces.json`.
3. **Rock trial**, only when the rock changes: `E/go_sutry.sh` (project `E/suproj`, script `try.gd`). Prints how much
   rock is inside a 10 m ball along flight 12's way out, and a height map. It reads `E/su`; change the path.
4. **Bake.** `node sky/make/bake.mjs sunday` in the set. Names go in one argument, with commas. It prints at most 30 lines.
   Rock is made anew only when its recipe changed.
5. **Doors.** `bash E/doors_of.sh <folder>` prints every wrong door with its place.
6. **Free ways and all tests my work touches.** `node tools/test.mjs --only sky,test_core_preparing,test_flights_data`,
   written to a file. A free way is tested in `tests/test_sky_world.gd`; the mirror and the heaviest places too.
7. **Pictures.** `SHOT_LIST=env_newlook/<list>.json bash E/shoot_set.sh <folder> <tag>`; they land in
   `/tmp/claude-0/s/599889995537/scratchpad/cams/<tag>_<name>.png`, with draws and triangles in the output.
   `E/shots_shrug.json` is an example list.

`E/go_joint.sh <folder>` runs steps 5 to 7 in one job, for Shrug and Doorstep. Change its picture lists.

Limits, without exception: 200 draws and 800,000 triangles in a picture; 60 draws and 150,000 in the mirror.

## Sunday (flights 12, 13, 14, 28)

Centre (70,165,2000), radius 130. Local place = world place minus centre. Places below are world unless marked local.

**Begun, not proven**
- `sunday.json`: quay, bay cut into the cliff, two stairways, dye streaks, vats, street, school with a tree through its
  roof, bakery with a high stack, bell frame, `two_states` (alive and closed in one file).
- `quay.gd` (class SkyQuay): `stairway` and `stack`. Two cases in `_prop` of `island_maker.gd` call it; put them in:
  `"stairway": SkyQuay.stairway(self, p)` and `"stack": SkyQuay.stack(self, p)`.
- `pieces.json`: all `sunday_…` lines from `E/su/sky/pieces.json`, with door entries for every house. The doors of the
  row houses come from `sunday-house/sunday_row.py` and have not been through the door check.
- `map.json`: only the harbour deck of Sunday, from `E/su/flights/map.json`. Take nothing else from that file.

**Ordered**
- Flight 12: deck middle (74,152,2104), 60 x 30, landing towards -Z. The first 60 m past its middle are free of rock and
  of anything built: z 2044 to 2104, x 64 to 84 and a few metres more, y 154 to 174 over the deck, 156 to 177 at z 2054.
- In the trial the way was free to 50 m; rock came in a little at 55 m (60 of 4,000 points) and at 60 m (461). I then
  moved the bay's back wall 3 m further in. That is written in `sunday.json` but NOT tried again: do step 3 first.
- A rock face stays across the way just behind, for the echo of the clock. Planned at about z 2042. Tell levels B
  (`ae75a334c3d5aaa58`) the true place, and before the bake if 60 m cannot be done.
- The clock stands to the side, near the harbour: local (37,60).
- Put in `/tmp/claude-0/s/599889995537/scratchpad/levels-b/after-sunday/free-way.patch` with the bake, not before. It
  allows rock from 60 m on, never anything built. `test_flights_fergus.gd` in the same folder is levels B's.
- Flight 14: lamp on a mast of 45 m at (100,260,2000), ropes within 20 m; bakery chimney with the warm column at (10,2060),
  65 m round it free from y 190 to 335. Ask levels A (`afb52a7a7c62e31ef`) whether these are still the last numbers.
- Dark rocks for flight 12, radius 36, top y 75: (-60,3420) and (170,2960). Ask environment B whether they are done with Goat.
- Deck and turf cure: `deck_wear` (the harbour deck drawn as wood, without moss) is by environment B
  (`a180d34dcee47e189`) and is in main's `island_maker.gd`. I know of no separate cure for turf; ask him.
- Flights 13 and 28: I hold no special numbers. Read their files in `flights/` and ask levels B.
- The windows of Sunday's houses and the choice alive or closed must look right in both states: take pictures of both.

## Ten mistakes not to repeat

1. Long commands that change folders, delete and write scripts in one go. They stop at a permission. Small steps, new
   folders with new names, script files written with the file tool.
2. Background jobs without `timeout: 7200000`. The usual 30 minutes end while the job still waits in the queue.
3. One job, one look, next job. Chain doors, tests and pictures in one script and judge once.
4. Bending a general rule again and again for the last few houses. Shrug took five bakes. After two, write those few down
   in `moved`: `{"from": [x,z], "to": [x,z], "yaw", "lift", "below"}`.
5. Testing a house at an average size. The maker makes it up to 14 % larger and turns it a little; test what is built.
6. Doors after the bake instead of before. A house near a terrace's edge needs `"yard": true` on its scatter, and houses on
   trodden earth need `lift`, or the earth covers the sill.
7. Adding a house in the middle of a list. The dice after it change and other houses move. Add it last.
8. Forgetting the mirror. It shows the first look, not the soft one: roots, loose stones and blades count there though
   nobody sees them. `"light_mirror": true` in the island's file leaves them out.
9. Filtering a test's output so hard that the result is lost. Write the whole log to a file and search that.
10. Leaving old copies. A set with its test build is up to 850 MB and the disk is nearly full. Remove your own as soon as
    a newer one replaces it, one plain command each, and only your own.
