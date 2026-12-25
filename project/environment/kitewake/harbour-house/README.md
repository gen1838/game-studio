# Harbour house and village houses

Game models after the approved picture `project/kitewake/new-designs/house-final-gemini.png`, by the rules in `project/kitewake/look-anime.md`.
`view.png`: approved picture, hero house, village houses, back of the hero house. The last three are drawn by the game's own renderer; the green ground is a stand-in.

| File | Near | Far | What |
|---|---|---|---|
| `harbour_house.glb` | 7,492 | 560 | The hero house. About 11.5 wide, 13.2 deep, 11.2 high; its walls go 2 m below ground. |
| `house_small.glb` | 976 | 176 | Wide village house |
| `house_tall.glb` | 996 | 188 | Narrow village house, two floors; the chimney ends just below its steam vent |
| `house_stilts.glb` | 992 | 200 | House on a platform with two posts |

- Triangles are without ink. Each file has two objects, `<name>` and `far_<name>`. Show only one of them at a time.
- Origin in the middle of the base at ground level. The door side is -Y in Blender, +Z in Godot. Metres.
- Village houses keep the place, size and door side of the stand-ins in `kitewake/sky/kit.gd`. Bases go 8 m down, for slopes.
- Materials: `wall`, `roof`, `trim` take the island's colour, `paint` has its own vertex colours. `plaster.png` (5 m) and `thatch.png` (4 m) tile and are inside each glb. Import them with mipmaps.
- Left out for the prop artist, marked with empties: `boiler`, `pipe`, `gauge`, `winch`, `hoist_rope`, `bell`, `weather_vane`, `beehive_1` to `5`, `rope_fence_1` to `6`, and `lantern_light` for a light. `house_tall` has `boiler` and `pipe`.
- No picture shows the back of the hero house: it is plain, from the same parts, and the owner has not seen it yet.

## Make them again

    python3 pictures.py                       the two pictures
    <python with bpy 5.3> build.py -x         the four glb files; prints triangles, size and open edges
    WORK=/some/folder ./view.sh /abs/a.glb /abs/out.png picture

`parts.py` has the parts, `hero.py` the hero house, `village.py` the others. `view.sh` and `game_view.gd` draw a model as the game does.
