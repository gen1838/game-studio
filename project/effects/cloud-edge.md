# Flying into a heaped cloud

By `effects`, 2026-12-30. Pictures: `cloud-edge.png` (before, after), `cloud-edge-haze.png` (haze as it is, haze tried).

Up close the heaps looked like smooth eggs. Now they take one colour near the camera, fade out between 38 and 16 m, and scraps of cloud fill the inside of the cloud's outline. Files: `weather.gd`, `weather.gdshader`, `effects.gd` in `kitewake/look/effects/`, and environment's `kitewake/sky/shaders/cloud.gdshader`.

Distances are from the kite to the cloud's outline. The camera is about 12 m behind.

| Case | Result by eye |
|---|---|
| About 50 and 20 m before it, 8:00 | PASS |
| 5 m before it, 8:00 | PASS, faint outlines |
| 5 m before it, 22:00 | **FAIL**, round outlines can be seen |
| 4 m inside, 8:00, 18:30, 22:00 | No eggs, faint outlines, clearer at night |
| 9 to 15 m inside, about 0.4 s | **FAIL**, flat shreds of the shells, clearer at night |
| 20 m inside, 8:00 | PASS |
| Leaving | PASS |
| Flying past at 15 m | PASS: another kite keeps 93 % of its contrast |
| Less motion | PASS as with motion |

A small far island that showed through a gap between the heaps is almost hidden from 50 m on.

**Correction:** the rows "60, 30 and 5 m" in `cloud-edge.png` were really about 51 and 21 m before the outline and 4 m inside it. The kite had flown 9 m before the picture was taken.

## Tried and left out: white haze that comes earlier

In `sky.gd` the haze goes by the average of the camera's place and the kite's. Tried: by the kite's own place when flying into a heap, not for the cloud sea, the caps or a cloud with a clear room.

| Case | Result |
|---|---|
| 15 m inside | Clearly better, by day and night |
| 9 and 12 m inside, day | A little better, outlines remain |
| 9 and 12 m inside, night | **FAIL**, outlines and shreds nearly as before |
| 5 m before it, night | No change |
| Clear room of flight 5, five places | No visible change |
| Skimming the cloud sea | No visible change |

Gameplay had agreed to the shorter sight, not below 60 m for rock. Environment had agreed to the trial. It is not in the game, because it cures only the last part of the way.

What is left comes from the shells themselves: where one fades out, its rim shows against what lies behind. A cure would have to be in the cloud's shape or paint. Not tried.

NOT_RUN: a player's PC, flown by hand, dusk with the earlier haze.
