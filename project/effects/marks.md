# Marks of a fight: open, hit, fall, bolts, slip, dust

By `effects`, 2026-12-25. Picture: `marks.png`. Rows: before; now; now in grey; Barnaby falls; a slip.

**Files:** in `kitewake/look/effects/`: `marks.gd` and `.gdshader` (new, replaces `scraps`), `bolts.gd`, `bolt.gdshader`, `streaks.gdshader`. All made in code for this project.

| Mark | Tells the player |
|---|---|
| White strokes that point at him | He is open: hit him now |
| Star and scraps | Cloth was hit, here. A bigger star: he was open |
| Burst, then scraps hanging above him | He falls. Then his bell |
| Slim gold drop, big red drop | Your bolt, his bolt |
| Long white strokes | You jumped aside |
| Balls of dust | You touched or left a deck |

## Timing, seconds

| | Full motion | Less motion |
|---|---|---|
| Open: strokes close in when he comes into view | 0.16 | same |
| Open: strokes move in and out | 2.5 times a second | stand still |
| Open ends: strokes leave | 0.12 | same |
| Star | grows 0.05, lasts 0.17, strong 0.22 | does not grow |
| Scraps of a hit | 9, for 1.2 to 1.9 | 5, no spin |
| Falling: one scrap every | 0.2, for up to 9 | 0.5 |
| Splash in the cloud sea | 9 balls, 1.0 to 1.5 | 4, do not fly |
| Dust | 6 balls, 0.5 to 0.95 | 3, do not fly |
| Slip | 0.5, gone by 0.85 | same |

Nothing here flashes. The strokes move, their brightness does not change.

## Cost

All marks share one draw call, none while the air is empty. The old scraps took up to six. All bolts are one draw as before, now none when nobody shoots. A slip is one draw a kite, as before.

## Checks

| Check | Result |
|---|---|
| Effects checks of the project, last commit with these files | PASS, 3 of 3 |
| Open, hits, own bolts, fall, slip: rows of pictures from simulated fights in flight 3 | PASS by eye |
| Open without colour in the game | PASS by eye, third row |
| Open at 60, 120 and 250 m on white, sky and dark walls | PASS on a bench |
| His fall | Filmed with his kite weakened to 60, only to see it sooner |
| His red bolts from in front, splash, dust, less motion in the game | NOT_RUN |
| Frame time on a player's computer | NOT_RUN |

## Falls short

- The interface still draws four gold corners round an open rival. Strokes and corners say the same twice. Proposal to `ui`: keep the word, drop the corners.
- Scraps have the same two cloth colours for every kite. They should take the colours of the kite that was hit. Needs two colours from `art`.
