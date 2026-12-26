# The great bell of Halfloaf

By `effects`, 2026-12-26. Picture `great-bell.png`: clear air after 0.2, 0.5, 1, 1.8, 3 and 4.2 s; in cloud after 0.5 and 1.8 s; less motion after 0.5, 1, 1.8 and 3 s. The tower is not in these pictures: it does not stand in the game yet.

**Files** in `kitewake/look/effects/`: `bell_glow`, `cloud_light`, `marks` (steam).

## What it tells

Maud rings: home is that way. Three pairs of open strokes, orange and cream with ink, leave the bell slowly. The cloud lights up in apricot from the same side. It is not the gold of lift. The player keeps his own colours.

## Calls

`Effects.great_bell(place)` in the frame in which the hammer touches (`GreatHammer.BLOW_AT`), with the sound. `place` is the middle of the bell in the world: 9.1 m above the ground under it.

`Effects.steam_puff(place, strength)` at the boiler's chimney, `[8.68, 8.03, -0.12]` from the tower's origin: strength 1 at the blow, 0.3 while the hammer is drawn back.

Outside a flight both do nothing.

## Timing, seconds

What | Full motion | Less motion
---|---|---
Strokes | grow for 5, thin out from the middle on | same
Light in the cloud | height at 0.7, gone at 5.5 | height at 1.8, at most 0.6 as strong
Steam | 5 balls, 0.6 to 1.6 | 2 balls that hardly move

The strokes are never smaller than 15 degrees and never wider than 35. One swelling for each stroke, no flicker.

## Checks

Check | Result
---|---
One stroke for each call, all of it gone after 6 s | PASS
Clear air ahead, behind him, in cloud, at the game's camera | PASS by eye
Less motion | PASS by eye
New ways of drawing in flight | PASS for these, in a private check
The weak puff | NOT_RUN: not yet seen
With the tower, hammer and sound together | NOT_RUN
At night, in a storm | NOT_RUN
Frame time on a player's computer | NOT_RUN

## Falls short

The light has two flat tones with a drawn border, but the border shows only when it is close. In the clear air it reads as a soft glow. It shall be judged again with the tower in the picture.
