# Marks of a fight: open, hit, fall, bolts, slip, dust

By `effects`, 2026-12-25. Pictures: `marks.png` (open, hits, fall, slip; kites still in the old size), `marks-2.png`: a bolt aimed 4 m beside him hits (rows 1, 2); one 5.3 m beside misses (3); landing in flight 1 (4); slip, his bolt from in front, a hit at 200 m (5); the cloud takes him (6). The red head cut off in row 5 is repaired since, seen on a bench.

**Files** in `kitewake/look/effects/`: `marks`, `bolts`, `bolt`, `streaks`, `cloud_top`. Made in code.

Mark | Tells the player
---|---
White strokes that point at him | He is open: hit him now
Star and scraps of his cloth | A hit, here. Bigger: he was open
Burst, then scraps above him | He falls
Ring of white balls | The cloud sea took him
Slim gold drop, big red drop | Yours or a friend's; a rival's, which swells on its last 100 m
Long thin white strokes | You jumped aside
Balls of dust on both sides | You touched or left a deck

## Bolts end on the cloth

The rule counts a hit up to 4.5 m beside a rival, more with "Kinder aim". A bolt that will hit bends in its last 0.18 s and is on the wing when the hit is told. The rule does not change. A miss flies straight.

## Timing, seconds

What | Full motion | Less motion
---|---|---
Open: strokes close in / move / leave | 0.16 / 2.5 times a second / 0.12 | same / still / same
Star | grows 0.05, lasts 0.17, strong 0.22 | does not grow
Scraps of a hit | 9, for 1.2 to 1.9 | 5, no spin
Falling: one scrap every | 0.2, for up to 9 | 0.5
Splash | 9 balls, 1.0 to 1.5, larger and up to 2.5 far away | 4, do not fly
Dust | 3 times 4 balls, 0.55 to 0.95 | 4 balls that only stay beside you
Slip | 0.5, gone by 0.85 | same



## Checks

Check | Result
---|---
Effects checks of the project | PASS, 4 of 4
No red pennant or bolt on a friend | PASS; fails with the old file, as it should
Bolts at 120 and 200 m by the real rule, up to 4.3 m beside | PASS, 6 of 6 end on the wing
The same, 5.3 and 6 m beside | PASS, 4 of 4 miss, not bent
Fight in flight 3, landing in flight 1 (also less motion), splash, his bolt from in front, marks at 120, 200, 260 m | PASS by eye
Open strokes on white, blue, dark, on a bench | PASS by eye
Draws in the lower street, flight 2 | 2 for all marks and bolts
"Kinder aim"; hits, fall and splash with less motion | NOT_RUN
Frame time on a player's computer | NOT_RUN
