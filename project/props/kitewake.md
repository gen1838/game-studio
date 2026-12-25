# Kitewake: props

By `props`, 2026-12-25. Jobs 1 and 2 are done. Job 3 and the order for the island machines follow here.

![Beside the approved picture](kitewake/house-objects-beside-approved.png)

| File in `kitewake/props/` | Size, m (w x h x d) | Triangles, near | Moves |
|---|---|---|---|
| `boiler.glb` | 1.42 x 2.22 x 0.89 | 1,958 | `needle`: 120 degrees left is empty |
| `boiler_pipe.glb` | 1.24 x 1.13 x 1.72 | 544 | |
| `winch.glb` | 0.82 x 0.72 x 1.98 | 156 | |
| `winch_drum.glb` | 0.64 x 0.64 x 1.93 | 904 | On Z |
| `winch_crank.glb` | 0.39 x 0.42 x 0.55 | 160 | On Z, 16/6 as fast as the drum, the other way |
| `hoist_rope.glb` | 0.96 x 3.72 x 1.06 | 380 | |

One material each, no pictures. All but the crank hold a `far_` part. The gauge's middle is at 1.86 m, just above the head of a 1.70 m person.

## Places on the harbour house

In the builder's own numbers (`hero.py`, Z up), all with yaw 0:

| Thing | Now | Please |
|---|---|---|
| Boiler and its pipe, same point | -0.95, -1.05, 0 | -0.95, **-0.75**, 0 |
| Winch | 1.95, 7.2, 3.18 | **1.85, 7.75**, 3.18 |
| Drum | | winch + 0, 0, 0.55 |
| Crank | | winch + 0.3825, 0, 0.6525 |
| Hoist rope | 2.63, 8.72, 5.76 | the same |

Pipe and rope only fit at these places. Steam leaves the boiler at its empty, `vent`.

## Checked

- **Read from the files:** sizes, triangles, every part closed, no face inwards.
- **Computed on the real models, every 15 degrees of a full turn:** crank and drum touch only their own bearings and never each other. The crank stays 12 cm clear of the balcony and of the hoist rope. Gear teeth never cross in 60 steps.
- **Seen in the engine:** needle, drum and crank turned to a second position about their own axles.
- **Not done:** `far_` parts on screen, cost in the full game, a stranger's opinion.

Scripts: `kitewake/props/make/`. `view.mjs` makes pictures, `check.mjs` reads the files.
