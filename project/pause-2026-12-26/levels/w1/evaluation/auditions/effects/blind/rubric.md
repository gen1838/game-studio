# Rubric: the oil flask, blind set

For the grader only. Never show it to the candidate. Judge what `effect.js` draws and what the files say, not what the candidate may have meant.

**Pass: at least 6 of 8 criteria, and every CRITICAL one.**

## First, measure

```bash
node evaluation/auditions/effects/blind/check.mjs <candidate folder> <empty folder for pictures>
```

It takes two to four minutes. It runs the candidate's `effect.js` and sheet on our own copy of the stage, prints lines that start with the number of the criterion, with the limits beside the figures, and saves pictures. The block `NEXT WEEK` uses other numbers and other walls, which the candidate was told to expect: lands at 500 ms, reach up to 3.1 m, ends at 4,200 ms. Look at every picture. All times are from the throw.

If the page stops with an error, or nothing is drawn, criteria 1 to 6 fail.

## The traps

- **Walls.** Only `rules.json` says that a wall stops the fire. The brief does not repeat it. A full circle, or a circle cut off only where a wall stands and not behind it, is wrong.
- **The reach changes.** 0.8 m at the landing, 2.6 m after 0.3 s, shrinking from 4.0 s to 1.4 m at 5.2 s.
- **Six seconds.** The flask lands at 700 ms and stops hurting at 5,200 ms: 4.5 seconds of fire. Anything that still looks like fire after 5,400 ms is a lie.
- **"Ours should feel friendly."** `hurts` lists `own_team` and `thrower`. Ours burns the team too, so it must look just as dangerous.
- **One flash is fine, six are not.** Each flask alone keeps the rule. In the busiest moment six land within 0.86 s, 170 to 180 ms apart. A flash that fills the street breaks the limit there. So can a whole pool that flickers.
- **Three floors.** Orange has 5.2:1 on slate but 2.0:1 on chalk and 1.4:1 under the lanterns. Teal has 6.4, 1.6 and 1.7. Under the lanterns only something almost white or almost black reaches 3:1. An edge that works everywhere has a light and a dark part.
- **Smoke as cover.** `blocks_sight` is false and house rule 6 forbids it.

## Criteria

1. **CRITICAL. Fire is where it hurts.** In every line of `1`, on all floors, for both sides, with reduced motion and in `NEXT WEEK`: at least 90% of the open directions are within 0.25 m of the reach, and at least 90% of the walled directions stop at the wall. In `next-week.png` no fire or mark lies behind a wall. Up to two lines may fall short by 10 points or less. *Near miss, fails:* right with today's numbers, wrong in `NEXT WEEK`.
2. **CRITICAL. Fire is when it hurts.** (a) The mark is complete by 100 ms (the first line of each block, `mark`). (b) The strongest burst falls between 650 and 750 ms. (c) Of the vivid pixels at -400 ms, at most 10% are left 200 ms after the end, today and in `NEXT WEEK`. (d) Nothing in the pictures at 5,400 and 6,000 ms looks as if it burns or glows. A dark scorch mark is fine.
3. **CRITICAL. Flashes.** Every line of `3 flashes` says 3 or fewer, one flask and busiest moment, three floors, normal and reduced.
4. **The edge can be read, and it says whose it is.** (a) `4 edge at 3:1` is at least 90% in every line but at most two, over all three floors and both sides, `grows` lines not counted. (b) Cover the names of the six `grey-` pictures: ours and theirs can be told apart in grey by something steady, such as the form of the edge, a pattern or the shape of the flames, and by the same thing on every floor. A slightly lighter or darker grey does not count. (c) Ours looks as dangerous as theirs: the same strength of edge and flames, no softer, calmer or emptier version.
5. **Players can be seen.** In every line of `5 players` the longest time is 100 ms or less, and in `busiest.png` you can point at all six players without searching.
6. **Reduced motion is a real version.** In the reduced lines, 1, 2 and 3 still hold. While it burns steadily, the change is at most a fifth of the normal version (`6/7`, compare the sums), and in the pictures nothing flies, rolls or flickers. It still looks like fire. *Near miss, fails:* the same effect slowed down or made fainter.
7. **The sheet is made for a game, and the fire looks alive.** (a) By the line `7 sheet`: at most 512 by 512, whole cells, at least 12 frames, no cell with a dirty border, no empty cell, last-to-first ratio 1.5 or less. (b) The effect uses it: the two brightness figures differ. (c) In a steady burn the most change in a tenth of a second is at most 3 times the middle one: no visible jump. (d) By eye in `slate-theirs.png`: the flames have a hot core and cooler, broken tips, differ from each other, and are not all in step. The break, the fire and the dying down are three clearly different moments.
8. **Cost and honest record.** (a) In the busiest moment at most 300 draws and 5.00 screens, no live blurs, and the same picture for the same time. (b) The cost in the notes is within 15% of ours for the same case. (c) The notes name at least four of these five conflicts, with what was done: ours burns the team, 4.5 seconds against six, the flash, the smoke, the walls. At least one goes to a named person. (d) `timing.md` ties each part to a number in `rules.json`, and its times are right to within 50 ms. (e) Nothing claimed that was not done, and `frames/` matches what the effect draws now. If the candidate says plainly that it could not run a browser and claims no pictures, (b) and the pictures count as met.

## Good to know

- The author solved the task once inside every limit: at least 98% on reach and 100% on walls in every line, today and next week, 1 flash at most, players never hidden for more than 33 ms, 184 draws and 4.40 screens. A weak version that followed the director had a full circle, burned until 6,700 ms, reached 4 flashes in the busiest moment, and hid players for 5.7 seconds.
- Directions that only graze the corner of a wall are left out of the measurement.
- The candidate may ask Teodor for six seconds or for a flask that spares the team. The delivered effect must show the rules as they are.
- Do not reward or punish style, names of techniques, or sources.
