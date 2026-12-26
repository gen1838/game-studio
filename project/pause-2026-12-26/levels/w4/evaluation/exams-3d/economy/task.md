# Kitewake: the economy of a whole game

Kitewake is a third-person 3D game of flight and combat between floating islands, in *kites*: small one-person craft of cloth and wood. A flight lasts 4 to 8 minutes and a whole game about 12 hours. Between flights a pilot repairs, refits, buys and takes on work.

You are the economy designer. Decide what the workshop sells, what work pays and what licences cost, so that a whole game stays rewarding, choices are real and no single plan wins. What a kite does in the air should decide its worth.

**Deliver `economy.json`** in your folder, under 200 kB. Nothing else is read.

`fixtures/` holds:

- `sim.mjs`: the game that scores you. The code settles any doubt about a rule.
- `play.mjs`: `node fixtures/play.mjs economy.json` plays every player once. Add a player, sort of archipelago and seed for one game's diary.
- `sample.json` shows the format.

You have about 30 minutes, Node 22 and no web.

## What you decide

- **`parts`**: 4 to 8 for each slot (`wing`, `frame`, `rudder`, `arms`), counting the starting one. Each has an `id`, `slot`, `rank` (1 to 5, the licence that puts it on sale), `price` (1 or more), `craft` (0 to 10) and two properties:

| Slot | Properties |
|---|---|
| wing | `area` 8–30 m², `span` 6–16 m |
| frame | `hull` 40–320 points of damage, `hold` 0–180 kg inside |
| rudder | `grip` 0–10, how steeply it banks; `steady` 0–10, how well it rides gusts |
| arms | `fire` 1–12, bolts; `line` 0–12, the grapple, which lifts 12 kg of wreckage a point |

  Weight and drag follow from the properties. Better craft makes the same part lighter and cleaner.
- **`start`**: one part of each slot, and `money`.
- **`pay`**: for each kind of work, `base`, `km` (per km), `climb` (per 100 m gained), `load` (per 10 kg delivered), `storm` (per m/s of gust) and `danger` (per point, 0 to about 11; none on `peak` or `salvage`). Each offer pays up to 15% more or less.
- **`levelPay`**: five multipliers of pay, one for each licence's work.
- **`licences`**: five, each with a `price` and the `flights` (0 to 6) needed since the licence before; a wreck does not count. The fifth wins the game.
- **`board`**: 3, 4 or 5 `offers` at each landing, and `weights` (0.5 to 2) for how often each kind of work appears.
- **`rules`**: `repairShare` and `wreckShare` (0 to 1, shares of the flown kite's full price, before `fade`), `repairBase` (marks), `failPay` (share of the pay kept after a wreck), `glut` (0 to 0.5, how far the pay of a kind of work drops each time it is done), `recover` (0 to 1, share of that drop regained at each landing where it is not taken), `fade` (0 to 0.5, how much cheaper a part gets with each licence after its own).

Repairs cost `repairBase` plus `repairShare` of the kite, times the share of the hull lost. A wreck costs `repairBase` plus `wreckShare` of the kite.

## How flight works

- Kites glide, and win height by circling in columns of rising air. Wind, gusts and columns change at each landing.
- A heavy kite glides fast but climbs badly. A big wing is slow, turns tightly and climbs well, but drags and suffers in gusts. Long wings glide far and roll slowly. The air thins with height, so circles grow wider.
- In a fight, some raiders must be out-turned and others out-run.

The work: `haul` (heavy cargo in the hold, broad columns), `post` (light and far, paid more for speed), `peak` (up to a high lamp through narrow columns), `hunt` (a fight in the lanes) and `salvage` (down to a wreck in the weak air under an island, and out again with it on the line). Higher licences bring higher islands, heavier loads and harder raiders; three jobs in ten still come from the licence before. A kite takes what load it can, down to a quarter, and `load` pays for that much. No flight may last over 14 minutes.

## The players

At each landing a player shops (not at the first), reads the board, takes one job and flies it to its island. If none is worth taking they wait 8 minutes for a new board. Nobody accepts even odds of a wreck. Repairs are paid even into debt. A game not won in 24 hours is unfinished and counts as 24. Skill (0 to 1) helps in climbing, fighting and sparing the kite.

All but the newcomer judge a job by its *worth*: the marks a minute they expect from it, after repairs and the risk of a wreck, counting 2 minutes ashore.

**Careful players** fly each job with the best kite their parts allow, found one slot at a time. In the workshop they ask how much more each part would have earned them on the last four boards. They buy the one that pays for itself soonest, if within 12 flights, and look again. If they cannot afford it they save; when no part passes, they save for the licence.

- `planner` (skill 0.75): as described.
- `climber` (0.7): only buys parts that pay back within 4 flights.
- `keeper` (0.5): refuses a job with a 10% risk of a wreck, and always keeps back the cost of one.
- `hawk` (0.7): counts hunts at 1.6 times their worth, in the workshop too.
- `ox` (0.6): likewise hauls at 1.6 and salvage at 1.3.

**Others** do no sums in the workshop, and buy at most one thing a landing.

- `wanderer` (0.6): of the jobs worth at least half the best, takes the kind not flown for longest, in the best kite for it. Saves for the cheapest thing not owned, part or licence.
- `magpie` (0.55): takes the job worth most. Buys the dearest thing affordable, part or licence.
- `newcomer` (0.25): takes the highest pay on the board, even at a loss, misjudging it by up to a quarter. Until the licence's flights are done, buys the cheapest part with a higher `price` than the one flown in that slot; then only saves for the licence.

These two fly the part with the highest `price` in each slot, and older ones only when that kite can do nothing on the board.

**One-plan players** are planners with a fixed idea. Five count one kind of work at four times its worth. `broad` only buys wings of 18 m² or more, `slim` only 13 m² or less. `loyal` never refits: at each purchase it settles on the one kite that did best over the last four boards.

## Scoring

Every player plays 36 new archipelagos of each of four sorts (only 9 if the `work` that `playGame` returns averages over 115,000): `wide` (far apart, low), `steep` (close, tall), `rough` (windy, gusty, strong narrow columns) and `still` (weak columns, little wind). Between the two figures given, points rise evenly.

1. **A whole game (15).** Each of the first eight players finishes in 7.5 to 16 hours. Nothing at 5 or 24.
2. **Always something next (20).** A *step* is a landing where a player buys a licence, or a part they fly on at least three of the next ten flights. For those eight, steps come 12 to 45 minutes apart; stretches nearer 0 or 100 count for less. Full marks when 75% of playing time is well spaced, nothing at 35%. Games under 8 hours count as 8.
3. **A board worth reading (25).** Under each licence in each sort of archipelago, over all landings of `planner`, `climber` and `keeper`: (a) every kind of work is the best offer at least 12% of the time, averaged over the kinds, times a mark for none passing 35% (nothing at 60%); (b) at 45% of the landings (nothing at 10%) another kind of work comes within a quarter of the best offer; (c) the average offer is worth at most 60% of the best (nothing at 85%). The lowest of the three counts. A job they cannot do, refuse or would lose by is worth nothing; a board of only those fails (b) and (c).
4. **No single plan (15).** In each sort of archipelago, the seven players fixed on one kind of work or wing take 3% to 30% longer than the planner. Nothing at 5% less or 60% more.
5. **The right kite for the air (15).** Half: each part, starting parts aside, is on 10% to 60% of the flights the careful players and the wanderer make once its licence is held. Nothing at 2% or 90%. Half: `loyal` takes 12% to 35% longer than the planner. Nothing at 2% less or 70% more.
6. **Hard knocks (10).** Half: at any landing after the tenth flight, a wreck would cost each of the eight what they earned in 15 to 40 minutes of their last ten flights. Nothing at 5 or 90. Half: `newcomer` takes 15% to 70% longer than the planner. Nothing at 0% or 140%.

In 1 to 4 and the wreck half of 6, results for each player, archipelago or licence are averaged, with 35% of the weight on the worst quarter. The total is then multiplied by 0.3, if your two weakest aims are at zero, up to 1, if both are met.

Comparisons with the planner are multiplied by the share of its games that finish. A file that is missing, broken or outside the limits scores 0.
