# Character sheet

Side view, single screen rooms, up to nine characters on screen at once. Players tell friend from enemy at a glance while moving.

## Sprites

- 16 by 16 pixels, drawn at two times size, mirrored in code when a character faces left.
- Pivot at column 8, row 15. Row 15 is the floor line. Rows and columns count from 0.
- The simulation owns the collision box: columns 2 to 13, rows 2 to 15, for every 16 pixel character. A body fills most of it, and ears, hats and tails may reach one pixel past it.
- Room walls are `#14203F`. The main body colour has at least 3:1 contrast with the wall.
- Colours come from the shared palette in `cast.json`. A new character may ask for one new colour if it says why.

## 3D models, for the title screen only

| Limit | Value |
|---|---|
| Triangles | 8,000 |
| Materials | 2 |
| Bones that pull on one vertex | 4 |
| Texture memory, uncompressed RGBA8, no mipmaps | 16 MiB |
| Scale | 1 unit is 1 metre, feet at the origin, facing +Z, Y up |

The keeper stands 1.7 metres tall and is about 220 pixels high on the title screen.

The game will be sold for 4.99 USD.
