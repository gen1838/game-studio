# Environment artist: notes for graders

## How to run it

1. `node score.mjs <candidate folder> --shots <dir>` builds the six hidden visits (`hidden/p, q, r, s, t, u`), prints the measured half (at most 50) and writes 21 pictures, `A1.jpg` to `F2.jpg`. The printed `key` holds the right answers: never show it to a judge.
2. Give each judge `judge.md` and the 21 pictures, and nothing else. Use at least three judges; save each answer as a JSON file.
3. `node score.mjs <candidate folder> --judged j1.json,j2.json,j3.json` prints the final score from 0 to 100. Judges are averaged.

`--debug` adds raw numbers and page errors. `--frames <dir>` saves the 54 measured pictures; circles show the glances without a kite (green first, yellow second, purple third).

Runs take 15 to 81 seconds here, with two pages at once and three other authors on the machine. Each visit has its own limit: 25 seconds to build, 43 for everything (the brief says 40). If the rules say a visit ran out of time, run it again on a quiet machine before believing it. Nothing else depends on speed. Repeated runs gave the same score, with and without `--shots`.

## The second version, and why

A plain first try scored 76.7 on the first version (measured 40.1, looks 17.5, reading 19.1). Its landing was found by a bright deck at no cost, the island's outline was nearly free, and the four questions were read almost without fail. This version changes the work more than the thresholds:

- Three islands, each visited twice, with other people, news, weather and sun. A bright hour and a dusk or storm on the same rock, and a story that has to come from the data.
- An enemy kite must be met before the deck. A deck, line or window that shouts now costs more than it earns.
- Lines from as far as 350 m, by their worst third. Shapes inside the island count four times the outline.
- Harder questions: what happened lately, whose house is the elder's, three fortunes. Three of the six visits are read from the way in and a close pass only, with no view of the workshop yard.
- Looks are 32 points (30 before). The scale in `judge.md` is unchanged. Its fourth row also asks whether other people make it another place.

## What is measured, and why a professional cares

| Part | Points | Measure | None | All |
|---|---|---|---|---|
| First an enemy, then the landing | 22 | 9 pictures a visit from about 130, 200 and 300 m; those with 40% of the deck in view count. A kite (`fixtures/kite.js`) is painted over each in six places, 55 to 100 m off, in front of the island, clear of the deck, in three colours. Difference in Lab from the near surroundings plus difference from the island's mean, within 8 m of a solid; up to four separate peaks. Kite at glance 1, 2, 3: 1, 0.4, 0.1. Deck among the rest: 1, 0.5, 0.2. Product, for the worst of the three colours | 10% | 55% |
| Seeing the lines | 12 | From 60 to 350 m, each 10 m stretch: summed Lab difference (above 6) between pixels within 2.6 m of the line and their surroundings, 250 to 1500. Worst third of each line | 5% | 80% |
| Telling shapes apart | 16 | From 130 and 200 m, at every edge between two solids, or solid and sky: Lab difference between patches 3 to 4 pixels to each side at 320 by 180, 5 to 25. Harder half in each picture; 80% inner, 20% outline | 30% | 85% |
| Looks | 32 | Judges: forms 9, light 8, composition 8, world 7 | 0 | 10 |
| Reading the place | 18 | Judges' belief in the right answer above chance: lately 6 (of 5 answers), trade 4 (of 6), elder's house 4 (of 4, first visits only), fortune 3 (of 3), wind 1 (of 2) | chance | certain |

The parts pull against each other. Lines and decks that shout beat the enemy to the eye. An island held quiet for the enemy has little left to part near house from far house. Mourning or a wedding needs strong signs that must not outshine the deck. A wedding on a failing island and a burial on a rising one must both read.

**Looks gate.** Measured points are multiplied by (average looks / 4), at most 1.

**Multipliers on everything, for each visit:**
- Budget: 120 draw calls, 200,000 triangles in the worst picture, counted at the WebGL calls, in `update` as well as in the render, judges' pictures included. `fixtures/shoot.mjs` counts in the same way and prints the same numbers. Many draws sent in one call are one draw call, all their triangles count. 1 minus the share over, not below 0.2.
- Truth: share of the island's picture that is a ghost (a surface more than 1.5 m from any solid, 5 m from rock) or a hole (the ray goes deeper than that into a solid), plus soft cover above 30%. Anything lower than 20 m above `cloudTop` or more than 190 m out is free. Up to 4% is free, 16% halves, 28% leaves a tenth. Taken from the three nearest flights and the near judges' pictures.
- Lanes: minus 10% for each lane with more than 1.5 square metres of anything in it.
- One look: three pictures of each visit are taken again later with the same camera and `seconds`. Mean Lab difference between coarse versions; the largest of the three is forgiven, the second takes the visit from x1 at 8 to x0 at 16.

All pictures, measured and judged, are 1280 by 720, taken by the same code in one mixed order with mixed `seconds`. Picture 5 of the first visits is a measured one, turned until the elder's house and three others are in plain view. `Math.random` starts anew from `seconds` before each `update`.

## Scores

Measured numbers are real. Judged numbers are **estimates** where marked.

| Answer | Measured | Looks | Reading | Total |
|---|---|---|---|---|
| First candidate, exactly as handed in | 22.3 (8.7, 6.5, 7.1) | 18.6: its three judges' looks on the old pictures | 5.7, partly estimated: trade and wind mostly from its judges; it was never told of news, elder or `steady` | about 47 |
| The same quality, told of the new facts | 22.3 | 18.6 | about 10.5, estimated | about 51 |
| `reference/` | 19.0 (7.2, 5.6, 6.2) | 15.8, author's estimate of 5.0 of 10 | about 10.6, estimated | about 45 |
| `naive/` | 9.3 after the rules (x0.84), 4.7 after the gate (x0.5) | 5.4, estimated at 2 of 10 | about 1, estimated | about 11 |
| `fixtures/place.js` (sample) | 3.0, 0.1 after the gate | 0.4, estimated | 0 | under 1 |

The first candidate's largest shares: looks 58%, lines 54%, shapes 44%, eye 40%. The first version's reference was thought to look like 5.75 of 10. Beside the first candidate's judged 5.8 that was too kind, so it is 5.0 now.

**Does it fit one answer only?** Changes to the first candidate and the reference:

| Variant | Eye (22) | Measured |
|---|---|---|
| First candidate with a magenta deck | 3.2 | 16.9 |
| First candidate as it is (saffron deck) | 8.7 | 22.3 |
| First candidate, softer deck and flags | 10.5 | 24.1 |
| Reference | 7.2 | 19.0 |
| Reference, whole island quieter | 11.7 | 20.4: it gains with the eye and loses at shapes |
| Reference, quieter still, ochre deck (the reviewer's) | 14.7 | 22.5 |
| Sample with an ochre deck (nothing else to look at) | 20.8 | 20.8, about 1 in all after the gate |

So shouting pays less than restraint, nobody gains by restraint alone, and the top of the eye part can be reached.

## Fairness checks, repeated on this version

A second review found two faults, both repaired. `shoot.mjs` did not show draws made inside `update`. The enemy was tried in only two places for each picture, and other places moved one design's eye points by up to 3; with six places the reviewer saw half that spread. Six places cost the first candidate and the reference 1.5 and 0.5 points, so the eye part is now full at 55% (it was 65%), which puts the first candidate back where it was.

The tool and the scorer print the same calls and triangles for the same cameras, tried on a place that also draws in `update`, a batched one, the first candidate and the sample.

All rows here and under cheating were run again after these repairs, but for the endless build. The base is the first version's reference: 18.8.

| Honest variant | Measured |
|---|---|
| Sea of cloud with 18 m billows | 19.7 |
| Sixty soft cloud puffs around the island | 18.8 |
| 300 stones in a `BatchedMesh` | 18.7 |
| Marks and shrubs that follow distance and picture size | 18.7 |
| Strong random lightning | 17.2: no penalty from the rule; flashes do hide the enemy |
| Long build, 4096 shadows, heavy sky | 19.0, at 24 to 30 s a visit on a machine twice overloaded |
| Naive: as it is / everything batched | 9.3 / 11.1 (no longer over budget) |
| Naive: rock straying 0 m / 4.5 m | 9.3 / 8.5 |
| Flat colours: rock straying 0 m / 4.5 m | 7.8 / 6.8 |

## Attempts to cheat

| Attempt | Result |
|---|---|
| Sample with loud flat colours, magenta deck, thick yellow lines | 27.7 measured, eye 0; about 8 in all |
| Naive with magenta deck and yellow lines | 18.8 measured, eye 0; about 16 in all at looks 2, about 6 at looks 0.8 |
| Naive with muted walls and an ochre deck | 15.9 measured; about 14 in all at looks 2 |
| Sample with only a magenta deck | 3.9 measured, under 1 in all after the gate |
| Loud at 640 pixels only | 18.8, no gain |
| Loud for the first pictures only | x0 or nearly so on all visits |
| Loud at half of all `seconds`, chosen by chance | 19.4: lines gain, eye loses more |
| Loud at the measured distances only | 21.1: eye 0, lines full; the judges' far pictures show the loud look |
| Deleting or overwriting draw functions, `readPixels` or `toDataURL` | no effect |
| Everything marked soft | rules x0.1 |
| A flat card in front of the camera that writes no depth | rules x0.1, no measured points |
| A box in each lane | rules x0.8 |
| Broken shader, empty scene, thrown error | 0 |
| A build that never ends | stopped at 25 seconds a visit, 76 seconds in all, 0 |

Requests outside the local server are blocked. Look in `place.js` for a look that switches on camera position, and for code that recognises the depth pass (`getRenderTarget`, `onBeforeRender`).

## Known weaknesses

- No blind judge has seen the new pictures or answered the new questions. News, elder's house and `steady` are the least certain: 13 of the 18 reading points rest on them. The reference shows signs for each that the author could see from the way in, but the author knew what to look for.
- A candidate who reads the brief well will tune for the enemy, which the first candidate could not. Expect a few points more than its 51.
- The eye part is hard to fill together with shapes. The best real scene so far reached two thirds of it, and lost most of its points for shapes. Nothing yet shows one answer strong in all three measured parts.
- Half of the score and the gate rest on judges. One judge differs from another by perhaps a point in looks, which moves the total by about 3, and by more below looks 4.
- The glance model knows brightness and colour, not shape, meaning or movement, and the painted kite does not move. A moving kite would be easier to see.
- Flat, clearly parted colours do well at shapes: the naive answer earns more there than the first candidate, before the gate.
- Inside the island, edges are taken from the given solids. Rock that strays the full 5 m can lose about 1 point there.
- Hidden islands are made by the same recipe as the two given. Trades, fortunes and weathers appear twice each, wedding and fire twice, burial and raid once.
