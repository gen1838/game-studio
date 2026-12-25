# Houses of Shrug

Game models after the approved picture `project/kitewake/new-designs/house-shrug-gemini.jpg`, by the rules in `project/kitewake/look-anime.md`.
`view.png`: approved picture and model from the same camera, both laid over each other, the back, the row houses. Drawn by the game's own renderer; the green ground is a stand-in.

| File | What | Origin |
|---|---|---|
| `shrug_house.glb` | The potter's house, as drawn | Middle of the base, ground level |
| `shrug_low.glb`, `shrug_tall.glb`, `shrug_wide.glb` | Simpler relatives for the rows: one floor, two floors, door on the long side | the same; bases go 8 m down, for slopes |

- Each file has two objects, `<name>` and `far_<name>`. The door side is -Y in Blender, +Z in Godot. Metres.
- `wall` and `roof` take the island's colours. The pictures use wall `#e59d72`, roof `#cd8661`. `paint` has its own colours. `plaster.png` tiles every 5 m and is inside each file.
- Places and sizes for the things of the prop artist: `MARKS` in `shrug.py`. They are empties in the file.
- The picture shows two sides. The back gable and the left side are our own, from the same parts.
- The lowest 80 cm of `plaster.png` are the damp foot of the wall. The walls are cut at ground level for it; the part below the ground is plain damp plaster.
- **Worn plaster is painted, never modelled, unless the drawing shows real depth.** This holds for the houses of every island. No stones, no holes, no ink line round it: a flat, ragged patch with one or two soft tones and a thin broken edge.
- Patches paler than the wall need a picture that the island does not colour, because a tint only darkens. They are the fifth material, `worn` (`../harbour-house/worn.png`, one picture for all islands, made by `worn_picture.py` there). `worn.py` has their outlines, measured in the drawing; they lie flat in the wall.

## Make them again

    python3 pictures.py                    the plaster picture
    <python with bpy> build.py -x          the glb files; prints triangles, open or inward faces, and parts that cut each other
                                           (`JOINED` in shrug.py lists the pairs that are let into each other on purpose)

`shrug.py` has the main house, `row.py` the others; both use `../harbour-house/parts.py`. `../harbour-house/view.sh` draws them.
