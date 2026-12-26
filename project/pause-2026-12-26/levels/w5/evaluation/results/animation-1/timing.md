# Lantern swing: before and after, against the rules

Rules: `combat_rules.json` version 7, unchanged. Time 0 is the tick the swing starts. Each cell reads **ms / 60 FPS frames / 120 Hz ticks**. Calculated from the files, not captured from a running game.

| Moment | Rule or target | Before | After | After against rule |
|---|---|---|---|---|
| First clearly new pose (coil) | by 50 / 3 / 6 | 125 / 7.5 / 15 | 0 / 0 / 0 | Inside target |
| Blend from the old pose ends | none | 150 / 9 / 18 | 0 / 0 / 0 (no blend) | n/a |
| Contact pose starts | 200 / 12 / 24 (hit window opens) | 333.3 / 20 / 40 | 200 / 12 / 24 | Exact (was 133.3 ms late) |
| Trail on | 200 / 12 / 24 | 333.3 / 20 / 40 | 200 / 12 / 24 | Exact (was 133.3 ms late) |
| Contact pose ends | 300 / 18 / 36 (hit window closes) | 416.7 / 25 / 50 | 300 / 18 / 36 | Exact (was 116.7 ms late) |
| Trail off | 300 / 18 / 36 | 416.7 / 25 / 50 | 300 / 18 / 36 | Exact (was 116.7 ms late) |
| Follow-through ends, settle starts | none | 583.3 / 35 / 70 | 450 / 27 / 54 | n/a |
| Hero looks ready | by 550 / 33 / 66 (cancel opens) | 833.3 / 50 / 100 | 550 / 33 / 66 | Exact (was 283.3 ms late) |
| Clip ends | 700 / 42 / 84 (move ends) | 833.3 / 50 / 100 | 700 / 42 / 84 | Exact (was 133.3 ms long) |

The hit window covers ticks 24 to 35. Tick 36 is the first tick of recovery.
