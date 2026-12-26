# The sky: a flight's world from its file

`sky.tscn` reads the flight and `flights/map.json` through `LaneMap`. Nothing else is needed for a new flight.

| Field in the flight | What the sky does |
|---|---|
| `time_of_day` | Hour, 0 to 24: sun, sky, haze and cloud colours |
| `time_of_day` in a step | `show_hour(hour)`: the light moves there in 20 s, by the shorter way |
| `sea_level` | Top of the cloud sea. Below it everything is white |
| `weather` | `{"grey": 0 to 1, "falling": "snow" or "rain"}` |
| `islands` | Shown at their place on the map. A deck is solid exactly where the map says |
| `changes` | `{"sunday": {"state": "alive"}}`: bells, washing and people are back. Bake it first |
| `air` with `after` or `until` | `show_air(id, on)`: its signs come or go in 1.5 s, and the small cloud with them |
| `air` | `warm`: rising seeds, `seeds` says how many, and a small flat cloud 45 m above a tall column. That cloud blinds like any other. `sink`: falling leaves. `cloud`: heaps that fill the egg |

**A new or changed island.** Change `flights/map.json`, then run `node kitewake/sky/make/bake.mjs`. It shapes only what has changed, also when the size of a thing in `pieces.json` has changed, and saves it in `baked/`. Moving an island needs no bake. Forgotten? The game shapes it at the start, roughly, and `test.mjs --only sky` says so.

**Its character** is `islands/<name>.json`: colours, plants, where houses stand, extra rock. Without that file it looks like `default.json`. Heights count from the map's `centre`.

**Its mountain.** `hill.cliffs` gives a hill reasons in place of noise (`mountain.gd`, which explains each setting): beds that differ in thickness, faults, terraces in sectors, a bare face, a broad terrace, stairs in the rock, gullies, a windward cliff. Say in the island's card (`project/environment/kitewake/logic.md`) why each form is there. Blocks come from art's `LandBlocks`, so carving and drawn ink agree. `cell` is the grid in metres, `triangles` the limit near and far, `spots` and `damp` colour lime, bare, wet and streaked rock, `masonry` builds terrace walls, paths and rubble, `views` keep houses out of a line of sight, `winch` names the harbour's winch, `last` is done after the walls. Rock is shaped anew only when its own settings or `ROCK_VERSION` change; doors, plants and walls then take a minute.

**Built things** stand in `pieces.json` by name. Put a model at `file` and it replaces the plain stand-in everywhere. A stand-in with `"ink": true` stays: it is drawn like a model. Single things that stand still are joined into few draws (`SkyPieces.join`).

**Steam and machines** follow the story, `project/story/kitewake.md`, 2b. Puffs from chimneys mean that somebody is home. They lie flat along the wind and never stand near warm air, whose only sign is seeds. Springs weaken as `sea_level` climbs: wheels turn slower and stand still from 120 m, or from the island's `gone_at` if that is lower. From then on only houses puff, thinly. A left island (`"state": "closed"`) has no puffs, green copper and still wheels. Clockwork keeps going. `machines` in an island's file places its big machine before the houses, which then make room; `bells` can move a harbour's bell. Models are drawn in art's anime look (`look/anime.gd`). A model may hold a part named `far_...`: each thing of a group shows its near part with ink up to 150 m from the camera and the far part beyond (`near_far.gd`). Models of objects (bells, wheels, winch, clock, furnace and so on) belong to `props/`, the look of seeds, leaves and steam to `effects`; sizes, places, `vents` and meaning stay here.

**Inside cloud** everything goes at `sky.cloud_sight`, but land stays a dark shape up to `cloud.shape_sight`.

**Light for other roles.** Kites get a sun without shadows and the engine's fog. The player's kite has a soft shadow that lies straight ahead of it and meets it at touch-down, drawn by the materials of the land (`kw_under`), to help with landing. Rock and buildings are on visual layer 2 and have a sun with shadows of their own.

**Checks.** `node kitewake/tools/test.mjs --own kitewake/sky,kitewake/flights --only sky`: finished islands fit the map, decks and hills are solid where the map says, named ways are free, air equals `LaneMap`, models replace stand-ins, triangles.
