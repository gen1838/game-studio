# Rubric: Saltglass economy (grader only)

Run `node score.mjs <candidate folder>` (about 10 seconds). It reads only `economy.json` and uses its own simulator and players in `scoring/`. `scoring/sim.mjs` must stay identical to `fixtures/sim.mjs`. The script's score is final; do not adjust it by hand. Keep `scoring/`, `reference/`, `naive/`, `score.mjs` and this page away from the candidate.

| Part | Points | What is measured | Why a professional cares |
|---|---|---|---|
| Pace | 22 | Town level on days 7, 28, 56, 84 for three sensible all-round styles in each habit, against the client's table. Full within 1 level, nothing at 3 | It is the client's first request, and needs energy, costs and growth to work together |
| Trades | 18 | One-trade players: spread at the finish and on day 28; lead of the all-rounder | A dead or dominant trade wastes a third of the game |
| Loopholes | 18 | Half: a search over about 500 ways to play per habit (delaying town levels for discounts, selling tools at the end, trading price swings, bought orders, dodging upkeep) against the best honest player. 30%: profit from trading alone. 20%: instant buy-and-dismantle profit | One loophole becomes the only way to play |
| Flow | 14 | Longest wait, growth of output, idle stock, for all-rounders and specialists | Stalls and useless piles are where players leave |
| Late, returning, switching | 16 | Late start, 14 and 28 days away, change of trade, and how much discount steady players get. Ending ahead by being away loses points | Seasons live on returning players, but help must not become the best plan |
| Choices | 12 | Gap to a careless player and to one who never upgrades, route choice by habit, worth of orders | If choices change nothing, the numbers are decoration |

**Weights.** Pace and trades are the base. Each other part is a goal the client states with its own numbers. No part is worth a quarter of the total, so no single trick carries an answer.

**Worst group.** In pace, trades, loopholes and flow, 40% comes from the worst-served habit. The task says that it counts extra.

**Shrinking.** In an empty economy nothing can be exploited or chosen. So trades shrink below half pace, and the last four parts shrink when pace and trades together average under 70%, and vanish as pace nears zero. The task says so.

**Trade-offs.** Orders must be worth filling but not worth buying for. Refunds help switchers and also end-of-season selling. Discounts help latecomers and also those who wait on purpose. Closer trades make choices matter less. More for keen players widens the gap to casual ones.

**What is hidden.** Only players and seeds. All rules, ranges, habits and goals are given, and so is how sensible players weigh a tool against a town level. Tuning to the three visible players is not enough: they buy the cheapest thing and never hunt loopholes.

**Measured on 2026-12-24**
- `reference/` 85.6. It was tuned by automatic search against these hidden players on other seeds, so it shows what is reachable, not what a candidate could do blind.
- `naive/` 25.3, a first draft by hand. `fixtures/draft.json` 11.1.
- A stand-in for a capable candidate (own simple players written from the task, then four minutes of automatic search on four cores), four runs: three scored 54.8 to 67.6, one failed at 7.
- 240 random files were tried under an earlier, looser version of the script. The four best of them now score about 25 to 35. All-lowest, all-highest and all-middle files 0.
