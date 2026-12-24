# Simulating a small economy

Read this before setting or changing prices, rewards, costs or odds.

## Three models, in this order

1. **The average table.** One row per run: income, costs, purchases, balance. It takes minutes and catches runaway growth, early endings and pointless upgrades.
2. **The bad case.** The same table with the lowest reward every time. It catches dead ends. For a short sequence with few outcomes, work out the exact chance instead.
3. **Many random players.** Only when luck and choice interact in ways the first two cannot show. Record the seed.

Go to the next only if the previous one passes. A complicated model of a broken rule wastes time.

## Write the order of events first

Most mistakes come from order, not arithmetic. Decide and write down:

- When is a reward paid, and when is a cost taken?
- What happens if the player cannot pay? Nothing, a debt, a free basic version or a dead end?
- Can the player buy between reward and cost?
- Do upgrades apply to failed runs?
- Is a purchase made as soon as possible, or does the player save?

Two people using the same numbers with a different order will get different answers.

## The basic sums

- **Average reward** = each value times its chance, added together.
- **Net per run** = income minus the costs that must be paid.
- **Payback** = price divided by extra income per run.
- **Runs to afford** = what is still missing, divided by net per run, rounded up.
- **Chance of at least one success** in *n* tries = 1 minus (1 minus chance) to the power *n*.

That last one surprises people. With a 1 percent drop, 37 percent of players still have nothing after 100 tries, and one in ten needs more than 229.

## Growth check

If each purchase raises income, compare how price and income grow. Kongregate's idle game articles describe the usual shape: prices grow exponentially while production grows more slowly, so progress eventually stalls and needs a new layer [18]. As a yardstick, a price rising 7 percent per level doubles about every 10 levels; at 15 percent, about every 5. If price is flat and income climbs, progress runs away.

## Worked example: averages that hide a dead end

A café game. The player starts with 20 coins. Opening for a day costs 15, paid first. A good day (70 percent) earns 30. A bad day earns nothing. If the player cannot pay 15, the game cannot continue.

**Average table.** 0.7 x 30 - 15 = +6 a day. After ten days the average player should have 20 + 60 = 80 coins. It looks healthy.

**Bad case.** One bad day at the start leaves 5 coins, less than the 15 needed. That is 30 percent of new players finished on day one.

**Exact chance** of being stuck within ten days, by following every possible balance:

| Starting coins | Stuck within 10 days |
|---|---|
| 20 | 41% |
| 30 | 17% |
| 45 | 6% |
| 60 | 2% |

Same average profit, very different game. Reasonable fixes: a higher starting balance, a small income on bad days, or a free basic opening. Changing the income of a good day would improve the average and still leave a player who starts badly stuck.

## Player types worth running

- **Unlucky beginner:** fails early and often.
- **Efficient expert:** never fails, buys the best payback first. Shows when content runs out.
- **Spender:** goes to zero at every chance, then has a bad run. Shows dead ends after the opening.
- **Saver:** buys nothing until the biggest item.
- **Grinder:** repeats the safest activity. Compare earnings per minute with the fun route.

## How many random runs

For a simple yes or no result, the margin shrinks with the square root of the number of runs. If about 30 percent get stuck, 1,000 simulated players give a margin of roughly 3 points either way and 10,000 give roughly 1. Exact calculation is better whenever the outcomes are few.

## Before you trust it

- Reproduce the current game first. If the model cannot match what players already did, fix the model.
- Check conservation: starting balance plus earned minus spent equals the final balance, for every player.
- Change one number and predict the direction before running. A surprise means a mistake or a lesson.
- Say what is missing. Models leave out boredom, mistakes, delight and learning.

## What to record from real play

For each gain and loss: amount, balance afterwards, reason, item and progress [2]. Then report median wallet, worst tenth, number stuck, first purchase and time to the last one. A total of earned against spent can look level while one group is broke and another has nothing left to buy.

Numbers in brackets refer to `../references.md`.
