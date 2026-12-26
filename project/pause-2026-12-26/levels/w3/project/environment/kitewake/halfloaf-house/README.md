# Houses and windmill of Halfloaf

After `project/kitewake/new-designs/house-halfloaf-gemini.jpg`. `view.png`: picture and model side by side, overlay, back, row houses, 150 m. `doors-beside-approved.png`: the door side alone.

| File | Near | Far | What |
|---|---|---|---|
| `halfloaf_house.glb` | 10,512 | 496 | granary, three floors, two small wings, as drawn |
| `halfloaf_mill.glb` | 1,134 | 208 | tower and cap of the windmill, stands still |
| `halfloaf_sails.glb` | 740 | 244 | hub, four arms, cloth; turns |
| `halfloaf_low.glb` | 1,434 | 196 | low row house |
| `halfloaf_tall.glb` | 1,766 | 268 | two floors |
| `halfloaf_store.glb` | 1,420 | 220 | flour store, wide door in its long side |

- Island colours: wall `#ffffff`, roof `#eca182`. The wall colour stays white: the pictures hold plaster, stones and timber in their own colours.
- Origins: main house under its middle, 0 is the ground at the door, walls go 2 m down. Row houses mid-base, walls 8 m down. Mill: middle of its base, 2 m down.
- **Sails.** Child of the mill at Godot (0, 7.62, 2.40), or at the mark `sails`. They turn about their own Z axis, anticlockwise seen from the front (positive `rotation.z`). The front of the mill (+Z) looks into the wind. Arms reach 4.2 m: the lowest tip is 3.4 m above the ground; keep 4.5 m beside the axle free. The axle is level; a full turn was checked, nearest to the tower .3 m, and .4 m to the granary where the picture has the mill.
- In the picture the mill stands at Godot (0.32, 0, -8.59) from the granary's origin, turned 67.5 degrees.
- `loaf.py` main house, `mill.py`, `loaf_row.py`, `plaster.py` what they share, `pictures.py` paints `plaster.png` (all) and `crust.png` (granary and mill). Tiles: Ladle's `roof.png`.
- `MARKS` in `loaf.py`: loose things for props, with places and sizes; crane, sign and lantern too.

# Bell tower

After `project/kitewake/new-designs/halfloaf-bell-tower.jpeg`. `belltower-view.png` shows it beside the drawing, from 150 m, and the way out for the bell.

| File | Near | Far |
|---|---|---|
| `halfloaf_belltower.glb` | 7,438 | 754 |

- Origin: on the ground under the middle of the bell. Godot: door +Z, hammer's ledge +X, the bell leaves towards -Z. Goes 3 m below its 0; made for level ground.
- Outside 10.4 x 10.4 m at the walls, 11.6 at the plinths, 13.6 at the ridge ends of the roof, roof point 25.05 m, ledge to x 10.4, rail to 9.56 behind the middle.
- Bell floor and ledge 4.8 m. Openings 7.0 m clear, 6.76 between the capitals (above 12.72 m).
- Rail: underside 12.90, top 13.80, strips for the runner to x .42, top 12.96. Held by a shoe on the front beam and an iron hanger in the crown of the back arch.
- `tower.py` model and `MARKS` for props, `tower_picture.py` paints `tower.png`.
