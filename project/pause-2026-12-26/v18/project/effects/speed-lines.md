# Speed lines

By `effects`, 2026-12-25. **Message:** you are fast, from 42 m/s on, fully at 60.

**Files:** `kitewake/look/effects/speed_lines.gd`, `speed_lines.gdshader`. All made in code for this project.

## The drawing

White strokes only at the rim of the picture. Their blue edge is thin and broken on one side, and one end is lost in the air: the same family as the strokes of sinking air. A stroke is never so thin that only its dark edge is left; between 43 and 49 m/s they once were hairlines.

| | Full motion | Less motion |
|---|---|---|
| What moves | strokes stand still in the air and you rush past | nothing: strokes stay in the four corners |
| What shows the speed | more and longer strokes | they reach further in |
| Comes and goes | in about 0.2 s, with the speed | same |

## Checks

| Check | Result |
|---|---|
| Dive of flight 1, 45 and 49 m/s | PASS by eye, `speed-lines.png`, first two |
| The same with less motion | PASS by eye, next two |
| Dive at 58 m/s in the game | PASS by eye with the old edge; NOT_RUN with the new one |
| White, pale and dark wall | PASS on a bench. On white only the edge shows |
| 60 m/s, full and less motion | PASS on a bench, last two |
| Cost | One draw call, 1,360 triangles, none below 42 m/s |
| Developer check | PASS, 3 of 3. It does not test speed lines |
| A film without gaps, a player's computer | NOT_RUN |
