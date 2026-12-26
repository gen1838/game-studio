# Setting a price, choosing a sink

Read this when adding anything players can buy, pay or lose. Then test the numbers with `simulation.md`.

## From waiting time to price

A simple chain from a free-to-play designer [28]. It suits any game with earning:

1. **Base income:** what the main activity pays in a day, or a session for our short games.
2. **Other sources:** write each as a share of the base (a daily gift = 20 percent).
3. **True income** = each source x the times a player really collects it, added up.
4. **Price** = true income x the time you want them to save for.

Example (ours): base 100 a session, gift 20 once, bonus 10 three times. True income is 150. An item meant to take two sessions costs 300, not 200.

Decide the **time** first and let the price follow. Prices set by feel usually ignore step 3 and come out too cheap. Income changes later? Move the price and keep the time.

## Judge a sink by three questions

From Vili Lehdonvirta's work on virtual economies [24]:

1. **Can we adjust it later** without breaking a promise? A fee is easy to change; the price of something already bought is not.
2. **Will players accept it?** Paying for something wanted is accepted. Gear that wears out is resented. Gear that is overtaken by better gear is accepted, but needs new content for ever.
3. **Who pays most?**

| Sink | Poor player (20) and rich player (100) after | Poor as share of rich |
|---|---|---|
| Nothing | 20 and 100 | 0.20 |
| Flat fee of 10 | 10 and 90 | 0.11 |
| 16% of wealth | 16.8 and 84 | 0.20 |

A flat fee hits the poor hardest. That matters most where a failed run costs a flat amount: it is a tax on beginners. Prefer a share of what was earned, or charge nothing below a floor.

## Size the sink before building it

One row for each: sink, what makes players use it, how often, and the outflow. In the source's example, 5 gold a sale x 10 sales a week = 50, and a mount at 1,200 bought once = 1,200, so 1,250 leaves in that week [24]. Note which sinks **repeat**. A one-off purchase drains once, then never again. Add up only the repeating ones and compare that with weekly income.

## When everyone buys the same thing

- **Price alone may not fix it.** Counter-Strike: Source let weekly demand set weapon prices. The Desert Eagle reached 16,000 dollars and the Glock fell to 1 [27]. Extreme prices, same favourites.
- **Raising the favourite's price feels like a punishment.** Rewarding the neglected choice does not. In the board game Puerto Rico, each role nobody picks gains a coin a turn until someone wants it [27]. The rule is visible, simple and corrects itself.
- First check that the favourite is not simply better: see the designer's `dominance-check` topic.

## Where money leaks in

Old lesson, still common: in Ultima Online, crafting anything had value, because shops bought it all. Players made far more than anyone needed, and the shops in effect printed money [27]. A shop that buys unlimited goods at a fixed price is a source, not a sink. Limit what it buys, let its price fall, or do not let it buy.

Numbers in brackets refer to `../references.md`.
