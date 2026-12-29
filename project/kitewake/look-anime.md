# Rules for models

By `art`. Open `new-designs/tam-final-gemini.png` and `house-final-gemini.png` first. The game adds light, shade and brush strokes. **Since D47 the world has no lines; light, colour and `kind`: `project/art/kitewake/look-guide.md`, which wins where the two differ.** Lines below are for pilots only (D46: thin, coloured).

## Colour

- **Vertex colours.** One attribute `Color`, face corner, byte colour, lit tone from the table. No gradients or painted shade. Material white; export vertex colours (Blender: `Active`).
- Pictures only here: Tam's face (material `face`, 512 x 512), and one tiling picture each for house `roof` (straw strokes) and `wall` (patches, stains, cracks), at most 1024 x 1024. Those two: near white, two or three flat tones, hard edges, no shade, strokes 3 cm or wider.
- House materials: `wall`, `roof`, `trim` white, tinted by the island. Lit windows `lamp`. Rest `paint`. Only on the main house of each island (one more draw): `worn`, pale worn plaster with its own picture of at most 1024 x 512, which the island's colours do not tint; never put `worn` in an island's colours.

|Tam|Lit|House|Lit|
|---|---|---|---|
|Hair|`#cc6a40`|Plaster|`#f7f4e8`|
|Skin|`#fdd5ba`|Stains, path|`#e0cda4`|
|Headband|`#f3e2c0`|Corner stone|`#d5cdb9`|
|Scarf|`#e77c42`|Thatch|`#dfc387`|
|Jacket|`#3f5f61`|Blue door|`#557287`|
|Trousers|`#38352f`|Blue shutter, hive|`#7ea4b8`|
|Leather, boots|`#7e5238`|Wood|`#7c6955`|
|Gloves|`#4c3e36`|Copper|`#af7e5d`|
|Bell|`#b0905c`|Brass|`#c3a668`|
|Iris|`#5d7d54`|Grass, rock|`#aeb769`, `#9b8769`|

## Edges and lines

- **Outline, pilots only:** automatic and thin. Shade is automatic too: white turns cool grey, skin and wood warm.
- **Inner line, pilots only:** automatic, on **sharp** edges bent over 20 degrees and where two vertex colours meet. For quilting, make the two sides differ by 4 of 255.
- **No line here:** alpha 0 at both ends. Otherwise 1.
- **Hard:** planks, stone, doors, buckles, hems. **Soft:** cloth, skin, hair locks, thatch.
- **Every part closed, normals outward.** Cloth 1.5 cm thick, planks 4 cm.
- Closed parts may overlap. Never two faces in one plane.
- Face and thatch: copy normals from a simple smooth shape, or shade breaks into spots.

## Do not model

Ink, shade, highlights, grain, cracks, straws, stitches, anything under 1 cm on Tam or 6 cm on a house. Thatch: one thick shape, ragged lower edge, a few big tufts. Curls: 12 to 18 big locks.

## Triangles

|Model|Near|Far|
|---|---|---|
|Tam, all parts|15,000 to 20,000|1,500|
|Hero house|6,000 to 8,000|600|
|Repeated house|1,000|200|

**Far:** object `far_...`, same file, used beyond 55 m, so it must hold up there. Keep big colours and silhouette.

## File

Metres, true size, transforms applied, facing -Y in Blender, glTF with +Y up.

- **House:** origin in the middle of the base at ground level.
- **Pilots:** `look/models/<person>_pilot.glb`, as Tam's `tam_pilot.glb`, already in flying pose, no armature. Origin between the hips. Objects `pilot`, `head` (origin at the neck), `scarf`, `bell` (origin where it hangs). Empties `grip_l`, `grip_r` in the hands.
- **Scarf:** straight back from the nape, 2.6 m, 24 cuts, closed, one tail. The game moves it.

## Damage

The wing itself shows the five patches of the display: `KiteModel.set_hurt` tears one bay after the other, in the order `TEARS`. Each new kite adds its line there, first what is best seen from behind. The cloth needs its second UV map (bays) and alpha as the way from the front edge to the back edge; the hanging strips are objects `rag_...`; `kites.mjs` writes all this. Same draws, same hit shape.

## Rivals' kites far away

- Beyond 60 m `look/models/<person>_far.glb` may take over: same names, under 3,000 triangles, more of the strong colour, for cream vanishes before white cloud.

- Wings mostly one large, light, plain colour; no small patterns. Dark edge at most 0.3 m (`RIVAL_OUTLINE`), or it covers the cloth. The pennant never gets smaller: 25 pixels at 260 m is close to the limit.
- The heron's and Vesna's kites (she keeps 200 to 260 m in flights 16 and 18): photograph them unmarked before the real rock of their flight, 1080p, at 200 and 260 m. Somebody other than the maker, not told where to look, has to find the kite. Only if that fails: faint wing-tip streaks from effects, beyond about 180 m and without pennant or strokes.
