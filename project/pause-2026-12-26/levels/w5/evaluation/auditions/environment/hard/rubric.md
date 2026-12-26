# Rubric for the hard exam: environment artist

For the grader only. Do not show this file, `score.mjs`, `hidden/`, `reference/` or `naive/` to a candidate. Give the candidate `task.md` and the contents of `fixtures/`. Give the judges `task.md`, `judge.md` and the screenshots.

## Running it

`node score.mjs <candidate folder> --shots <dir>` prints up to **50 measured points** and saves twelve screenshots named by number and stop, with nothing about the maker in them. It takes 1 to 2 minutes on a quiet machine and up to 3 on a busy one. Run at most two at once. Set `DEBUG_SCORE=1` to see every view.

Three or more judges then give up to **50 points** with `judge.md`. Rename each folder of screenshots to a random code first. Use the median of the judges for each criterion, then add. Final score = judged + measured x min(1, judged / 12), which `--judged <n>` works out. `task.md` says this.

The scorer uses its own engine, a second layout (`hidden/level-b.json`), and hours, weather and screens that the candidate has not been told about.

| View | Layout | Screen | Hour | Weather |
|---|---|---|---|---|
| 1 | given | 1280x720 | 17:00 | clear |
| 2 | given | 844x390 | 6:30 | fog 0.5 |
| 3 | given | 1280x720 | 22:42 | rain 0.8 |
| 4 | hidden | 1024x768 | 12:12 | clear |
| 5 | hidden | 1720x720 | 19:06 | clear |
| 6 | hidden | 1280x720 | 9:42 | fog 1, rain 0.2 |

All six stops are measured in each view. A view that throws or hangs gives zero for every check in it.

## Measured half

Lightness is L*, the scale that matches how light or dark a thing looks. "Difference" is the difference of the averages minus a share of the spread, because a busy surface hides an edge. Dark hours ask for up to 28% less. For the first five parts, 40% is the average of all checks and 60% is the worst fifth. For rain, fog, sun, night and stamps, half is the average of the stops and half is the worst stop.

| Part | Points | What is measured | Zero to full |
|---|---|---|---|
| Ground line | 4 | Strip above the route against the lip or the body below it, every 70 units | Difference 5 to 26 |
| Courier | 2 | Her coat against a ring around her, less what the front layer covers | 6 to 32 |
| Dangers | 6 | The box against both sides, and each end against its own side | 5 to 30 |
| Right door | 5 | 35%: her door against its wall and its rank in the picture. 65%: how far it leads the false door, times whether the false door still reads as a doorway | Lead 1.3 to 3.2 times. False door against its wall 1 to 7 |
| Wheel | 4 | The pixels that vanish with `hideLandmark`: in the stated box, and apart from what is behind | 3 to 20, or 11 in fog |
| Rain | 4 | New pattern in the ground strip outside at 13:00, a floor in the hall that changes much less, a darker sky | Pattern 1.5 to 6. Inside against outside 1 to 0.5 |
| Fog | 4 | Contrast that slow (far) patches keep at fog 1, times what near patches keep. 40% of it also needs layers at several speeds | Far 0.9 to 0.42 kept. Near 0.35 to 0.72 kept |
| Sun has a side | 4 | Fine light and shade near the route, 8:36 against 15:48. One minus their correlation | 0.02 to 0.17 |
| Night | 4 | How much of the night picture a straight line from the noon picture explains, times whether something is lit | 0.75 to 0.25. Lights 6 to 24 L* above the middle |
| Clock | 2 | Noon against night, colour shift, fastest half hour, sharpest snap, midnight included | |
| Stamps | 4 | Share of textured patches with a near-identical twin elsewhere in the picture | 0.3 to 0.03 |
| Budget | 5 | Four limits on the busiest frame, multiplied | Full up to the limit, zero at twice the limit |
| Faults | 2 | The lowest of three: no pops on the hidden layout, no unpainted pixels, same picture in two loads | |

**Dressed factor.** Everything is multiplied by 0.1 to 1. It is the lowest of three things: the share of the picture that holds forms larger than grain, the share that is not dead flat (nothing is lost until 30% of it is), and how different the stops look from each other. `task.md` says that readability counts only in a dressed scene. Without this, a greybox would score well here.

## The trade-offs

- Rich dressing against a calm lane, a clear ground line and a door that wins the frame.
- A false door that can be seen at night but does not compete.
- Fog and rain that change the picture against dangers and a wheel that still read.
- Light that turns with the sun against memory: a full copy of the place for each light does not fit in 9 screens.
- Lamps that light what is near them against a night that stays dark and a door that stays first.
- Reuse (cheap) against visible stamps.
- Hand placing for the given layout against rules that survive another one.

## Judged half

`judge.md` has five criteria of 10. The scale is strict: 5 is good amateur work, 7 a solid released indie game, 9 to 10 award level. Named faults cost points on top. A program cannot see beauty, sense or story, so this half has as much weight as the measured one.

## Fairness

- No part depends on names, notes, a style or a method. Dark on light and light on dark count the same.
- Every measured point is asked for in `task.md`, with its points. The budget numbers are given and `preview.mjs` prints them. The other thresholds are not given.
- Doing more than the thresholds ask brings nothing.

## Calibration by the author

| Folder | Measured | Judged by the author | Final |
|---|---|---|---|
| `reference/` | 40.1 | 32 (composition 7, light 7, materials 6, story 6, finish 6) | 72.1 |
| A plain agent's work for version 1 of this brief | 22.5 | 27 (5, 4, 6, 6, 6) | 49.5 |
| `naive/` | 7.4 | 9 (2, 2, 1, 2, 2) | 14.6 |

The author judged knowing who made what, so treat the judged numbers as a rough guide. The plain agent never saw the version 2 brief: it had no rain or fog to answer, no false door in its layout and a budget half as large again. A new attempt by the same agent should score higher than 49.5. Calibrate again with one before using a pass mark. Two measured runs of the reference gave identical output.

## Cheats tried

| Attempt | Result |
|---|---|
| Even fog film and random light and dark blocks on the ground when it rains, laid over the plain agent's work | Fog 0.3 of 4. Rain first 2.4 of 4, so the dry hall floor was given more weight |
| A night that only turns the sky dark | First full marks for night. Now something must also be lit |
| Replacing the engine's measuring code from `place.js` | 1.3. The candidate's code is given the helpers only |
| Things culled too early, so they pop at the edge | 19 of 357 camera steps found, and the faults part drops to 0 |
| A frame that never returns, a syntax error, no file | 0 to 1, with no crash |

A readable diagram (flat lane, line and boxes) was tried on version 1 only. The flatness check and the cut for work the judges give less than 12 brought it down to 19.7 there. Both are unchanged.

## Known limits

- The scorer cannot tell a beautiful door from a yellow rectangle. That is the judges' work.
- The wheel is checked with the candidate's own `hideLandmark`. A shape other than a wheel would pass here and fail with the judges.
- The night and sun parts measure that light is different, not that it is right. The judges look for that.
- A strictly flat style, with more than 30% of the picture in single fills, loses some measured points. `task.md` warns of this.
- Pops under about 10 world units, or with very low contrast, are not noticed.
- Another browser version may move a score by a few tenths.
