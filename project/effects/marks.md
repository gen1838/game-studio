# Marks of a fight: open, hit, fall, bolts, slip, dust

By `effects`, 2026-12-25. Pictures: `marks.png` (open, hits, fall, slip; kites still in the old size), `marks-2.png` (a bolt aimed 4 m beside him hits; one 5.3 m beside misses; landing in flight 1).

**Files:** in `kitewake/look/effects/`: `marks.gd` and `.gdshader`, `bolts.gd`, `bolt.gdshader`, `streaks.gd` and `.gdshader`, `cloud_top.gd`. All made in code for this project.

| Mark | Tells the player |
|---|---|
| White strokes that point at him | He is open: hit him now |
| Star and scraps in his cloth's colours | Cloth was hit, here. A bigger star: he was open |
| Burst, then scraps hanging above him | He falls. Then his bell |
| Ring of white balls | The cloud sea took him |
| Slim gold drop, big red drop | Your bolt, his bolt |
| Long white strokes | You jumped aside |
| Balls of dust on both sides | You touched or left a deck |

## Bolts end on the cloth

The rule counts a hit up to 4.5 m beside a rival, more with "Kinder aim". A bolt that will hit bends in its last 0.18 s and is on the wing when the hit is told. It asks `bolt_marks()` and `bolt_reach()` of the kite that shot, as the rule does. Rule and time do not change. A miss flies straight.

## Timing, seconds

| | Full motion | Less motion |
|---|---|---|
| Open: strokes close in / move / leave | 0.16 / 2.5 times a second / 0.12 | same / still / same |
| Star | grows 0.05, lasts 0.17, strong 0.22 | does not grow |
| Scraps of a hit | 9, for 1.2 to 1.9 | 5, no spin |
| Falling: one scrap every | 0.2, for up to 9 | 0.5 |
| Splash | 9 balls, 1.0 to 1.5 | 4, do not fly |
| Dust | 3 times 4 balls, 0.55 to 0.95 | 4 balls that only stay beside you |
| Slip | 0.5, gone by 0.85 | same |

Nothing flashes.

## Checks

| Check | Result |
|---|---|
| Effects checks of the project | PASS, 3 of 3 |
| Bolts at 120 and 200 m, by the real rule: aimed at the middle, 4.1 and 4.3 m beside | PASS, 6 of 6 hit, drawn at an even pace up to the wing |
| The same, 5.3 and 6 m beside | PASS, 4 of 4 miss, not bent at all |
| Landing in flight 1 | PASS by eye |
| Open, hits, fall, slip in simulated fights in flight 3; open also without colour | PASS by eye, kites in the old size |
| Lower street of flight 2, one rival open, one falling, bolts in the air | Marks and bolts add 2 draws |
| Splash where the drawn cloud begins; his red bolts from in front; less motion in the game; "Kinder aim"; marks on the smaller kites at 120, 200 and 260 m in a flight | NOT_RUN |
| Frame time on a player's computer | NOT_RUN |
