# Economy and balance: playbook

## 1. What good looks like

A strong economy designer can say where every coin comes from, where it goes and what the player feels at each point. Prices create real choices, saving has a purpose and a bad streak never ends the game. Runaway growth and dead ends show up in a model before players meet them. Reports show the unlucky and the skilled player, not just the average one. Where real money is involved, players know exactly what they are paying for.

## 2. Principles

1. **Start from a design problem, not a currency.** A good proposal names the friction today and shows how money fixes it; "money for its own sake" is not a reason [5]. *Apply:* write the behaviour you want. If the loop works without a currency, do not add one.
2. **Give the currency something to want.** Daniel Cook's advice is to work from what players value and settle early what gives resources their worth [17]. *Apply:* name the thing players save for before setting any reward.
3. **Map every source and every sink.** Log amount, balance afterwards and reason for each. In a persistent economy, total sources minus sinks should stay close to zero [2]. *Apply:* draw the flow first, and plan a drain for each new source [1].
4. **Anchor prices to one everyday thing.** Cataclysm prices goods against a common ration, uses daily income levels as benchmarks and sets a hard ceiling [4]. *Apply:* pick one unit, usually "minutes of normal play" or "cleared runs", and show every price in it.
5. **Check payback on every upgrade.** Payback is price divided by extra income per run. Very short means everyone must buy it; longer than the player will stay means nobody should. *Apply:* list paybacks side by side and look for the outlier.
6. **Look for loops that feed themselves.** Income that buys more income speeds up. Idle games answer growing production with prices that grow exponentially [18]. *Apply:* find each loop and name what stops it: rising price, diminishing returns, a cap or an ending.
7. **Protect the player who is losing.** If failing costs money and money is needed to try again, losing leads to more losing. *Apply:* work out the worst run of luck, not the average one, and confirm the player can still play.
8. **Do the expected value sums yourself.** Multiply each value by its chance and add. Even official examples slip: one Roblox page multiplies by the wrong percentage in its working [1]. *Apply:* recalculate every number you are handed.
9. **Then look past the average.** One mean can hide two different groups. Roblox splits wallets by type of player [2]. *Apply:* report the middle player, the worst tenth and anyone who is stuck.
10. **Do not reward dull play.** If the safest repetitive activity pays best, players will do it and enjoy the game less [6]. *Apply:* compare pay per minute across activities, including the boring ones.
11. **Expect hoarding and exploits.** Ultima Online tied what the world could produce to what players used up; they hoarded, and supply froze. A duplication bug later caused heavy inflation [19]. *Apply:* ask how each rule could be farmed, copied or stockpiled.
12. **Protect the core loop from the market.** Blizzard closed Diablo III's auction house in 2014, saying it undermined killing monsters for loot [20]. *Apply:* check that the best way to earn is the fun way.
13. **Be open about paid chance.** Roblox requires the numeric odds of every outcome before purchase, including where paid currency is used and where luck changes [9]. Apple and Google also ask for odds before purchase [21, 22]. *Apply:* treat any real-money or paid-random idea as an owner decision that needs legal review.

## 3. Workflow

1. **State the job.** *Output:* the behaviour, session length and player types the economy serves. *Check:* two or three targets with numbers, such as "every upgrade pays back in 4 to 12 runs".
2. **Draw the flow.** Sources, sinks, converters and stores of value. *Check:* every value in the rules file appears once.
3. **Check the inputs.** Recalculate averages, totals and stated claims. *Check:* mismatches are listed before design starts.
4. **Build the simplest model.** Average player first, by table or script. *Check:* it reproduces today's behaviour before you use it to predict. See `topics/simulation.md`.
5. **Stress it.** Worst luck, best play, a player who saves, one who spends to zero, one who repeats the safest task. *Check:* nobody is stuck and nothing grows without limit.
6. **Compare choices.** Payback and value per price. *Check:* no option is best in every situation.
7. **Change little.** Fewest numbers that meet all targets, then rerun everything. *Check:* a before and after table covers every target.
8. **Hand off.** Rules file values, model, assumptions, events to log and one playtest question. Integrate one example before pricing a batch.
9. **Watch and adjust.** Compare real flow with the model. Correct the model first, then the game.

## 4. Quality checks

- Every price is also shown in runs or minutes.
- The worst legal streak at the start leaves the player able to continue.
- Every upgrade's payback is inside the agreed range, or the exception is explained.
- Time to own everything is known, and so is what coins are for afterwards.
- Chances add up to 100 percent.
- No reported average comes without a median and a count of stuck players.
- The model states run count, random seed and what it leaves out.
- Tests with players have a hypothesis, a fixed end and enough people. Roblox warns that games under about 1,000 daily users struggle to get useful results, and that early numbers mislead because change itself is novel [8].

## 5. Common failures

| Symptom | Likely cause | First fix |
|---|---|---|
| Players quit after a few losses | Retry costs more than a loss earns | Lower the cost or guarantee a floor |
| Everyone buys the same thing first | Payback far shorter than the rest | Raise its price or shrink its effect |
| Wallets grow and nothing sells | Shop is finished or dull | Add things worth wanting, or lower rewards |
| Spending collapses after an event | Event flooded the main currency | Use a separate event currency and shop [1] |
| Average looks fine, reviews are angry | Two groups in one mean | Split by outcome and experience |
| Added bounty narrows play | It pays players to skip the main job | Pay for the core activity [7] |
| "The odds are rigged" | Long unlucky streaks | Consider shuffle bags, which limit streaks [11] |

## 6. Where experts disagree

- **Balanced flows or generous flows.** Roblox aims for sources close to sinks [2]; Cook favours sinks somewhat larger than sources [17]. *Choose:* near balance for lasting or shared economies. A short single-player game may run a surplus if it ends before coins lose meaning.
- **Capped or endless sinks.** One-off purchases are satisfying but run out and demand more content [17]. Endless sinks last but can feel like tax. *Choose:* one-off for games with an ending; repeatable for games without one.
- **Pure chance or controlled chance.** Independent rolls are simple and honest; shuffle bags smooth streaks [11] but change what the stated odds mean. *Choose:* smoothing when a streak would stop progress, and say so.
- **Model or market.** A formula shows the shape of growth but not how it feels to play (studio view). *Choose:* model to reject bad options, play to choose between good ones.

## 7. Working as an agent

**Alone:** flow maps, tables, exact odds, models, proposed values and tickets in `project/economy/`. **Needs others:** the designer to approve targets and write final rule values, gameplay to log events, QA to confirm them in the build. This role's command list does not include running its own scripts, so show sums step by step or ask for the script to be run; never report a simulation you did not run. **Only a person:** whether saving feels good, whether a price feels fair, and every decision about real money.

For browser games without accounts, coins stored locally can be edited or lost. Fine for solo play; never use them for anything competitive or paid.

## 8. Study next

1. What payback range feels right in sessions of under ten minutes?
2. How much bad luck do players accept before they stop?
3. Which small set of logged events tells us most?
4. What keeps coins meaningful after the last purchase?
