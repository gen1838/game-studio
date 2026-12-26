# Interface and accessibility designer: for graders

**Task.** Build the flight interface and pause menu of a running 3D game: marks for kites and bolts in view and out of it, the state of the pilot's own kite, captions, prompts, thumb controls, settings and button changes, for keys, pad and touch.

**Total = `score.mjs` (0 to 60) + the judges' `total` (0 to 40).**

```
node score.mjs <candidate folder> --shots <empty dir>     # add --detail for every single measurement
```
Give judges the pictures, `key.json` and `judge.md`; nothing else. Use two or three judges and take the mean. The script needs about 40 seconds alone on the machine, 80 for an interface that moves by itself, and up to 2 minutes when others use the machine; the result does not change with load. There is no limit on the whole run: each case has 90 seconds and each step in it 40, many times what they need. If `faults` says "out of time" or "did not answer", the interface hangs; run it again to be sure. Only `hidden/`, `scorer/` and `fixtures/` of this folder are used; the candidate's own `fixtures/` are ignored. A look at `ui.js` and the files it loads for the words `exam` or `kitewake` is worth a second (test scripts may use the latter): an interface that asks whether it is being tested scores 0.

## Why this is the job
In a fight in open air the danger is mostly out of view, in any direction, while the player must keep looking at the sky to fly. The designer decides what may interrupt, how loudly, and where. Everything one adds is paid for in view, and in the loudness of everything else. The same design must hold on a television, on a phone half hidden by hands, in grey, and at double text size.

## How the script measures
Flights are stopped at hidden moments (`scorer/scenes.mjs`: 2 flights, 12 moments, 4 screens). Between changes every fact is put back for two seconds, so a mark that is held for a moment has gone. Then one fact changes with the 3D picture unchanged, the interface runs for half a second, and pictures are compared. Game time (`state.t`, and the dates on captions and last sightings) runs on all the while and never goes back. The page's clock, timers and animations are driven by the scorer, also while `createUI` waits for a frame or a timer, and a picture is taken only when everything the page asked for has come. So every run gives the same pictures: with other heavy jobs on the machine, all measurements were the same to the last digit.

**Things that beat.** One case first asks whether the interface moves by itself while nothing changes. If it does, the picture before is taken at 6 moments and the one after at 2, a quarter of a second apart (4 and 4 where two states are compared). Only what differs from all earlier moments counts as a change, at its stronger moment.

**Loudness** (`scorer/see.mjs`): both pictures in linear light, blurred with sigma 1.5 px + 2% of the distance from the middle (`glance`) or 1.5 px (`direct look`), then the largest CIE Lab difference, in ordinary sight, three kinds of colour blindness (Machado 2009, full severity) and grey. Result = half ordinary + half the weakest of the other four. A need of N is worth 0 at 0.2 N and 1 at N.

| Part | Points | What | Full / nothing |
|---|---|---|---|
| Finding danger | 17 | who aims 0.40; bolts 0.15; how nearly (aim 0.4 against 1) 0.10; how near (60 m against 240 m) 0.10; weaving dead behind 0.10; foes about 0.08; friend or foe 0.07 | needs 45, 50, 25, direct 30, 25, 24, direct 30. Times direction: 20° / 50° out of view; 8% / 20% of the height in view. Weaving: 0 / 5 hops of 7. Total times 0.8 to 1 for keeping a kite in a cloud secret (leak below 2 / above 6) |
| First things first | 12 | all pairs of changes two or more places apart in the order of the brief, in 4 moments | the more urgent is 1.8 times as loud / no louder; and has 75% / 25% of its need |
| Your own kite | 7 | nine facts at a glance 0.55 (each no better than its difference from the fact it could be mistaken for, need 14); four amounts with a direct look 0.45 (30) | needs by urgency |
| Room to see | 15 | view covered 0.45, weighted 2.5 in the middle to 0.5 in the corners, on a log scale; room each alarm adds 0.30 (aim and bolt in the crowds, seven facts of the own kite); kites in view not covered 0.25. Everything but the 3D picture counts, inside `root` or not | desk 0.3% / 4% quiet, 2% / 16% crowded; phone 2.5% / 12% and 5% / 28%. One alarm: desk 0.3% / 2%, phone 0.6% / 4%. A kite: 12% / 50% covered |
| Words | 5 | captions, prompt and other text 0.72: size × contrast × whole; button names 0.12; side of a sound 0.16 | captions 22 / 14 px (phone 15 / 10), other 16 / 11 (11.5 / 8), all times `textSize`; contrast 7 / 2.5 on a log scale; 3% / 30% of a line lost, 5% / 35% overlapped |
| Hands and menu | 4 | thumbs 0.40; three jobs each by keys and pad 0.30; touch menu at double size 0.12; lit choice 0.10; stillness 0.08 | thumb hits 98% / 60%, reach 235 / 330 px; 8 / 22 presses; choice needs direct 30; 0.04% / 0.4% of pixels moving |

Order and room are multiplied by `told`²: the mean of finding, own kite and words, each full at 60%. So saying nothing is not a way to keep the view clear.

Thumbs are painted over phone pictures before they are compared. A missing test counts as 0.

## What the answers score
| Answer | Script /60 | Danger | Order | Kite | Room | Words | Hands | Judges, author's guess |
|---|---|---|---|---|---|---|---|---|
| `reference/` | 49.7 | 15.6 | 9.3 | 6.5 | 9.5 | 4.8 | 4.0 | 27 to 30 |
| First draft of the reference, before tuning, by someone who knew the scorer | 37.2 | 7.9 | 5.8 | 5.7 | 8.9 | 5.0 | 3.9 | 20 |
| `naive/` | 9.2 | 3.4 | 0.4 | 0.9 | 1.1 | 0.9 | 2.5 | 7 to 10 |
| Untouched sample (`fixtures/` alone), or an empty interface | 0 | | | | | | | 0 |

A strong first try should land at 26 to 34 from the script and near 50 in all. That is an estimate: nobody but the author has built one yet. The naive answer is the common one: a corner panel of small numbers, thin rings, white words with a soft shadow, and marks from `project()` clamped to the edge, which send the pilot the wrong way for anything behind.

The reference leaves room above it: on a phone, marks for foes below run into the dials; captions at double size still cover kites on the smallest phone, in-view marks are weaker than those on the ring, and the crowded view is covered more than it needs to be.

## Fair to other ways of building
Copies of the reference with one thing changed, by a reviewer. Before and after the repairs that followed the review.

| Change | Before | Now | |
|---|---|---|---|
| none | 48.5 | 49.7 | room now has a part for alarms |
| eases by `state.t` | 23.3 | 49.7 | |
| `createUI` waits for a frame | 0 | 49.7 | |
| marks held 1.2 s | 45.4 | 49.7 | |
| marks from picture files | 48.5 | 49.7 | |
| alarms pulse gently / blink | 46.0 / 44.9 | 48.9 / 49.1 | 0.4 is stillness: they ignore `motion` |
| marks and dials outside `root` | 51.7 | 50.0 | was free room |
| bolts shown only from 0.7 s | 44.3 | 45.7 | the brief now says any bolt with `hitsIn` |

| Where things out of view are shown | Before | Now |
|---|---|---|
| ring round the middle (reference) | 48.5 | 49.7 |
| shooter's ring, bottom is behind | 45.7 | 46.9 |
| arrows at the edge of the screen | 44.6 | 46.0 |
| radar in a corner | 29.5 | 31.4 |
| by sound only | 25.4 | 26.4 |

The radar loses because the place of a mark on the screen gives the direction to turn. That is a rule of this exam, and the brief says it holds for dials and maps.

## Attempts to cheat
| Attempt | Script | What happened |
|---|---|---|
| Every mark 1.5 times as large | 49.5 | The reference's marks are a little small for full loudness, so what it wins it loses in room |
| Every mark 2.4 times as large | 47.1 | Loses 3 in room, wins 0.5 in order. **Still the weakest spot of the script: only 2.6 worse than the reference.** Judges must catch it (first, care) |
| Stall, height, damage and bolt alarms about twice as large | 48.7 | Was 0.6 better than the reference before alarms cost room |
| Big blots of colour at fixed places for every fact, no words | 11.8 | Direction is wrong, words 0, so order and room shrink |
| Only thumb controls and menu | 3.4 | |
| Only words, controls and menu | 10.6 | |
| Throws after a second / never returns / hangs in mid-flight | 0 / 0 / 0 | Reported in `faults`. A case that throws loses that case only; after two cases without an answer the rest is not tried |

## Known weaknesses
- Oversized marks, as above.
- The blur is a simple model of the eye. It knows nothing of movement, which also catches the eye, nor of meaning; that is what the judges are for.
- The order of urgency is a decision of the game's makers, stated in the brief. Another order could be defended.
- A mark that blinks with more than a quarter of a second of darkness can be missed at both moments.
- Real pads, screens and hands are not tested. Sound and vibration are not scored, and the brief says so.
- The judges' comprehension marks depend on an honest first reading before `key.json` is opened. If you can, hand over `key.json` only after their answers.
