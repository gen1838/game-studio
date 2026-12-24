# Rubric: Saltglass economy, version 2 (grader only)

Run `node score.mjs <candidate folder>`: one process, about 20 seconds when idle, always the same result. It reads only `economy.json` and uses its own simulator and players in `scoring/`. `scoring/sim.mjs` must stay identical to `fixtures/sim.mjs`. The script's score is final. Keep `scoring/`, `reference/`, `naive/`, `score.mjs` and this page away from the candidate.

| Part | Points | What is measured | Why a professional cares |
|---|---|---|---|
| Pace | 14 | Town level on four days, three sensible styles, three habits | The client's first request |
| Trades | 14 | One-trade players level with each other on day 28 and at the end, cost of skipping a trade, lead of doing all three | A dead, dominant or compulsory trade wastes the game |
| Loopholes | 12 | A search over 400 ways to play per habit against the best honest player; profit from trading without work; instant buy-and-dismantle profit | One loophole becomes the only way to play |
| How it feels | 12 | Longest wait, growth of output, idle stock, jobs in a visit | Chores and stalls drive people away even when the sums are right |
| Gaps | 12 | Late start, 14 and 28 days away, change of trade, discount given to steady players | Seasons live on returning players, but help must not leak to everyone |
| Different people | 12 | Careless players, collectors, order-fillers, weekend and bedtime players, the two sailing routes | Real players do not all want the highest town |
| Events | 12 | Festival week output and the cost of missing it; second-season head start, newcomer's finish, gain from hoarding | Rewards that carry over are the usual way to break the next season |
| Surprise | 12 | Everyone 20% slower or faster: pace as it stands, pace after the live change, trades after it | The forecast is always wrong |

## How points are given
- Each measure has a line for full marks and a line for nothing. In between, the share is raised to the power 1.5, so a near miss earns little.
- For each part, half comes from the average over kinds of player and half from the worst-served kind. The brief says so.
- Pace scales all other parts, down to 40% and to nothing when pace is near zero. If everyone ends at the same level, nobody can exploit, choose badly or fall behind, and the other goals come free. A dead trade scales parts 3 to 8 as well. The brief says both.

## Where judgement comes in
- A steep late cost curve makes trades equal and latecomers happy, but squeezes casual and keen players together. A gentle one does the reverse.
- Carry-over and catch-up pull on the same newcomers.
- Few, large jobs respect time, but hurt people who come many times a day or only at weekends.
- Orders must be worth filling and not worth buying for.
- The live change has three numbers to mend a pace that every other number shaped.

No method is favoured: hand reasoning, own test players and automatic search can all score. Only the brief's wishes are measured. Exact full-mark lines are not given where the brief speaks in words, but each lies inside those words.

## Measured on 2026-12-24
- `reference/`: 76.6, and 75.2 to 78.7 on three other sets of seeds. It was tuned by long automatic search with this script on other seeds, so it shows about what is reachable, not what a candidate could do blind.
- `naive/`: 40.5, one draft by hand, written by the author, who already knew the game well. `fixtures/draft.json`: 13.4.
- The version 1 calibration attempt (89.5 then): 61.8. Its file had to be rounded to plain numbers, and the author filled in the festival, carry-over and live entries with plain guesses, so this is an estimate.
- The same file scored on four sets of seeds moves by 1 to 4 points. Treat smaller differences as nothing.
- 78 random valid files: best 22. All-lowest, all-highest and all-middle files: 0. Missing, broken or invalid files: 0.
- Extreme files can take a few minutes. After 10 minutes the script gives 0; run it again if the machine was busy.
