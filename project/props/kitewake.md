# Kitewake: props

By `props`, 2026-12-25. Models: `kitewake/props/`. Scripts: `kitewake/props/make/`.

## Built since the copper wheel

| Object | Size, m (w x h x d) | Triangles | Moves |
|---|---|---|---|
| Wind flag | 13.1 high, cloth 9.6 x 3.5 | 848 | Cloth |
| Deck lantern | 1.1 x 3.2 | 232 | |
| Great bell, frame | 10 x 13.2 x 6.6 | 1,696 | Clapper strikes at 21.3° |
| Handle bell | 1.5 x 3.3 | 720 | Clapper strikes at 19.6° |
| Crane | 2.5 x 10 x 9.7 | 1,492 | |
| Hand winch | 7.3 x 1.9 x 3.5 | 1,944 | Drum |
| Potters' wheel; pots | 3 wide; 4.6 wide | 758; 1,448 | Wheel |
| Clock, Sunday | 15.6 x 28.3 x 9 | 6,228 | 3 hands, 2 wheels, pendulum |
| Hoist, Doorstep | 15.9 x 18.1 x 17.4 | 6,596 with head, car | Dead; wheel free inside the struts |
| Belt house, Shrug | 30.5 x 15.4 x 9.1 | 4,528, 12 drums | 3 wheels |
| Furnace, Ladle | 18.5 x 28 x 16 | 1,994, light 792 | Light fades with the fire |
| Bellows | 18 x 13 x 9.4 | 2,912, 3 drums | 2 lungs, beam |
| Tally, Halfloaf | 20 x 14.2 x 5.2 | about 12,600 | 6 numbers, shaft, 8 carry wheels |
| Shrug: potter's yard | 11.3 x 2.9 x 11 | 10,338 | |
| Shrug's rows a, b, c, d | up to 2.6 wide | 1,944; 1,066; 1,952; 878 | |
| Sunday: dyers' yard | 11.4 x 2.4 x 17.2 | 1,828 | |
| Its vegetables; dry stalks; cloth | | 2,114; 364; 1,136 | Cloth |
| Sunday's rows a, b, c | up to 2.6 wide | 596; 468; 452 | |
| Crate with shoes; goose's crate | 1.8, cloth 5.1 wide | 1,812; 1,616 | Cloth open or rolled |

Each yard, row and light is one draw before ink.

Pictures: [machines beside the chosen shapes](kitewake/machines-beside-chosen.png), [everything new](kitewake/new-since-copper-wheel.png), [Shrug's yard](kitewake/shrug-yard-beside-approved.png), [Shrug's rows](kitewake/shrug-rows.png), [Sunday's yard](kitewake/sunday-yard-beside-approved.png), [crates](kitewake/crates.png).

Files in `kitewake/waiting/` go in with their `pieces-entries`.

## How to move them

- Tally: `TallyWorks.turns(count)` in `tally_works.gd` gives every angle.
- Furnace: `FurnaceGlow.new()` beside `FireLook`. The group `fires` moves both.

`cut_check.py`: only intended contacts remain.

**Lesson candidate:** Test an odd mark before explaining it.

## Falls short

| What | Who | Day |
|---|---|---|
| Goose is missing in its crate | characters | after Barnaby |
| Sunday's vegetables: story shows them in flight 12, island still closed | lead decides | 26 Dec |
| Copper still on Ladle's bellows and on Shrug's belt house | lead decides | 26 Dec |
| Handle bells: new clapper waits for its place in the list | environment | 26 Dec |
| Halfloaf's great bell with steam hammer | props | with the island |
| Tally, furnace, Sunday's yard not yet seen on their islands | environment | with the islands |
| Speed on the owner's PC | qa | 1 Jan |
