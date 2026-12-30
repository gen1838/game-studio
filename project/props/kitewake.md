# Kitewake: props

By `props`, 2026-12-29. Models: `kitewake/props/`.

## Built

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
| Iron drum, Ladle | 1.4 x 2.3 x 1.5 | 364 | None |
| Tally, Halfloaf | 20 x 14.2 x 5.2 | 12,600 | 6 numbers, shaft, 8 carry wheels |
| Shrug's yard; four rows | 11.3 x 2.9 x 11 | 10,338; 878–1,952 | |
| Sunday's yard; three rows | 11.4 x 2.4 x 17.2 | 1,828; 452–596 | |
| Its vegetables; dry stalks; cloth | | 2,114; 364; 1,136 | Cloth |
| Great bell; hammer with boiler | 5.4 x 5.8; 5.3 x 3.2 | 7,928, far 192; 4,132 | Hammer, rod, 2 wheels, runner |
| Ladle's yard; ingots and scrap; three rows | 13.5 x 2.4 x 11.7 | 2,150; 1,948; 550–1,098 | None |
| Mind the Goat's yard; three rows | 3.9 x 3.9 x 5.7 | 10,006; 764–2,018 | None |
| Goats, 3 poses | back 1.05 high | 832–874 | None |
| Halfloaf's yard; crane; three rows | 8.8 x 2.2 x 8.1; 3.8 x 4.2 x 2.6 | 10,356; 4,682; 578–2,644 | None |
| Long Breath's yard; sledge; three rows | 8.9 x 1.4 x 7.9; 1.9 x 0.8 x 0.9 | 7,944; 768; 1,032–2,648 | None |
| Prize pumpkin | 1 x 0.8 | 140 | None |
| Bell tower's things | 14.9 x 1.5 x 7.3 | 2,654 | None |
| Kiln, Shrug; its fire | 9 x 13 x 9 | 3,378; 172 | Light |
| Market: 2 cargo stacks, 3 stalls, 2 carts | 2.7 x 1.6; 3 x 2.9; 1.2 x 2.6 | 432–700 | None |
| Quilts: 5 wall, 3 rail, 3 gable | 2.4; 1.7; 1.5 wide | 392; 304; 220 | Cloth, by COLOR.a |
| Packed boxes, two sizes; Nell's pegs | 2.5 x 1.4; 1.5 x 1.2; 0.9 wide | 612; 320; 1,188 | None |
| Charcoal sack; its pole; pennant | 1.3 x 2; 15.6 high; 6 long | 526; 840; 168 | Pennant |
| Crate with shoes; white goose's crate | 1.3, cloth 3.4 wide | 1,812; 1,900 | Cloth; goose, 3 poses |

Pictures: `kitewake/`: [great bell](kitewake/great-bell.png), [Ladle](kitewake/ladle-yard.png), [Goat](kitewake/goat-yard.png), [Halfloaf](kitewake/halfloaf-things.png), [Long Breath](kitewake/longbreath-things.png), [goats](kitewake/goats-near.png).

`kitewake/waiting/` goes in with its `pieces-entries`.

**New look (D47):** `kitewake/new-look/`: `round.py` remakes the models above, `plants.py` grows plants. [Doorstep](kitewake/new-look/doorstep.png), [islands](kitewake/new-look/islands.png), [kiln](kitewake/new-look/kiln.png), [market](kitewake/new-look/market.png), [quilts](kitewake/new-look/quilts.png) and [window quilts](kitewake/new-look/quilts-windows.png), [sack](kitewake/new-look/sack.png), [great bell](kitewake/new-look/great-bell.png).

## How to move them

- Tally: `TallyWorks.turns(count)` in `tally_works.gd`.
- Great bell: `GreatHammer.places(seconds)`. `great_bell.glb` hangs in the tower, its clapper free. `great_bell_tied.glb` (8,248, no far part) is for flight 21: clapper in sacking, roped to the side away from the player, because the bell first sounds at Maud's one stroke.
- Goose: `GoosePoses.be(model, &"angry")`.
- Furnace: `FurnaceGlow.new()` beside `FireLook`.

## Falls short

| What | Who | Day |
|---|---|---|
| Handle bells: clapper waits | environment | 26 Dec |
| Halfloaf: no loose grain on sacks; no tub by the mill | props | with the islands |
| Brick, rubble and plaster show only with art's shader hand-over | art | next |
| Quilts: green weak on grass; not seen moving | environment | with 24, 25 |
| Pennant not seen moving | environment | 3 Jan |
| Goose's wings hard to read beyond 40 m | props, levels | with flight 8 |
| New look: not seen on the islands | props, environment | next |
| Speed on the owner's PC | qa | 1 Jan |
