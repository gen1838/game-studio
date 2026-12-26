# Harbour house and village houses

Game models after the approved picture `project/kitewake/new-designs/house-final-gemini.png`, by the rules in `project/kitewake/look-anime.md`.
The back follows `house-back-gemini.png`; where pictures differ, the final one wins.
`view.png`: approved front and model, back picture and model, the model without props, the village houses. The models are drawn by the game's own renderer; the green ground is a stand-in.

| File | Near | Far | What |
|---|---|---|---|
| `harbour_house.glb` | 7,956 | 596 | The hero house. About 11.8 wide, 13.6 deep, 11.2 high; its walls go 2 m below ground. |
| `house_small.glb` | 976 | 176 | Wide village house |
| `house_tall.glb` | 996 | 188 | Narrow village house, two floors; the chimney ends just below its steam vent |
| `house_stilts.glb` | 992 | 200 | House on a platform with two posts |

- **Worn plaster is painted, never modelled, unless the drawing shows real depth.** This holds for the houses of every island. No stones, no holes, no ink line round it: a flat, ragged patch with one or two soft tones and a thin broken edge.
- Triangles are without ink. Each file has two objects, `<name>` and `far_<name>`. Show only one of them at a time.
- Origin in the middle of the base at ground level. The door side is -Y in Blender, +Z in Godot. Metres.
- Village houses keep the place, size and door side of the stand-ins in `kitewake/sky/kit.gd`. Bases go 8 m down, for slopes.
- Materials: `wall`, `roof`, `trim` take the island's colour, `paint` has its own vertex colours. `plaster.png` (5 m) and `thatch.png` (4 m) tile and are inside each glb. Import them with mipmaps.
- Left out for the prop artist, marked with empties: `boiler` and `boiler_pipe` (same point), `winch`, `winch_drum`, `winch_crank`, `hoist_rope`, `bell`, `bell_clapper`, `weather_vane`, `weather_vane_arrow`, `beehive_1` to `5`, `house_fence` (one file for all posts, ropes and nets, at the origin of the house), and along the back wall `woodpile`, `rope_coil` (the hanging and the lying coil are one file) and `barrel`, and `lantern_light` for a light. `house_tall` has `boiler` and `pipe`.
- Different from the back picture on purpose: the two shuttered windows are lower and sit higher, because the roof of the side room is as high as in the final picture.

## Make them again

    python3 pictures.py                       the two pictures
    <python with bpy 5.3> build.py -x         the four glb files; prints triangles, size and open edges
    WORK=/some/folder ./view.sh /abs/a.glb /abs/out.png picture      or: back

`parts.py` has the parts, `hero.py` the hero house, `village.py` the others. `view.sh` and `game_view.gd` draw a model as the game does.
