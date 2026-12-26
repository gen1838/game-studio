# Houses of Ladle

After `project/kitewake/new-designs/house-ladle-gemini.jpg`. `view.png`: picture and model side by side, overlay, back, door side enlarged, row houses. `doors-beside-approved.png`: the door side alone.

| File | Near | Far | What |
|---|---|---|---|
| `ladle_house.glb` | 9,486 | 364 | the foundry, as drawn |
| `ladle_low.glb` | 1,260 | 212 | low row house |
| `ladle_tall.glb` | 1,260 | 236 | two floors |
| `ladle_shop.glb` | 1,320 | 188 | workshop, wide door below the eave |

- Island colours: wall `#aa9f91`, roof `#eca182`. Origin mid-base; the arched door looks to +Z in Godot. Bases of the row houses go 8 m down.
- `ladle.py` builds the foundry, `ladle_row.py` the others, `pictures.py` paints `stone.png` (granite blocks) and `roof.png` (8 x 9 painted tiles with their dark hollows, one on each modelled tile). Tiles come from `../shrug-house`, wall fields from `../sunday-house/stonework.py`: after a change there, rebuild and compare these houses too.
- Window frames are real stones. The arch with its piers is one body: only its outline steps from stone to stone, the stones and joints are painted in `worn.png`. The blocks of the wall and its corners are painted.
- The door leaf, the arch and the hearth wall are painted in the shared `../harbour-house/worn.png`, main house only. The picture shows only one half of the double door.
- The shaded gable has darker tones of its own (`GABLE`, `GRAG`), as on Sunday. It stays darker when the sun is on it.
- Hearth: a recess with a hot back wall, embers and painted firelight, no flame and no lamp. The moving flame belongs to effects (mark `fire`, middle of the ember bed; nothing else may stand above the bed), and so does the smoke (mark `smoke`).
- `MARKS` in `ladle.py` lists the loose things for props, with places and sizes.
