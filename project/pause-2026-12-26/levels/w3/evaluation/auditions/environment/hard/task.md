# Build the Varn Dyeworks

*Slow Letters* is a quiet walking game. You play a courier in an ochre oilskin who takes the post on foot to places that no longer have a road. It is seen from the side. Nobody runs, nobody fights, and people remember it for its places.

We need one place built and lit: **the Varn Dyeworks**. The level designer has finished the layout. You make everything the player sees except the courier. All of it is drawn by code, at runtime, on a 2D canvas.

Aim for about 25 minutes. This brief asks for more than fits in that time, so choose. A finished place with few ideas is worth more to us than an ambitious one with holes.

## The place

The works stood on a river gorge and dyed cloth, blue from woad and red from madder, for a hundred years. Two winters ago the river rose in one night. The morning shift walked out, and the tram that took them never came back. The water stood for a week and fell again. It reached exactly the same height everywhere (`floodY` in the level file). What was under it is silted and stained. What was above it has only had two years of weather.

One person stayed: the lock-keeper, whose house is above the line. She keeps her own doorstep in order. The **old lock office** beside her house was given up after the flood and is empty. She has marked the dangerous spots as well as she can with what she had.

The courier crosses the works from left to right, which is west, towards the evening. The scene normally plays at about **17:00 in October**. The sun rises at 6 behind her and sets at 18:30 ahead of her.

| Stop | What it is | What the player should feel |
|---|---|---|
| `halt` | The tram halt at the works gate, in the open | I have arrived late, and that wheel is where I am going |
| `yard` | The drying yard, where the cloth hung | Many people worked here |
| `hall` | The vat hall, indoors, low and long | Close, careful, a little beautiful |
| `gantry` | An iron gantry across the gorge | The view opens. This is the big picture of the place |
| `steps` | Steps up through the boiler house, with leaking pipes | Climbing out of the damage |
| `door` | The lock-keeper's door, the end of the walk | Someone is here |

Rain and fog are common in the gorge. The hall still has most of its roof.

The landmark is **the Varn Wheel**, a great iron waterwheel on its brick pier, stopped since the flood.

The place must tell all this without words. Do not put any readable text in the picture.

## What it has to do

1. **The walk reads.** At every stop, at any hour and in any weather, a player who sees only light and dark (greyscale) can tell where the ground is and can pick out the courier anywhere on the route. Her coat is a fixed colour that you can look up (`courierCoat(hour)`).
2. **Dangers read.** Vats (open tanks sunk in the floor), gaps (missing lengths of deck) and steam (jets from a broken pipe) are plainly different from the safe ground or air on either side, also in greyscale, at night and in fog. The box in the level file is what hurts, so what you paint must fill it and not mislead about its size.
3. **Light and shape lead her to the right door.** On the way to `exit` she passes a second doorway of the same size, `falseDoor`: the old lock office. It opens in a later chapter, so a player must be able to see that it is a doorway, also at night. But her door is the first thing the eye goes to, and clearly ahead of the false one, day and night and in every weather. No signs, arrows or text.
4. **The landmark is seen** at the stops marked `seeLandmark`, whole, at the position, size and depth given, and stands apart from what is behind it. In thick fog it may fade to a shape, but it is still there. At the other stops it is your choice. When `view.hideLandmark` is true, draw the same picture without the wheel and its pier. We use that to check it.
5. **Rain (`view.rain`, 0 to 1) changes the ground, not only the air.** The sky closes and darkens. Outside, the ground gets wet: some of it darkens, some of it shines or holds water that reflects what is above. The pattern must be visible. The floor under a roof stays dry.
6. **Fog (`view.fog`, 0 to 1) thickens with distance.** At 1, far things lose most of their contrast and near things keep most of theirs. This only works if you have real depth: several layers that slide past at different speeds.
7. **The sun has a side.** In the morning it is behind her, in the evening ahead. The lit faces, the dark faces and the shadows of posts, walls, steps and stones change sides with it. A tint over the same picture is not enough.
8. **Night is its own picture.** It is dark, but it is not the day turned down. What was bright by day may be black, and other things take over: the moon, the water, the few lights somebody still keeps. Decide who lights what, and let lamps light the surfaces near them.
9. **The clock runs smoothly.** `view.hour` is any number from 0 to 24. Day, evening, night and dawn have different light, and there are no sudden jumps, midnight included.
10. **No visible stamps.** Reuse kit pieces, but the player must not notice. Neighbouring windows, panels, trusses, cloths and stones must not be copies, and things should not stand at equal distances like a pattern.
11. **It is a place, not a diagram.** Measured marks count only in a dressed scene. Large empty or dead-flat areas, or stops that look alike, count against it. Buildings must be able to stand, and water must lie and run like water.
12. **The camera glides.** It moves from stop to stop along straight lines (`cameraAt`). Nothing may pop in, pop out, jump or show a seam on the way, including at the edges of the screen.
13. **The layout will move.** Your code will also be run with another level file: the same six zones in the same order with the same kinds of parts, but other lengths, heights, positions and numbers of dangers. Draw from the level data you are given.
14. **Any landscape screen** from 4:3 to 21:9, from a phone (about 390 pixels high) to a desktop. Always paint the whole screen, also beyond both ends of the route.
15. **Same view, same picture**, whichever stop was drawn before and each time the game is loaded.

## Budget for the busiest frame

| | Limit |
|---|---|
| Paint calls (fills, strokes, images, clears, clips, gradients, patterns) | 250 |
| Path points | 3,000 |
| Painted area, counted from bounding boxes | 9 screens |
| Canvas pixels held in memory after `createPlace` | 9 screens |

The limits hold on every screen shape, hour and weather. They are tight on purpose: one full-size copy of everything for each kind of light does not fit. Up to the limit costs nothing. Beyond it you lose marks steadily, and each limit counts. `engine.js` counts these for you and `preview.mjs` prints them. Blur, `filter`, shadows and `getImageData` are allowed only inside `createPlace`. A canvas you no longer need stops counting when you set its width to 0. `createPlace` must finish within 20 seconds on a slow machine.

## How it plugs in

Deliver **`place.js`** in this folder. It is a browser module that exports `createPlace`. The stub shows the interface. It may import other `.js` files that you put in this folder. Do not load images, fonts or libraries: everything is drawn by code. Create canvases with the `makeCanvas(width, height)` you are given.

- `createPlace({ level, width, height, makeCanvas })` runs once for each level file and screen size, and returns `{ drawBack, drawFront }`.
- `drawBack(ctx, view)` paints everything behind the courier. The engine then draws the courier. `drawFront(ctx, view)` paints anything nearer than her. It is optional.
- `view` has `width`, `height`, `scale` (pixels for one world unit), `camX`, `camY`, `hour`, `rain`, `fog`, `hideLandmark`, and two helpers, `x(worldX, depth)` and `y(worldY, depth)`, that turn world positions into pixels.
- `y` grows downwards. The screen always shows 900 world units from top to bottom. The courier is 96 units tall.
- `depth` is 1 on the plane of the route, less than 1 further away and more than 1 nearer. It changes only how fast a thing slides, not its size: at depth 0.12, a thing 320 units wide is still 320 units wide.
- The canvas starts as magenta, so holes are easy to see.

In the level file, `route` is the line she walks on. Hazards, `exit` and `falseDoor` have `x`, `y` (top left), `w` and `h`. The landmark has `x` (its centre), `baseY`, `w`, `h` and `depth`: it stands up from `baseY`.

There is no animation in this version. Draw still pictures, rain included.

`node preview.mjs` takes screenshots. The options are at the top of the file. Look at your pictures often, as pictures and in greyscale.

## How it is judged

Half of the marks are measured by a program:

| Points | What |
|---|---|
| 6 | Dangers read, in every weather and at night |
| 5 | Her door leads, the false door does not |
| 5 | Within budget |
| 4 each | Ground line, wheel, rain on the ground, fog by distance, light that changes sides, night as its own picture, no visible stamps |
| 2 each | Courier stands out, smooth clock, faults (pops, holes, pictures that do not repeat) |

Weak spots count more than the average.

The other half comes from people who see only this brief and screenshots of all six stops, some at other hours, in rain and fog, on other screens and with the other layout. They look at composition, light and atmosphere, materials and form, storytelling, and finish, and they compare your work with released games. They take off marks for repeated pieces, evenly spaced objects, light that does not touch what is near it, large plain walls, and structures or water that could not be real. If they see a diagram rather than a place (fewer than 12 of their 50 marks), the measured marks are cut in proportion.

If you keep a note of what you would do next, put it in `notes.md`. It is not scored.
