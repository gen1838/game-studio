# Warm air in puffs

By `effects`, 2026-12-29, for flight 19. **Message:** this air lifts you, but only when it is full.

Picture `puffs.png`. Row 1: from 300 m, waiting, filling, full, lifting. Row 2: the same from 110 m. Row 3: less motion. `puffs-in-flight.png`: one puff in a flight, 0.9 to 7 s.

**One hand-over of four roles:** `look/effects/puffs.gd` (new), `seeds.gd`, `seeds.gdshader` by `effects`; `flight/puff.gd` (new), `feel.json`, `tests/test_flight_puff.gd` by gameplay; `flights/lane_map.gd` by gameplay with a yes from levels; `sky/sky.gd` by environment. Steady warm air looks as before.

In a flight's file: `{"id": "breath", "kind": "puff", "at": [x, z], "top": 160, "radius": 45, "first": 2, "every": 6}`.

## What it shows

| You see | It means |
|---|---|
| Small seeds in a faint veil, almost still | A puff will come here |
| The column fills with gold from below, 1.4 s long | It comes now: be there when it is full |
| Everything is there and climbs | It lifts |
| The strokes are gone within 0.3 s | It is over |

It is gold and climbs, like all lift. The seeds climb only as fast as the air really does, so between two puffs they hardly move.

## True to the rule

The picture asks gameplay's clock `AirPuff` in every frame: `strength`, `lift`, `until_next`. So it follows a new beat by itself and cannot differ from what the kite feels. The 1.4 s are my choice; gameplay guesses that a player needs one second.

## Checks

| Check | Result |
|---|---|
| One beat of 6 s in rows of pictures, 110 and 300 m before cloud, 8:00 | PASS by eye, private copy |
| No gap between full and lifting | PASS by eye; the first version had one |
| Less motion, 300 m | PASS by eye |
| 21:00 | Filling: PASS by eye, first version. The rest NOT_RUN |
| Before Ladle's rock and steam | NOT_RUN |
| All parts together in The Letter with one puff added, main 1b99bcd: the air lifts only while a puff blows, not beside it, and the look agrees, 900 ticks, twice | PASS, private test |
| Look made late, restart, new beat: never full without lift | PASS, private test |
| Clock (5), effects, sky, flight data and faults: 45 checks on the joint copy | PASS |
| Is 1.4 s enough for a player, in flight 19 | NOT_RUN: it does not exist yet |
| The clock set back at a restart, a new beat from a flight's step | NOT_RUN: waits for levels' patch of `runner.gd` |
| Frame time on a player's computer | NOT_RUN |
