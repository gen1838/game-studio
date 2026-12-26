# Clean TV anime: rock, soil and grass

By `art`, for `environment`. Model picture: `new-designs/house-final-gemini.png`. Everything else: `look-anime.md`.

The shader draws the blocks, their planes, ink, soil and the grass edge on the baked meshes you have. No new triangles are needed for the first version.

## Put it on

1. **Rock, near and far mesh:** use `res://look/land.gdshader` in place of `sky/shaders/rock.gdshader`. Same settings, same vertex colours.
2. **Outline:** a second `MeshInstance3D` with `near_rock` and `res://look/land_ink.gdshader`. Give it `rock_b`, no shadow, layer 2, `visibility_range_end` 750.
3. **Colours** in `islands/<name>.json`. The approved picture gives Doorstep:

|rock_a|rock_b|grass_a|grass_b|
|---|---|---|---|
|`#b8a27e`|`#8f7a60`|`#aeb769`|`#7f9150`|

Other islands keep their own hue. Keep `rock_b` about a fifth darker than `rock_a`, and grass as light as this.

## What the settings do

- `band`: mean thickness of a bed of rock, 0.5 divided by `band` in metres. 0.045 gives 11 m. Of every four beds two are thin and two thick; they dip a little, and about every 64 m a fault has let them slip.
- `columns`: 1 gives tall narrow pillars, 7 m wide.
- `limewash`: 1 paints whole blocks white where the mesh says so, 0 none.
- `COLOR.g`, worn edges: the sharper the rim, the longer the blades that hang over it.
- `COLOR.a` under 0.5: no grass and no soil.

## Real relief, later

`LandBlocks.block(place, LandBlocks.size_of(band, columns))` gives the block's number and the metres to its nearest edge, the same as the shader. `place` is in the island's own space.

- Push each block out or in by up to 1.2 m with `LandBlocks.rand(number).z`.
- Cut a groove 0.5 m deep where the edge is nearer than 0.8 m.
- Do this in place of `rough()`, not on top of it: small bumps give small nervous ink lines.
- Leave decks, stairs and named ways alone.

## Grass lip and tufts, yours to place

- **Lip:** a strip along the rim, 1.2 m out and 0.8 to 1.6 m down, lower edge cut into ragged blades 0.6 to 1.2 m wide. Closed, 0.3 m thick, `AnimeLook.painted` with `grass_a`, normals copied upwards so that it takes the light of the grass.
- **Tufts:** the shader draws small ones up to 150 m from the eye. Add real ones only beside paths, doors and decks: five blades, at most 10 triangles, 0.6 to 1 m high, `grass_b`.
- Hanging plants: two flat greens and ink, like any model.

## Budget for one island

|Part|Near|Beyond 750 m|
|---|---|---|
|Rock|70,000|13,000|
|Outline|the same again|none|
|Lip and tufts|6,000|none|

Extra draws: one for the outline, one for the lip, one for the tufts. The limit of 800,000 triangles and 150 draws in a picture stays.

## Do not

- Add noise, stains or soft gradients to rock or grass.
- Use pictures on rock.
- Change `land_blocks.gdshaderinc` or `land_blocks.gd` alone: they must stay equal.
