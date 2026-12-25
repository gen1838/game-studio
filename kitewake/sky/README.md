# The sky: a flight's world from its file

`sky.tscn` reads the flight and `flights/map.json` through `LaneMap`. Nothing else is needed for a new flight.

| Field in the flight | What the sky does |
|---|---|
| `time_of_day` | Hour, 0 to 24: sun, sky, haze and cloud colours |
| `sea_level` | Top of the cloud sea. Below it everything is white |
| `weather` | `{"grey": 0 to 1, "falling": "snow" or "rain"}` |
| `islands` | Shown at their place on the map. A deck is solid exactly where the map says |
| `changes` | `{"sunday": {"state": "alive"}}`: bells, washing and people are back. Bake it first |
| `air` with `after` or `until` | `show_air(id, on)`: its signs come or go in 1.5 s, and the small cloud with them |
| `air` | `warm`: rising seeds, `seeds` says how many, and a small flat cloud 45 m above a tall column. That cloud blinds like any other. `sink`: falling leaves. `cloud`: heaps that fill the egg |

**A new or changed island.** Change `flights/map.json`, then run `node kitewake/sky/make/bake.mjs`. It shapes only what has changed and saves it in `baked/`. Moving an island needs no bake. Forgotten? The game shapes it at the start, roughly, and `test.mjs --only sky` says so.

**Its character** is `islands/<name>.json`: colours, plants, where houses stand, extra rock. Without that file it looks like `default.json`. Heights count from the map's `centre`.

**Built things** stand in `pieces.json` by name. Put a model at `file` and it replaces the plain stand-in everywhere.

**Light for other roles.** Kites get a sun without shadows and the engine's fog. Rock and buildings are on visual layer 2 and have a sun with shadows of their own.

**Checks.** `node kitewake/tools/test.mjs --own kitewake/sky,kitewake/flights --only sky`: finished islands fit the map, decks and hills are solid where the map says, named ways are free, air equals `LaneMap`, models replace stand-ins, triangles.
