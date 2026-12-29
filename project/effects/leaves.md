# Falling leaves

By `effects`, 2026-12-25, without ink since 2026-12-29. **Message:** the air sinks here and takes your kite down. The opposite of `seeds.md`.

**Files:** `kitewake/look/effects/leaves.gd`, `leaves.gdshader`. No textures; all made in code for this project.

## The drawing

Rust-brown leaves with a stalk, two soft tones and a thin line of their own dark red-brown rock down, tip first. Between them fall strokes of blue air, thick below, their thin end lost above. They are light on one side and slate-blue on the other, with soft edges and no line; they bend a little and are never longer than a tenth of the picture is high. Seeds are the reverse: gold, upright, thick end above. So shape and direction tell them apart without colour. In the lowest third leaves and strokes turn outward, as falling air does near the ground. Far away both keep a least size in pixels.

## Timing

All read game time; nothing starts or ends, it flows.

| | Full motion | Less motion |
|---|---|---|
| Fall | as fast as the air (6 m/s as a rule); leaves 15% more or less | half |
| One rock, left and right | 2.9 to 4.2 s | twice as long, a third as wide |
| Air comes or goes (`there`) | one after the other | same |
| Round the camera | fades in and out in about a second | same |

## Hooks

- Environment, `sky/sky.gd`, case "sink": `LeavesLook.sinking(middle, box, fall)` , done.
- Round the camera: `effects.gd`, done.

## Checks

| Check | Result |
|---|---|
| New look, `leaves-painted.png`: before sky, cloud and rock at 100 and 300 m, 8:00 and 19:00, and in flight 17 | PASS by eye; the strokes are a little fainter than with ink |
| Ink version: dive of flight 1 through the sinking air, as a row over time, `leaves.png` | PASS by eye, private copy with the hook, first four pictures |
| The same with less motion | PASS by eye, next two: leaves hang still, tip down |
| The same without colour, beside the seeds | PASS by eye, one picture |
| White, pale and dark wall beside a column of seeds, 600 and 200 m | PASS on a bench |
| Cost | One draw for each place and one round the camera, as before. At most 115 leaves and 18 strokes, 1,094 triangles; before, up to 1,100 leaves |
| Developer check | PASS, 3 of 3. It does not judge the look |
| Evening and night, flights 6 and 16 or wherever else air sinks, frame time on a player's computer | NOT_RUN |
