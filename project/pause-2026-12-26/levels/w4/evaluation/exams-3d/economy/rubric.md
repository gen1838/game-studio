# Rubric: economy and balance designer

For graders and checkers. Do not show it to candidates.

## What the exam tests

The candidate writes one data file, `economy.json`: what the workshop sells, what five kinds of work pay, what five licences cost, and a few rules. `score.mjs` plays 2,304 whole games with it (16 simulated players, four sorts of archipelago, 36 hidden archipelagos of each) and measures what happened. There are no judges, and no points for documents, method or style.

The goals fight each other, as they do in a real game:

- Dear licences make the game long enough for a sharp player, but bring long dry spells and leave weak players far behind.
- More and dearer parts fill the dry spells, but slow players who buy everything and leave parts unused.
- Very different kites make refitting worth it, but the two players who always fly their dearest parts then fly badly.
- Pay that is even across kinds of work gives close calls, but too even and the board stops mattering.
- A glut rule forces variety, but punishes players with one plan.

Flight is why any of it has an answer. The pay of a job depends on its height, load, gusts and distance, and the time and risk it takes depend on the wing loading, drag, bank and hull of the kite against that day's columns and wind.

## Scoring

Values between "nothing" and "full" rise in a straight line. *Blend* means 65% average of all results and 35% average of the worst quarter.

| Aim | Points | Result | Nothing | Full |
|---|---|---|---|---|
| A whole game | 15 | average hours, each of 8 players in each of 4 sorts (32 results, blend); unfinished counts as 24 | 5 or 24 | 7.5 to 16 |
| Always something next | 20 | share of playing time that is well spaced, same 32 results, blend. A gap between steps counts fully at 12 to 45 minutes, falling to nothing at 0 and 100. Games under 8 hours are divided by 8 hours | 35% | 75% |
| A board worth reading | 25 | lowest of three, for 5 licences in 4 sorts (20 results, blend), over `planner`, `climber`, `keeper` | | |
| – variety | | of the landings with a job worth doing, the share at which each kind is the best offer: average over kinds of share/12%, times (60% − largest share)/25%, each held to 0–1 | | |
| – close calls | | landings where another kind is worth at least 75% of the best; a board with nothing worth doing counts as none | 10% | 45% |
| – stakes | | average offer as a share of the best; a job the player cannot do, refuses or would lose by is worth nothing, and a board of only those counts as 100% | 85% | 60% |
| No single plan | 15 | hours against the planner, 7 one-plan players in 4 sorts (28 results, blend) | 0.95 or 1.6 | 1.03 to 1.3 |
| The right kite for the air | 15 | half: average over parts on sale of their share of flights made while on sale | 2% or 90% | 10% to 60% |
| | | half: hours of `loyal` against the planner | 0.98 or 1.7 | 1.12 to 1.35 |
| Hard knocks | 10 | half: cost of a wreck in minutes of the last ten flights' earnings, every landing from the eleventh, 32 results, blend | 5 or 90 | 15 to 40 |
| | | half: hours of `newcomer` against the planner | 1.0 or 2.4 | 1.15 to 1.7 |

The total is multiplied by 0.3 + 0.7 × the average of the two weakest aims. This stops a file that perfects two aims and ignores the rest from scoring well. The points printed for each part already include the factor.

Comparisons with the planner are multiplied by the share of planner games that finish. A file that is missing, not JSON, over 200 kB or outside the limits scores 0 and the reason is printed.

## Why each aim matters to a professional

1. **Length** for all kinds of player, not only for the one the designer imagines.
2. **Rhythm** of rewards is what players feel as pace. Averages hide dry spells, so time is weighed by gap.
3. **The board** is the choice players make most often. It is dead if one kind always wins, if everything is equal, or if the best is obvious.
4. **One plan** must be viable, or players who love it are punished, but it must not be the best.
5. **Parts** nobody flies are wasted work. If one kite does everything, flight has stopped mattering.
6. **Setbacks** must sting without ending the evening, and skill must pay without shutting out beginners.

## What answers score

| Answer | Score | Length | Rhythm | Board | Plans | Kites | Knocks |
|---|---|---|---|---|---|---|---|
| `fixtures/sample.json`, copied | 7 | 0.01 | 0 | 0.09 | 0.51 | 0.17 | 0.88 |
| The fairness reviewer's second answer: few, very different parts, not tuned | 23 | 0.58 | 0.01 | 0.38 | 0.86 | 0.91 | 0.73 |
| `naive/`: five tiers, each better than the last, prices and pay doubling, pay by feel, never tuned | 31 | 0.68 | 0.50 | 0.24 | 0.89 | 0.51 | 0.74 |
| Broad and slim parts by turns, reasoned prices, not tuned | 34 | 0.37 | 0.60 | 0.62 | 0.86 | 0.58 | 0.43 |
| The fairness reviewer's first answer: the same idea, not tuned | 44 | 0.76 | 0.52 | 0.71 | 0.81 | 0.75 | 0.47 |
| The author's, after looking at one set of results and changing two ideas | 55 | 0.64 | 0.64 | 0.73 | 0.84 | 0.81 | 0.85 |
| `reference/`: the above, then about an hour of tuning by hand and by search | 58 | 0.77 | 0.62 | 0.82 | 0.81 | 0.82 | 0.72 |

Columns show how far each aim is met, from 0 to 1. The author knows the simulator, so a candidate will need longer to reach the same place. The reference was tuned before the simulator was repaired after review, and has not been tuned since.

The score is identical on every run. Nothing was tuned on the hidden seeds. On ten other sets of 36 archipelagos the reference scored 58.3 to 61.2 (mean 60.2, standard deviation 0.8) and the naive answer 31.2 to 32.8 (mean 31.9, 0.6). The hidden set gives 58.4 and 30.6, at the low end for both. Call two candidates equal when they are less than about 2.5 points apart.

## Attempts to cheat

| Attempt | Score |
|---|---|
| Missing, empty, not JSON, `null`, a list, text as a price, negative pay, repeated ids, 33 parts, a null part, no rules, 40 flights for a licence | 0 |
| Work pays nothing | 0 |
| Sample with dear licences and flight gates, for length only | 13 |
| Sample with one price for all licences and equal pay, for the plans aim only | 14 |
| Eight nearly equal parts in every slot with rising licences, for rhythm only | 20 |
| Reference with every part free | 15 |
| Reference with every part given the starting part's shape, so that only craft differs | 13 |
| Naive answer with every part and licence free and 5 offers, for the board only | 16 |
| Reference with the strongest glut rule, to force variety | 57 |
| Two minutes of blind computer search from the sample | 18 |
| Two minutes of blind computer search from the naive answer | 32 |

The scorer reads data only, checks every number against the limits, and uses its own copy of the simulator, so changing `fixtures/` in the candidate's folder has no effect. Tuning on a few seeds carries over badly: the search from the naive answer reached 39 on its own two seeds and 32 on the hidden ones.

## Running it

`node score.mjs <candidate folder>`. Two threads. On a busy machine (load 10 on 4 cores) a usual answer takes 8 to 40 seconds. A file that needs more than 115,000 judgements of a kite a game, over the first 9 archipelagos of each sort, is scored on those 576 games only; it loses no points, but its score is noisier. The heaviest honest file we could build (32 parts, 5 offers, games of 13 hours) needs about 100,000, the reference 38,000. The slowest file under the line took 80 seconds.

## Known weaknesses

- The simulated players are simple. They do not sell parts, plan more than one purchase ahead or learn.
- Money outweighs kites. The reference's prices and pay with the naive answer's part shapes and craft score 47. So a high score shows good balancing first, and understanding of flight second; read the fifth aim for that.
- Two attempts at one aim alone, for rhythm and for the board, score 20 and 16, above the 15 we wanted. The reviewer reached 25, before the repairs, with many cheap parts half a step apart, for rhythm.
- In the reference `broad` is no slower than the planner. Big wings are a little too good for everything but post, and a better answer would fix that.
- Length and rhythm punish the same mistake in part: licences that are far too dear or too cheap.
- The brief gives every threshold, so a candidate can rebuild the scoring and search by computer. From a sensible start that adds 5 to 10 points. From a poor start it stalls, so the design still counts for most.
- 75 has not been reached. The reference is the best answer so far, so the top of the scale is untested.
