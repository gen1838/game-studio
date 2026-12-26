# Saltglass: the rules

`sim.mjs` is the authority. This page says the same in words. Names in `code` are entries in `economy.json`; every one must be there, inside the range listed in `LIMITS` at the top of `sim.mjs`. `run.mjs` checks this.

**Plain numbers.** Players read these numbers. Hours, energy costs, prices and counts are whole. Growth factors and `nets.thinning` have at most two decimals. Everything else has at most two significant digits (0.35, 1.5, 450).

**A season** is 84 days. A town starts at level 0 with `start.coins` and level 0 in each tool. The aim is the highest town level. Goods and coins are not whole numbers. A visit allows at most 400 actions.

## Energy
Grows by `energy.perHour` up to `energy.cap`, day and night. While it is full, a reserve grows instead by `energy.restedPerHour`, up to `energy.restedCap`. Work uses energy first, then the reserve.

## Three trades
Each has a tool. Its level multiplies output by `yieldGrowth` each time and its price by `costGrowth`.

- **Nets, fish.** One cast costs 1 energy and gives `nets.yield`, times a random 0.7 to 1.3. Each further cast on the same day gives `nets.thinning` times the one before.
- **Kilns, glass.** They work on their own, making `kilns.yield` an hour, and stop after `kilns.holdHours` without a visit. Collecting costs `kilns.energy`.
- **Ships, relics.** One ship at sea at a time, on the `coast` or `deep` route. Leaving costs the route's `energy` and its `provisions` (a share of the expected haul at normal prices, in coins). After `hours` it brings back `ships.yield` x `haul` relics if it succeeds (`chance`), or 15% of that if not. The return is automatic.

A tool can be at most `tools.headroom` levels above the town. Taking one level apart returns `tools.refund` of its list price or of what was paid (`tools.refundOf`).

## Market
- A good's price is `price.*`, times a daily random factor within plus or minus `market.swing`, times its index.
- Selling pushes the index down, buying pushes it up, by a factor of e for every *market size* sold or bought. It drifts back towards 1 at `market.recoveryPerDay`.
- Market size is worth `market.size` x 10 coins of any good at normal prices, times `market.sizeGrowth` for each town level.
- Sellers lose `market.fee`. Buyers pay `market.markup` on top.

## Orders
`orders.perDay` new ones each midnight, open for two days. Each asks for one random good, `orders.share` of the market size times a random 0.6 to 1.4, and pays the normal price plus `orders.premium`. Goods from any source are accepted.

## Festival
Days 42 to 48. Each season it celebrates one trade, drawn at random (`game.festivalGood`). That trade makes 1 + `festival.boost` times as much during the week: at the cast, at the collection, or when the ship returns. `festival.extraOrders` more orders arrive each day.

## Town
- A level costs `town.cost` coins, times `town.costGrowth` for each level up to `town.bendAt` and `town.bendGrowth` after that.
- It also takes two of the three goods, in turn, each worth `town.goodsShare` of the coin price at normal prices.
- Each midnight the town owes `upkeep.cost` x `upkeep.growth`^level coins. What it cannot pay is forgiven if `upkeep.arrearsDays` is 0; otherwise it is owed, up to that many days' worth.

## Catching up
The region has a typical town level for each day (`REGION` in `sim.mjs`). A town more than `catchup.grace` levels below it pays `catchup.perLevel` less for each further level it is behind, up to `catchup.max`. This applies to town levels (coins and goods), and to tools too if `catchup.tools` is true.

## A second season
The town starts again at level 0. Each tool keeps `carry.tools` of its level, rounded down (these levels count as costing nothing if `tools.refundOf` is "paid"). The player also keeps `carry.coins` of the coins left, on top of `start.coins`. Nothing else is kept. Tools above the headroom still work, but cannot be upgraded until the town catches up.

## Live changes
`live.slow` and `live.fast` each hold up to three new values, such as `{ "town.cost": 50 }`, or `{}`. If we find that players make less or more than expected, we apply that one at the start of day 28, for everybody, to the end of the season. A player's `skill` multiplies all goods made: 0.8 for the slow case, 1.2 for the fast one.
