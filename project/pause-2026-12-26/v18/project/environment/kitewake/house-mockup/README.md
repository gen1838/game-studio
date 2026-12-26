# Harbour house mockup

Scripts that build one harbour keeper's house in four looks. Made on 2026-12-25 so the owner could choose a style. The owner likes **A, animated film**, best. That is not final: the concept pictures are still being made, so no building is modelled for the game yet.

These are mockups for pictures. Nothing here has been exported to Godot or measured there.

## Run

Needs Blender 5.3.1 as a Python module (`bpy`, with numpy), and a normal `python3` with numpy and Pillow. No downloaded assets. The scripts write their output beside themselves, so **copy this folder outside the project first**.

```
export BPY=/path/to/python-with-bpy
./b.sh A                                        # build house-A.blend, 5 to 20 s (A, B or C)
./go.sh A full 100 32 house-A.png 62 0          # look, view (full or close), size %, samples, file, time limit s, seed
PART=1 $BPY lookD.py full d.npz 100             # look D uses house-A.blend: flat colour and line data
PART=2 TL=50 $BPY lookD.py full d.npz 100       # then light, then:
python3 compD.py d.npz house-D.png
```

A second `go.sh` run with another seed is averaged with the first. Delete `tmp-*` after changing the model, or old passes are mixed in. `PART=2` for the close view of D did not finish in two minutes on the busy machine, so that picture was never made.

| File | What it does |
|---|---|
| `kit.py` | seeded noise, rounded and chiselled stones, beams, twisted rope, straw and leaf ribbons, walls with modelled stones |
| `build.py` | the house; `pick(a, b, c)` holds the value for looks A, B and C |
| `land.py` | ground, paving, rock edge, grass, flowers |
| `mats.py` | materials of A, B and C |
| `render.py`, `comp.py` | cameras, light, plain grey background |
| `lookD.py`, `compD.py` | anime shading on the geometry of A |

## Reusable for the other buildings

- All of `kit.py`. `wall()` takes any outline, wall top and list of openings.
- In `build.py`: `quoins`, `dress` (stone frames and lintels), `planks`, `window`, `chim`, `crate`, `barrel`, `pulley`, `climber`, and the `under` / `roofT` / `straw` group for thatch.
- In `land.py`: `chunk` (rock) and the flagstone code.
- `warp()` bends a whole building at once, so parts stay joined while it looks crooked.

Sizes are still written into `build.py` for this one house. Move them into arguments before making a second building.

## What a game version of A needs

Counted from the build: A has **1,061,250 triangles** (B 1,241,764, C 2,016,256, D the same as A). Largest parts: walls 158,000, thatch 168,000 with its base, stones 124,000, grass 100,000, rope 93,000, timber 65,000, rock 63,000.

The numbers below are proposals to test on one house, not measurements.

- **Triangles:** about 15,000 to 25,000 per house near the camera, 3,000 to 5,000 at middle distance, a few hundred far away.
- **Thatch:** one thick shell with real steps at each course and a cut eave; bundles go into the texture. Keep some loose bundles at eave and ridge, because they make the outline.
- **Walls:** a low wall with stones in a normal map. Keep corner stones, door arches and stair treads as geometry.
- **Rope:** plain 5 or 6 sided tubes with a rope texture.
- **Small things:** nail heads, flower centres and hinge backs can go. Flower centres alone cost 23,400 triangles.
- **Grass:** shared clumps drawn as instances, fewer with distance.
- **Textures:** the materials are Blender node graphs and do not export. Bake them to shared sheets (thatch, lime wash and stone, timber and paint, rock) with colour, normal and shade in corners. Vary houses with vertex colour.
- **Light:** soft corner shade and bounce light come from the offline renderer. Bake them.
- **Collision:** simple separate shapes, agreed with level design.

### Standing next to anime-like characters

Keep the shapes of A and borrow from D:

- **Colour:** clean and clear. Lime wash near white, golden thatch, one strong blue. Less brown in shade and less fine grain than in A.
- **Light:** two steps with a soft edge, plus a darker one in corners. In D, light starts at 0.13 to 0.21 of full sun and the bright step at 0.62 to 0.74.
- **Shadow:** cool blue-violet instead of brown. D multiplies the colour by (0.50, 0.555, 0.86).
- **Lines:** only on the outline and big edges, thinner and paler than on the characters.
- **Detail:** quieter than faces and clothes, so people stay the first thing seen.

Use the same light steps and shadow colour for characters and buildings. That matters more for a match than the shapes do.

## Known weak points

- Thatch in A is busy near the ridge and hip, where bundles cross.
- Flat green ground shows between rim and rocks in A and D.
- The long gable wall is plain.
- The back of the house was never looked at.
