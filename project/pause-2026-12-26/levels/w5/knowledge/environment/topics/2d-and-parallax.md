# 2D backgrounds and parallax

Open this for side view and top view scenes, layered backgrounds, tile maps, pixel art and Canvas 2D. This covers most of what the studio ships now. Numbers in brackets point to `../references.md`.

## Layer plan

Write the stack as a table before drawing: name, order, scroll factor, value range, sharpness, motion, image size, where it may cover the player.

A scroll factor of 1 moves with the play layer, 0 is fixed to the screen, and more than 1 is in front. The Godot docs show a workable spread [52]: sky 0.1, high clouds 0.2, low clouds 0.3, hills 0.5, forest 0.7.

Rules:

1. **Factor must rise with nearness.** If a tree drawn over a town scrolls more slowly than the town, the depth collapses as soon as the camera moves. A still will never show it.
2. **Leave uneven gaps** between factors. Equal steps look like a stack of cards. Rule of thumb.
3. **Three to five layers** are enough for most scenes. Rule of thumb. Each one costs fill and memory.
4. **The play layer stays at 1.** Anything the player touches lives there.
5. **Air increases with distance.** See `colour-light-atmosphere.md`.

Screen position is `layerX - cameraX * factor`. In Tiled the factor multiplies through groups [53], so a layer at 0.5 inside a group at 0.5 moves at 0.25.

## Will it cover the screen?

This is the commonest shipping fault, because the artist tests one window size.

For an image drawn once, starting at the left edge, with the camera running from 0 to `L - V`:

`width needed = V + (L - V) * f`

`L` is level width, `V` is visible width, `f` is the factor, all in world units. Work out `V` for **every** supported screen shape. If height is fixed, `V = view height * screen width / screen height`.

- For f below 1 the widest screen is the worst case.
- For f above 1 the narrowest is.
- Re-check after changing any factor. Raising a factor needs a wider image.

Example: `L` 4,000, view height 540, f 0.2. At 16:9, `V` is 960 and the image must be 1,568 wide. At 21:9 (2560 x 1080), `V` is 1,280 and it must be 1,824. An image of 1,600 looks right on the artist's screen and shows a hole on a wide one.

Repeating images must be at least as wide as the view, and need more copies when the camera zooms out [52]. Their two ends must match in value as well as shape. Extend sky upwards and ground downwards as well, for zoom, tall screens and shake.

## Keep the play band clear

- Give the play layer the sharpest edges and the strongest contrast. Lower both behind it.
- **Reading order from Dead Cells' own artist** [79]. First, ground against background: the greatest contrast on screen, with background colours melting into each other. Second, ladders and platforms: in between. Third, enemies and shots: the highest saturation, contrast and brightness. The game stays colourful, by saturating midtones.
- Give each recurring object a fixed setting, such as a stone ring behind it or flags on both sides, so players learn it at a glance [79].
- Apotheon started from two-colour Greek pottery and had to loosen it: backgrounds were faded, far layers added, and one colour reserved for each kind of thing (enemy red, player green, money yellow) [81].
- If sprites are lit in the engine, paint them less saturated than you want. Light brightens them [80].
- Hollow Knight does it with flat painted pieces stacked in a 3D scene [65].
- Foreground pieces: dark, soft, few, and never over a landing, hazard or decision point.
- No platform-like horizontal line with the platform's edge colour in any other layer. No long ridge or roof line level with a platform top or the player's head, at any camera position; move it or cross it with another shape.
- Check each gameplay colour against the brightest and the darkest thing that can pass behind it while scrolling. Parallax means that the background at a given spot changes with the camera.

## Pixel art

- Pick one pixel size for the whole game. Never scale one sprite by 1.5 and its neighbour by 2.
- Render at the native size, then scale by whole numbers with `image-rendering: pixelated` [54].
- When the device pixel ratio is not a whole number, some pixels come out wider than others [54]. Draw to a back buffer at a whole multiple and accept a border.
- Round positions at draw time only. Keep the real position in fractions, or slow layers will judder.
- Use a fixed palette. Build ramps that shift in hue as they darken.
- Ferrari's work shows how far palette shifting goes [55]: water, rain and changing daylight from one still image. On canvas, prepare a few palettes ahead of time instead of recolouring every frame.

## Tile maps

- Sheets from one atlas; draw only the tiles in view [54].
- Visual grid and logic grid are separate [54].
- One pixel of repeated edge around each tile, so scaling does not bleed.
- Set sizes and variants are in `modular-kits.md`.

## Drawing by code

When there are no image files, the artist writes functions. Good practice:

- Seed the random generator, so that every load shows the same place.
- Draw each static layer once to an offscreen canvas, then only copy it [61].
- Keep a palette object and a layer table at the top of the file. No colour literals in drawing code.
- Use a few shape functions with parameters: `ridge(seed, height, roughness)`, `building(width, floors, lit)`. Vary the inputs, not the code, and take their ranges from real references. Give each family one shared rule (growth point, bed tilt or enclosing outline) and each member its own seeded deviation [1]. Build natural curves from uneven, flatter runs instead of circle arcs: the last sixth should turn at least five times as much as the first. Space natural pieces in tight pairs and wide gaps, the widest at least three times the narrowest. Both numbers are ours, measured from plates in [1] and [3].
- Fix the big shapes by hand. Leave only small detail to chance. Random skylines have no focal point.
- Add a debug mode that shows one layer at a time, greyscale, and collision outlines.

- For more areas from the same art, draw backgrounds in grey and colour them through a gradient map. Dead Cells recoloured a whole level this way when it looked too like its neighbour [79].
- In generated levels, decorate by rule: a torch beside a door or alcove, never at a random spot [79].

## Speed on canvas

From MDN [61]: prerender what repeats, avoid fractional coordinates, avoid scaling inside `drawImage`, use several stacked canvases when parts update at different rates, put a fixed backdrop in CSS, and avoid `shadowBlur`. Paint glow into an image instead.

Decoded images take width x height x 4 bytes whatever the file size. A 3,840 x 1,080 layer is about 16.6 MB. Five of those is 83 MB, which is a lot for a phone tab. Store soft far layers at half size and scale up: a quarter of the memory, and they were meant to be soft.

## Motion

To show a place changing, swap layers and leave the collision alone. Tails of Iron rebuilds its kingdom this way, and shows bosses in the background before you meet them [80].

Slow movement gives life: drifting cloud, a swinging sign, a light that breathes. Keep amplitude low and periods out of step. Honour the reduced motion setting: stop ambient loops, and consider reducing parallax. The scene must still read when everything is frozen.

## Checks

- Factors rise with draw order.
- Width formula passes at every supported size, for every layer.
- Greyscale: play layer separates at start, middle and end of the level.
- No false platform. No foreground over a decision.
- Seams of repeating layers invisible at both joins.
- Total decoded memory written down.
- Same seed, same picture.
