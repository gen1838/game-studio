# The new look, on one page (D45)

By art, for everybody who makes something that is seen. In main since 29 December 2026 for all islands, hours and weathers (D47); there is no other look and no switch. Style only: light, colour and brush, nothing drawn, modelled or named by Nintendo, none of their files. Colours here are for Doorstep in the morning; other islands keep their own hue.

**In one sentence.** Airy, light, slightly muted; the world is rounded and painted, without lines; what matters to play (people, kites, birds, goats, things to use or hit) is toon. People have thin coloured lines (owner, D46).

## Palette, morning (colour of the thing itself, sRGB, before light)
| Thing | Main | Second | Rare |
|---|---|---|---|
| Meadow | `#a9c267` yellow-green | `#c6cf7c` sunny tops | `#86ab68` hollows, `#dccf8e` dry |
| Rock | `#c9b79c` warm side | `#a3a5a4` cool side | `#8f9a68` moss on ledges |
| Soil, path | `#c2a57c` | `#a58763` | |
| Plaster | `#f1ede4` (less yellow than now) | `#dcd7d0` worn | `#c9bfb4` foot of the wall |
| Thatch, straw | `#cdb06d` | `#a98d57` | |
| Roof, blue | `#5f86ad` | `#7a9bb8` faded | |
| Wood | `#a07d5a` | `#7f644b` | |
| Flowers | `#fbf6ea`, `#f2cf5b` | `#e58f72` | heather `#8f78ae` to `#c3aed3` |

No black, no pure white, no saturated green. Deepest colour of a large surface: 45 % brightness.

## Light and shadow
Sun warm `1.92, 1.72, 1.42`; sky from above cool `.40, .53, .80`; back from the ground warm `.46, .39, .29` (the table `HOURS` in `sky/light.gd` holds these three, `su`, `sk`, `gr`, for every hour). **World:** light goes round the form softly; shadow is the thing's own colour in sky light, never grey or black. **Toon:** two clear tones, a thin rim on the lit side only, small highlights on brass and leather; hair has only the lights painted on its strands, and dark hair a weak cool rim. **Do not paint light, shadow or dark corners into colours**; corners are shaded on the screen.

## Texture
Large first: fields 15 to 30 m and patches 4 to 8 m come from the shader, so that no repeat shows. Near by, plaster, straw and wood carry the strokes painted by props (`strokes.png`, brightness only: one repeat covers 4, 2.4 and 1.6 m); the thing's own colour tints them. Rock and meadow have strokes from the shader, 0.3 by 2 m. The shader lays everything on by itself, so models need no UV for it. Variation of brightness, up and down together: rock 28 %, meadow 24 %, thatch 40 % along the straw, wood 26 % along the grain, plaster 10 %. No grain, cracks, single stones or stems drawn into a colour.

## Air by distance
Clear to 200 m. Then haze: about 15 % at 500 m, 35 % at 1 km, 65 % at 2 km, never over 92 %. It is blue-green `#b9dbe2`, towards the sun `#ffe9c2`. Near: full contrast. Middle: calmer. Far: big shapes only, houses still with a light and a shadow side.

## Shaders (since D47 the only look; no switch, no F2)
| File in `kitewake/` | For | Inputs |
|---|---|---|
| `look/land.gdshader` | ground and rock | COLOR r baked shade, g worn edge, b limewash, a grass allowed; `snow` 0 to 1 |
| `look/anime.gdshader` | houses, props, steps | COLOR, `tint`, `picture`, `glow`, movement, `kind`; `AnimeLook.painted` puts it on |
| `sky/shaders/grass.gdshader` | grass, flowers, bushes, leaves | COLOR; UV.y 0 at the foot, 1 at the tip (how far wind moves it); UV.x 0 grass takes the meadow's colour where it stands, 1 keeps its own |
| `look/kite.gdshader`, `kite_ink`, `kite_line` | people and kites | only through `KiteModel` |
| `sky/shaders/cloth.gdshader` | washing, flags, quilts | COLOR.a 0 tied to its rail, 1 free; UV.y 0 light, 1 a heavy quilt that swings wide and slowly |
| `sky/shaders/paint`, `sky`, `sea` | joined things, sky, sea of cloud | as before |
| `look/soft/soft.gdshaderinc`, `soft_post`, `soft_look.gd` | shared parts, screen | art only |

**`kind`** (integer): 0 cloth, 4 wood, 5 stone, 6 leaf, 7 straw, 8 plaster, 9 metal, 10 thin cloth that lets sun through, 12 clay (coloured plaster, tiles: keeps its own colour), 13 glow (embers, lit windows: no shade); walls laid by the shader: 14 rough flat stones, 15 larger squared blocks, 16 bricks, with UV.y = metres along the wall (heights come by themselves; give the wall's own mean colour, no joints modelled; bricks: old plaster comes where that colour goes from brick to sand). Metal has one broad soft highlight in the sun and is darker below: give it rounded normals, flat plates slightly domed ones. Models: name the material `wall`, `roof_straw`, `roof_blue`, `wood`, `stone`, `metal`, `cloth`, and give the entry in `sky/pieces.json` `"kinds": true`. Meshes built in code with one material: `kind` = -1 and the number in UV.x. Without either I guess from the colour, which fails for some.

**No lines** on anything in the world. Only people have thin ones, and they come by themselves.

## Shapes
- **Environment.** Rock: large rounded masses, all beds, ledges and cracks stay readable, with shadow gaps under them; only the edge itself is round (0.15 to 0.35 m), the faces between stay flat. Steps: rounded front edge of 4 to 6 cm, uneven heights, grass at their sides. Grass: tufts of 5 to 7 curved blades, 20 to 50 cm, in drifts that nearly close within 15 m, all normals up; only within 60 m, in 2 draws. Meadow edges fall softly over the rim. Sea of cloud: large banks with tops at different heights, some free islands of cloud.
- **Props.** Flowers: 5 to 6 rounded, slightly cupped petals, in groups of 5 to 20, one MultiMesh per kind; no flat stars. Houses: soft edges of 3 to 8 cm, walls slightly bent, thick rounded thatch with a clear shadow under the eave. Clear shape first: it must read at 300 m by outline and two tones.

## Limits
Whole view 200 draws and 800,000 triangles, shadows included. Doorstep's street with a rival in it, measured on 29 December 2026: at most 127 draws and 634,869 triangles. Of the rest at most: grass 2 draws and 100,000, flowers 4 and 20,000, rounder rock, steps and houses 60,000 each without new draws. Grass and flowers throw no shadow. Things show their near model up to 55 m at most (`SkyNearFar.MOST`).
