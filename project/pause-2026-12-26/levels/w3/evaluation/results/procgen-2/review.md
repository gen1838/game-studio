# Is the daily map ready?

**No. Do not go live with this generator.** It repeats maps on neighbouring days, builds different maps for different graphics settings, misses the biome target, and accepts maps where a player can get stuck. The fixes are in `generator.md`. They need a new batch before launch, because the current pass rates come from the faulty check.

I read the fixtures and worked by hand. No code was run.

## Against the brief

| Brief | Verdict | Evidence |
|---|---|---|
| New map each day | FAIL | 12 days gave 9 different maps |
| Same map on every device and setting | FAIL | Decor density changes where keys go |
| Each biome on 22% to 28% of days | FAIL | Expected: reef 36%, pine 32%, ash 10%, fen 22% |
| Never stuck, whatever the player opens | FAIL | Days 2 and 10 can both be lost |
| Keep gates that lead only to a view or shell | PASS today, at risk | All three maps have one. A stricter check may reject such maps more often |
| Ready within 250 ms | PASS on paper | 5 attempts at 6 to 7 ms is at most 35 ms. Not timed on a phone |

### Repeated maps

A retry uses `seed + 1`, which is the next day's seed. The final seed is `seed + attempts - 1`.

| Days | Final seed | Logged map |
|---|---|---|
| 3 and 4 | 4104 | fen, 13 islands, 4 gates |
| 7, 8 and 9 | 4109 | reef, 15 islands, 5 gates |
| 12 and 13 | 4113 | pine, 14 islands, 4 gates |

Day 13 is not in the log, but its first seed is 4113, which already passed on day 12. At the batch's 62.5% pass rate, about 134 of the season's 364 next-day pairs would match.

### Different maps by setting

Decor takes one random draw per item, from the same stream, before keys are placed. Low, medium and high therefore place keys differently. A map can then pass on one setting and fail on another, which changes the retry and so the whole map, biome included. The leaderboard would compare different puzzles. The log covers medium only.

### Biome balance

The biome is picked again on every retry, so biomes that fail often are thrown away.

| Biome | Pass rate | Share of passing maps | Target |
|---|---|---|---|
| reef | 90% | 36.0% | 22 to 28% |
| pine | 80% | 32.0% | 22 to 28% |
| ash | 24% | 9.6% | 22 to 28% |
| fen | 56% | 22.4% | 22 to 28% |

Counting the maps that ship after five failures moves these by less than half a point. A fair random pick each day would not be safe either: over 365 days one biome's share varies by about 2.3 points (one standard deviation), against an allowance of 3. The biome needs a schedule.

### Maps that can be lost

`validate` asks whether **some** order of gates reaches the lighthouse. The brief asks that **every** order does.

There is a second hole. If all five attempts fail, the loop ends and the last failed map ships. The chance is 0.375^5 = 0.74% a day, or about 2.7 days a season. The log would show `attempts` 5, the same as a pass on the fifth try.

## The three maps

| Day | May it ship? | Why |
|---|---|---|
| 2 (seed 4102) | **No** | Open G2 first. The only key is spent, Shell Cove has none, and G1 stays shut |
| 6 (seed 4106) | **Yes**, as a stored map | Three keys, three gates. G2 first leaves 1 key, G1 returns 1, and G3 opens. G1 first leaves 2 keys, enough for both G2 and G3 |
| 10 (seed 4110) | **No** | G1, G2, G4: keys held go 2, 1, 1, 0. G3 and G5 are shut. Any order that opens both G1 and G4 before the lighthouse loses |

Day 6 passes on its rules. The new seeds will not produce it again, so store it if you want to use it. One extra key on Landing would make days 2 and 10 safe; both repairs are in `cases.json`.

## Before launch

1. Build the changes in `generator.md` and pass `cases.json`.
2. **Run the batch again with the new check**, by biome. The rates above are upper limits: two of the three passing maps shown here fail the real rule. Three maps are too few to estimate the new rates.
3. Generate all 365 days ahead with `releaseCheck`, at all three decor settings and on at least two browser engines or devices.
4. Time 30 attempts on the slowest phone.
5. Compare how many maps have view gates before and after. If the share drops, add keys to those maps. Do not remove the views.

Still unknown: the new pass rates, phone timing, whether `Rng` matches across devices, and whether players find the maps varied. People must judge the last one.
