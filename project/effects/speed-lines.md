# Speed lines

By `effects`, 2026-12-25. **Message:** you are fast, from 42 m/s on, fully at 60.

**Files:** `kitewake/look/effects/speed_lines.gd`, `speed_lines.gdshader`. All made in code for this project.

## The drawing

White strokes with a thin blue edge, pointed at both ends, only at the rim of the picture.

| | Full motion | Less motion |
|---|---|---|
| What moves | strokes stand still in the air and you rush past | nothing: strokes stay in the four corners |
| What shows the speed | more, longer, broader | they reach further in |
| Comes and goes | in about 0.2 s, with the speed | same |

## Checks

| Check | Result |
|---|---|
| Dive at 58 m/s in the game, flight 2 | PASS by eye, `speed-lines.png`, first two |
| White, pale and dark wall | PASS on a bench. On white only the edge shows |
| Less motion at 50 and 60 m/s, and 3 m further on at 60 | PASS on a bench, last three: the strokes are alike in the last two; only the wall comes nearer |
| Cost | One draw call, 1,360 triangles, none below 42 m/s |
| Developer check | PASS, 1 of 1. It does not test speed lines |
| Less motion in the game, look in motion, a player's computer | NOT_RUN |
