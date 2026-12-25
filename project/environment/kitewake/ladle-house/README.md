# Houses of Ladle

After `project/kitewake/new-designs/house-ladle-gemini.jpg`. `view.png`: picture and model side by side, overlay, back, door side enlarged, row houses. `doors-beside-approved.png`: the door side alone.

| File | Near | Far | What |
|---|---|---|---|
| `ladle_house.glb` | 9,136 | 364 | the foundry, as drawn |
| `ladle_low.glb` | 1,260 | 212 | low row house |
| `ladle_tall.glb` | 1,260 | 236 | two floors |
| `ladle_shop.glb` | 1,320 | 188 | workshop, wide door below the eave |

- Island colours: wall `#aa9f91`, roof `#e09674`. Origin mid-base; the arched door looks to +Z in Godot. Bases of the row houses go 8 m down.
- `ladle.py` builds the foundry, `ladle_row.py` the others, `pictures.py` paints `stone.png` (granite blocks) and `roof.png` (soft dabs on the tiles). Tiles come from `../shrug-house`, wall fields from `../sunday-house/stonework.py`: after a change there, rebuild and compare these houses too.
- Window frames, arch and piers are real stones, because the picture shows their depth. The blocks of the wall and its corners are painted.
- The door leaf is painted in the shared `../harbour-house/worn.png`, main house only. The picture shows only one half of the double door.
- The shaded gable has darker tones of its own (`GABLE`, `GRAG`), as on Sunday. It stays darker when the sun is on it.
- Hearth: a real recess with a painted fire; light, glow and smoke belong to effects (marks `fire`, `smoke`).
- `MARKS` in `ladle.py` lists the loose things for props, with places and sizes.
