# Materials and texturing

Open this when defining surfaces, setting texture size, building trim sheets or painting terrain. Numbers in brackets point to `../references.md`.

## What a material must say

In order: what it is, how old it is, how it was made. If a player cannot tell wood from metal at play distance, no fine detail will save it. In physically based rendering, roughness carries more of that than colour does, so make roughness first and check it with colour switched off. Rule of thumb.

## Safe values

Base colour is the colour without light. No painted shadows, no highlights [40]. The common metal and roughness setup needs these ranges:

| Property | Range | Source |
|---|---|---|
| Non-metal base colour, strict | 50 to 240 sRGB | [40] |
| Non-metal base colour, tolerant | 30 to 240 sRGB | [40] |
| Metal base colour | 170 to 255 sRGB | [40] |
| Metallic | 0 or 1, almost never between | [39] [40] |
| Common non-metal reflection, face on | 2 to 5 percent; 4 percent is the usual default | [41] |
| Polished metal reflection | about 70 to 100 percent | [41] |

Khronos notes that there is no settled agreement on exact limits [39]. Treat the tolerant range as a check, not a law. Stylised art may leave it on purpose; then every asset leaves it by the same amount.

Sample base colours published with Filament [40], useful as anchors:

| Surface | Hex | Surface | Hex |
|---|---|---|---|
| Coal | `#323232` | Sand | `#b1a884` |
| Mud | `#553d31` | Concrete | `#c0bfbb` |
| Wood | `#875c3c` | Iron | `#c4c6c6` |
| Vegetation | `#7b824e` | Gold | `#ffd891` |
| Brick | `#947d75` | Copper | `#f7bc9e` |

Note how pale and dull vegetation is. Most beginners paint it far too green and dark.

## Colour space

Base colour and emissive are sRGB. Normal, roughness, metallic, occlusion and height are linear data [39]. Marking a roughness map as sRGB is a common, silent error: everything comes out too shiny or too dull. Pack several grey maps into the channels of one image to save memory and samplers [59].

## Texel density

Texel density is how many texture pixels cover a metre. What matters is that things seen side by side carry a similar amount of information.

- First person: about 1,024 pixels per metre. Several artists name this figure (often written 10.24 px/cm) [95].
- Third person: no agreement. One artist gives 350 and another 512 [95]. Both are habits, not standards. Set yours from the next line.
- Work back from the screen. Object height in screen pixels at the closest normal view, divided by its height in metres, is all the density that can show. More is wasted.
- Keep it even. Break the rule on purpose for things seen very close, or lower it for backs, tops and undersides [39].
- In 2D the same law applies: do not mix assets painted at different scales. Doubled pixels next to single ones look like a mistake.

Worked example: a wall 4 m high at 512 pixels per metre needs 2,048 pixels. A tiling texture gives that by repeating; a unique one has to be 2,048 tall. This is why walls tile.

## Choosing the method

| Method | Use for | Cost |
|---|---|---|
| Tiling | Large plain surfaces | Repeats show |
| Trim sheet | Edges, beams, frames, pipes, kits | Planning before modelling |
| Unique | Hero objects, characters | Memory |
| Decals | Dirt, signs, damage, breaking repeats | Screen area, overdraw |
| Vertex or mask blend | Moss on stone, sand on road | Extra samples |

Default order for a building: tiling for the walls, one trim sheet for everything with an edge, decals for the story, a unique texture for one hero.

## Trim sheets

Insomniac used one standard trim layout across Sunset Overdrive's materials [44]. Horizontal strips run from very thin to tall, with one last row of small parts such as caps, bolts and vents. The normal map carries a 45 degree bevel along every strip edge, which makes low-poly corners look rounded. Because the layout never changes, a building swaps material with no new UVs. Each material also has a plain tiling version for the areas between edges.

To plan one:

1. List every edge type in the kit: thin lip, moulding, beam, plank, panel.
2. Give each a strip. Leave padding between strips so that smaller mip levels do not bleed.
3. Fix the layout. Write the pixel rows in a table.
4. Test the layout with a flat coloured sheet on the real kit before painting.

Weakness: bevel width is fixed by the sheet, so it looks wrong on objects of very different size.

## Large and small, kept apart

Frequency separation splits a surface into broad colour and fine detail [42]. Broad colour survives extreme shrinking: in O3DE's own test a 1,024 pixel version went to 64 with almost no visible loss, and 16 was still usable on terrain. The detail tiles and is shared by many areas.

In practice: one small unique colour map over the whole area, plus a few tiling detail textures. Big variety for little memory. It works in Canvas too: draw a small noise or stain image, scaled up, over a flat tile fill.

## Terrain

- Let slope and height choose the first pass of textures, and paint by hand only where the result fails [46].
- Paint broad areas in one material, then spray the edges [46].
- Blend materials with height, so that sand fills the cracks before covering the stones. This needs height maps centred at the middle value [46].
- Use few materials per area. Four is plenty. Rule of thumb. Blizzard artists give the reason: too many materials become noise. Their temple had two main ones and two for trims [93].
- The Witcher 3's painters set two materials at once, rock below and soil or snow above, and a slope limit chose between them. Blend sharply for sand, snow and grass, softly for mud [76].
- Look at it from the player's height. Repeats that shout from the air may be invisible from the ground, and the other way round.

## Stylised surfaces

Stylised does not mean less thought. It means choosing which facts to keep.

- Keep the large shape, one edge treatment and one kind of wear. Drop the rest.
- Merge small features into fewer, larger ones: four small nails become two fat ones [94]. Arkane's artists also removed fine noise and worked in medium-size detail [88].
- Decide how light is shown: painted into the texture or left to the engine. Do not mix.
- Valve painted world textures loosely, with visible brushwork and little fine noise, so characters stayed clear [63].
- Write the style as numbers: how many tones, edge width in pixels, contrast range, saturation range.

## Wear, in order

Base material, making marks, large colour variation, edge wear, cavity dirt, stains that run with gravity, dust on top, unique story damage. Turn each layer off once. If nobody misses it, delete it. Paint out edge wear that a generator put everywhere, and leave some parts calm [88]. For clean but used, change only the roughness [88]. See `nature-and-weathering.md` for where each belongs.

## Checks

- Base colour histogram inside the chosen range, no painted shadows.
- Metallic is black or white, apart from a thin blend at dirt edges.
- Data maps are marked linear.
- Density within about 20 percent between neighbours, exceptions listed. Rule of thumb.
- Tiling texture viewed at 4 x 4: no feature can be counted.
- Material can be named in greyscale at play distance.
- Every texture has a source and a permission in the asset register.
