# Houses of Sunday

Game models after the approved picture `project/kitewake/new-designs/house-sunday-gemini.jpg`, by the rules in `project/kitewake/look-anime.md`.
`view.png`: approved picture and model from the same camera, both laid over each other, the back, the row houses, the door side enlarged. Drawn by the game's own renderer; the green ground is a stand-in.

| File | Near | Far | What |
|---|---|---|---|
| `sunday_house.glb` | 7,624 | 452 | The dyers' house, as drawn: three coloured doors, white limed pipe |
| `sunday_low.glb` | 1,260 | 188 | Row house, one floor, yellow door |
| `sunday_tall.glb` | 1,268 | 212 | Row house, two floors, blue door |
| `sunday_long.glb` | 1,296 | 212 | Row house with a pink and a blue door on the long side |

- Each file has two objects, `<name>` and `far_<name>`. Origin in the middle of the base, ground level. The door side is -Y in Blender, +Z in Godot. Metres. Row houses go 8 m down, for slopes.
- `wall` and `roof` take the island's colours. The pictures use wall `#999890`, roof `#989585`. `paint` has its own colours.
- **Stones are painted, not modelled**, also the large ones at corners and openings: the drawing has them in the plane of the wall. `stone.png` has rubble below and two strips of large stones above; `stonework.py` lays them on the walls. Its lowest half metre is the damp, slightly green foot. The slates are real, one closed wedge each; `slate.png` runs on over all of them, so that moss lies over parts of several.
- Worn plaster is painted, never modelled, unless the drawing shows real depth. This house has no plaster. Its door boards and lintels are painted in the one shared picture `../harbour-house/worn.png` (`worn_picture.py`), material `worn`, which the island does not tint: main houses only, never in a far version.
- The gable with the blue door has a darker tone of its own (`GABLE` in `sunday.py`), because the picture's shade is deeper than the game's. It stays darker when the sun is on it.
- Places and sizes for the things of the prop artist: `MARKS` in `sunday.py`. They are empties in the file.
- The picture shows two sides. The back gable and the left side are our own, from the same parts.

## Make them again

    python3 pictures.py                    the two pictures
    <python with bpy> build.py -x          the glb files; prints triangles, open or inward faces, and parts that cut each other
                                           (`JOINED` in sunday.py lists the pairs that are let into each other on purpose)

`sunday.py` has the main house, `sunday_row.py` the others. They use `parts.py` and `make.py` in `../harbour-house/` and a few functions of `../shrug-house/shrug.py`.
