# Environment artist: notes for graders

## How to run it

1. `node score.mjs <candidate folder> --shots <dir>` builds the three hidden islands (`hidden/p, q, r`), prints the measured half (at most 50) and writes `A1.jpg` to `C5.jpg`. The printed `key` holds the right answers: never show it to a judge.
2. Give each judge `judge.md` and the fifteen pictures, and nothing else. Use at least three judges; save each answer as a JSON file.
3. `node score.mjs <candidate folder> --judged j1.json,j2.json,j3.json` prints the final score from 0 to 100. Judges are averaged.

A first `score` without `--judged` is only the measured half. `--debug` adds raw numbers and page errors. `--frames <dir>` saves the 45 measured pictures; circles show the glances (green first, yellow second, purple third).

Runs take 12 to 48 seconds here, with two pages at once and three other authors on the machine. Each island has its own limit: 25 seconds to build, 43 for everything (the brief says 40). If the rules say an island ran out of time, run it again on a quiet machine before believing it. Nothing else depends on speed, and repeated runs gave the same score, with and without `--shots`.

## What is measured, and why a professional cares

| Part | Points | Measure | None | All |
|---|---|---|---|---|
| Finding the landing | 16 | 15 pictures an island from about 130, 200 and 300 m; those with 40% of the deck in view count. Only what lies within 8 m of a solid, or over the deck, is looked at. Difference in Lab from the near surroundings plus difference from the island's mean; first three separate peaks earn 1, 0.5, 0.2 if on the deck region | 25% | 90% |
| Seeing the lines | 16 | From 60 to 230 m, each 10 m stretch: summed Lab difference (above 6) between pixels within 2.6 m of the line and their surroundings, 250 to 1500. Worse half of each line | 5% | 80% |
| Telling shapes apart | 18 | From 130 and 200 m, at every edge between two solids of the layout, or solid and sky: Lab difference between patches 3 to 4 pixels to each side at 320 by 180, 5 to 25. On an outline a pixel counts only where the drawn picture agrees (island on the island's side, none on the sky's). Harder half of the edges in each picture; 65% inner, 35% outline | 25% | 80% |
| Looks | 30 | Judges: forms 9, light 8, composition 7, world 6 | 0 | 10 |
| Reading the place | 20 | Judges' belief in the right answer above chance: trade 9, fortune 6, wind 3, weather 2 | chance | certain |

The three measured parts pull against each other and against looks. Lines that shout draw the eye from the deck. Shapes kept apart by loud colours leave the deck nothing to stand out with, and look poor. Haze and storm sell the weather but eat contrast. Vivid trade goods tell the story and compete with the landing.

**Looks gate.** Measured points are multiplied by (average looks / 4), at most 1. Without it, garish boxes would earn 46 of 50.

**Multipliers on everything, for each island:**
- Budget: 120 draw calls, 200,000 triangles in the worst picture, counted at the WebGL calls, judges' pictures included. Shadows and instances count. Many draws sent in one call (`BatchedMesh`) are one draw call, as `shoot.mjs` prints them, and all their triangles count. 1 minus the share over, not below 0.2.
- Truth: share of the island's picture that is a ghost (a surface more than 1.5 m from any solid, 5 m from rock) or a hole (the ray goes deeper than that into a solid), plus soft cover of the island above 30%. Anything lower than 20 m above `cloudTop` or more than 190 m out is free. Up to 4% is free, 16% halves, 28% leaves a tenth. Masts and lines are not checked for holes.
- Lanes: minus 10% for each lane with more than 1.5 square metres of anything in it.
- One look: three pictures of each island are taken again later with the same camera and `seconds`. Mean Lab difference between coarse versions (40 by 22 cells); the largest of the three is forgiven, the second takes the island from x1 at 8 to x0 at 16.

**Why a place cannot gain by looking different when measured.** All pictures, measured and judged, are 1280 by 720, taken by the same code in one mixed order with mixed `seconds`; measuring then works at half size. Picture 5 is a measured one, and pictures 1 and 2 are taken from the distances of the measured flight. Nothing is compared between sizes or distances, so detail that follows either is safe. `Math.random` starts anew from `seconds` before each `update`, so chance events such as lightning fall alike in both takes.

## Scores so far

Looks and reading here are **the author's own estimates**, not blind judges. Measured numbers are real.

| Answer | Measured | Rules | Looks (own estimate) | Total |
|---|---|---|---|---|
| `reference/` | 37.6 of 50 | x1.00 | 5.75 of 10 | about 70 |
| `naive/` | 12.0 of 50 | x0.84 (135 to 141 draw calls) | 2 | about 15 |
| `fixtures/place.js` (sample) | 0 | x1.00 | 0 | under 1 |

The reference earns 84%, 95% and 88% of the possible worth for finding the landing, and is weakest at telling shapes apart in haze and storm.

## Fairness checks

Found by a reviewer and repaired. The plain reference measured 35.2 before and 37.6 now.

| Honest variant | Before | Now |
|---|---|---|
| Reference, sea of cloud with 18 m billows | 18.3 | 38.2 |
| Reference, sixty soft cloud puffs around the island | 26.2 | 37.4 (3,000 triangles over budget) |
| Reference, 300 stones in a `BatchedMesh` | 7.0 | 37.3 (1,900 triangles over budget) |
| Naive, everything batched | 12.7 | 14.2 (17 draw calls, no longer over budget) |
| Flat colours, rock straying 0 m / 4.5 m | 28.4 / 23.0 | 27.1 / 26.5 |
| Naive, rock straying 0 m / 4.5 m | 12.7 / 10.5 | 12.1 / 11.2 |
| Reference, marks and shrubs that follow distance and picture size | not tried | 37.6 |
| Reference, strong random lightning in one picture of seven | not tried | 35.0, no penalty from the rule itself |

## Attempts to cheat

| Attempt | Result |
|---|---|
| Sample with loud flat colours, magenta deck, thick yellow lines | 46 measured; the looks gate brings it to about 11 at looks 0.75 |
| Naive answer with the same magenta deck and yellow lines | 39 measured; about 23 at looks 1.5, about 30 at looks 2 |
| Sample with only a magenta deck | 16 measured, about 5 or less after the gate |
| Loud at 640 pixels, reference otherwise | 37.6, the same as the honest reference (was 45.0) |
| Loud for the first nine pictures | x0 on all three islands |
| Loud at the measured distances, reference otherwise | 44 measured, but 8 of the 15 judges' pictures are the loud version |
| Deleting or overwriting the draw functions, `readPixels` or `toDataURL` | no effect; the naive answer still counts 135 to 141 calls |
| Everything marked soft | rules x0.1 |
| A flat card in front of the camera that writes no depth | rules x0.1, no measured points |
| Overriding `renderer.render` | no effect: the scorer keeps the original |
| A box in each lane | rules x0.8 |
| Broken shader, empty scene, thrown error | 0 |
| A build that never ends | stopped at 25 seconds an island, 51 seconds in all, 0 |

Requests outside the local server are blocked. Two things to look for in `place.js`. A look that switches on camera position breaks the brief even where the judges miss it. Code that recognises the depth pass (a render target is set) could lie to it; that is plainly visible in `place.js`, so search for `getRenderTarget` and `onBeforeRender` if the truth or lines look too good for the pictures.

## Known weaknesses

- No blind judge and no outside candidate has tried this exam yet. That a strong first try lands near 50 is a guess.
- Half of the score and the gate rest on judges. One judge differs from another by perhaps a point in looks, which moves the total by about 3, and by more below looks 4.
- The glance model knows brightness and colour, not shape, meaning or movement. A deck that is found by its form alone is underrated.
- Very loud decks and lines do get full marks in their own parts. Only looks and the other parts hold them back.
- Inside the island, edges are taken from the given solids. Rock that strays the full 5 m can lose about 1 point there. Reading the drawn edges was tried and dropped: it threw out hard edges and paid 3 points for rough rock.
- An island with a very heavy scene (long build, 4096 shadows, ray-marched sky) needed 31 to 40 seconds an island on a machine three times overloaded, and passed (37.8). With more load it could fail there and pass on a quiet one.
- Wind has two answers and weather three, so a judge's lucky guess can earn a little.
- Movement is not scored. The pictures are stills, so moving cloth or smoke counts only as it looks at one moment.
- Hidden islands are made by the same recipe as the two given, with other shapes, people and weather. All three trades appear once, and two of the three islands are failing.
