# The thrown line and the mirror's glint

By `effects`, 2026-12-26. Picture `line.png`: thrown, 0.05, 0.3 and 0.65 s (1 to 3); a caught box, then hanging below him (4, 5); less motion (6); the glint at 60 and 200 m (7, 8). The box stands for a crate.

**Files** in `kitewake/look/effects/`: `line.gd`, `line.gdshader`; the glint is in `marks`.

## The line

It flies out in a wide bow to his right, so that his body does not hide it, and comes in by itself: you threw. It snaps tight and hangs on the crate: you have it.

What | Seconds
---|---
Flies out, 8 m | 0.16
Stays out, as long as it can catch | until 0.5
Comes in | 0.35
Caught: trembles | about 0.5, then a slight bow

- Nobody calls it. It answers `line_thrown` and `line_caught`.
- Whoever makes a crate puts its node into the group `crates`, with its origin in the middle of the box. The line ends 0.65 m above that, on the lid.
- It holds its crate as long as the node lives. A second crate gets a line of its own.
- A thing in `crates` that hangs beside him from the start gets the meta `tied`: a Vector3, where the rope ends, from its origin. It then has a rope without a throw, and no hook.
- Without a crate it flies straight ahead.
- Less motion: no waves, no trembling.
- One draw for each line, none while it is in.

## The glint

A white star with four points on her kite, 0.7 s, one second before Vesna looks back (`mirror_glints`). You see it only from the side her mirror faces. White, not red: it shows her habit, not an attack. One flash in 8 s. Never smaller than 64 pixels each way from its middle, at 1080 lines, with her kite dark in front of it. Its place on the kite is a guess until her model has a mirror.

## Checks

Check | Result
---|---
Line goes out, comes in, holds a crate, ends with it; the second crate | PASS
One glint for each signal, none from the other side | PASS
Both at the game's camera on clear sky | PASS by eye; the first version failed: thin, hidden, the glint too small
Less motion | PASS by eye
New ways of drawing in flight | PASS for these, in a private check
New look, without ink (29 December), picture `fire-line-painted.png`: thrown and caught, 8:00 and 21:00 | PASS by eye, private copy
In cloud | NOT_RUN
Flight 8: thrown and caught three times, two crates and the goose held at once | PASS by eye
Flight 16: the tied bell at 1, 3 and 30 s | PASS by eye; the first version failed: a hook stood out above the yoke
Vesna in flight 17 | NOT_RUN
Frame time on a player's computer | NOT_RUN
