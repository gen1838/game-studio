# Kitewake: props

By `props`, 2026-12-26. Models: `kitewake/props/`. Scripts: `kitewake/props/make/`.

## Built since the copper wheel

| Object | Size, m (w x h x d) | Triangles | Moves |
|---|---|---|---|
| Wind flag; handle bell | 13.1; 3.3 high | 848; 720 | Cloth; clapper |
| Crane; hand winch | 10 high; 7.3 wide | 1,492; 1,944 | Drum |
| Potters' wheel; pots | 3 wide; 4.6 wide | 758; 1,448 | Wheel |
| Clock, Sunday | 15.6 x 28.3 x 9 | 6,384 | 3 hands, 2 wheels, pendulum |
| Hoist, Doorstep | 15.9 x 18.1 x 17.4 | 6,632 with head, car | Dead |
| Belt house, Shrug | 30.5 x 15.4 x 9.1 | 7,024, 12 clay drums | 3 wheels |
| Furnace, Ladle | 18.5 x 28 x 16 | 1,994, light 792 | Light |
| Bellows | 18 x 13 x 9.4 | 3,222, 3 clay drums | 2 lungs, beam |
| Tally, Halfloaf | 20 x 14.2 x 5.2 | about 12,600 | 6 numbers, shaft, 8 carry wheels |
| Shrug's yard; four rows | 11.3 x 2.9 x 11 | 10,338; 878–1,952 | |
| Sunday's yard; three rows | 11.4 x 2.4 x 17.2 | 1,828; 452–596 | |
| Its vegetables; dry stalks; cloth | | 2,114; 364; 1,136 | Cloth |
| Great bell; hammer with boiler | 5.4 x 5.8; 5.3 x 3.2 | 1,830; 4,132 | Hammer, rod, 2 wheels, runner |
| Ladle's yard; ingots and scrap; three rows | 13.5 x 2.4 x 11.7 | 2,150; 1,948; 550–1,098 | None |
| Mind the Goat's yard; bridge; three rows | 3.9 x 3.9 x 5.7 | 10,006; 1,772; 764–2,018 | None |
| Halfloaf's yard; crane; three rows | 8.8 x 2.2 x 8.1; 3.8 x 4.2 x 2.6 | 10,356; 4,682; 578–2,644 | None |
| Long Breath's yard; sledge; three rows | 8.9 x 1.4 x 7.9; 1.9 x 0.8 x 0.9 | 7,944; 768; 1,032–2,648 | None |
| Bell tower's things | 14.9 x 1.5 x 7.3 | 2,654 | None |
| Crate with shoes; white goose's crate | 1.3, cloth 3.4 wide | 1,812; about 1,900 | Cloth; goose, 3 poses |

Pictures: `kitewake/`: [great bell](kitewake/great-bell.png), [Ladle](kitewake/ladle-yard.png), [Goat](kitewake/goat-yard.png), [Halfloaf](kitewake/halfloaf-things.png), [Long Breath](kitewake/longbreath-things.png), [crates](kitewake/crates.png).

`kitewake/waiting/` goes in with its `pieces-entries`.

## How to move them

- Tally: `TallyWorks.turns(count)` in `tally_works.gd` gives every angle.
- Great bell: `GreatHammer.places(seconds)`.
- Goose: `GoosePoses.be(model, &"angry")`.
- Furnace: `FurnaceGlow.new()` beside `FireLook`.

**Lesson candidate:** Test a load against the finished island, not a flat drawing.

## Falls short

| What | Who | Day |
|---|---|---|
| Handle bells: new clapper waits for its entry | environment | 26 Dec |
| Halfloaf: no loose grain on the sacks (ink made it black); no tub by the mill | props | with the islands |
| Goose's wings hard to read beyond 40 m | props, levels | with flight 8 |
| Machines, yards not yet seen on their islands | environment | with the islands |
| Speed on the owner's PC | qa | 1 Jan |
