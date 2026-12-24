# Balance the economy of Saltglass

Saltglass is a cosy harbour-town game played in 84-day seasons. Players fish, blow glass and send out ships, trade the goods, and raise their town level. The rules are programmed. The numbers are yours.

**Deliver `economy.json` in this folder.** Only that file counts.

You have, in `fixtures/`:

- `RULES.md`: the rules in words.
- `sim.mjs`: the season simulator, with the allowed range of every number. We judge your file with this same simulator.
- `players.mjs`: three simple players. `run.mjs`: plays them (`node fixtures/run.mjs`).
- `draft.json`: the last designer's draft. It is a valid file and a poor economy.

You may write and run any code here with Node 22. Nothing can be installed and there is no web. Plan for about 20 minutes.

## How we will judge it

We play full seasons with our own players, on our own seeds. The three in `players.mjs` are not among them. Ours keep the same visiting habits (`HABITS`: casual, regular, keen), but most of them think: they plan what to buy, know when an upgrade pays back, and handle the market sensibly. Some follow one trade, some mix. Some are careless. Some look for any loophole. Some start late, go away or change their mind. So test with players better than the ones we gave you.

Our sensible players put a tool first while it would pay for itself within a fifth to a half of the days left (a third is typical). Otherwise they save for the next town level.

"Finish" means `game.progress` at the end of the season: the town level plus the part of the next one already in hand. Figures are averages over seeds. Closer is better throughout: a near miss earns part of the points. In goals 1 to 4 the kind of player you serve worst (casual, regular or keen) counts extra.

### 1. Pace (22 points)
Town level of a sensible player who uses all three trades, within about one level:

| End of day | 7 | 28 | 56 | 84 |
|---|---|---|---|---|
| Casual | 4 | 10 | 15 | 19 |
| Regular | 6 | 14 | 21 | 26 |
| Keen | 7 | 17 | 25 | 31 |

Everything else assumes a season of roughly this shape, with three living trades. If the pace is far off or a trade is dead, the points for the other goals shrink too.

### 2. Every trade is worth choosing (18 points)
For each habit, players who work only one trade (and buy the rest at the market) should finish within 1.5 levels of each other, whichever trade it is, and be no more than 2 levels apart on day 28. Using all three should be as good as the best single trade, and at most 3 levels better.

### 3. No loopholes (18 points)
- A player who tries everything the rules allow should finish at most 1 level above the best honest, sensible player with the same habit.
- Someone who does no work and only trades, fills orders with bought goods, or both, should make almost nothing: under 3% of what normal play earns.
- Buying and reselling goods, or buying and dismantling tools, must never create coins on the spot.

### 4. Steady flow (14 points)
- Longest wait between two purchases (a tool or a town level), up to the last day: casual 8 days, regular 7, keen 6. This holds for specialists too.
- A day's output (goods made, at normal prices) should be 3 to 6 times higher in the last two weeks than in week 2.
- Players should not sit on a pile: coins and goods held at midnight stay around 2 days of output or less, from week 4 on.

### 5. Late, returning and switching players (16 points)
Compared with the same player who played the whole season:

- starting on day 28: at most 3 levels behind at the end;
- away for two weeks in mid-season: at most 1 behind; away for four weeks: at most 2;
- a specialist who changes trade on day 42: at most 2 behind.

Being away must never end up better than playing. The help is for people who fell behind: regular and keen players who never miss a week, specialists included, should pay nearly full price for town levels.

### 6. Choices matter (12 points)
- A careless player, who buys whatever is affordable, should finish 2.5 to 6 levels behind a sensible one: enough to notice, not enough to quit. Never upgrading tools should cost at least 3 levels.
- Among players who only sail, the deep route should suit casual players and the coast route keen ones, each by at least half a level.
- Ignoring orders should cost 0.5 to 2.5 levels.

These goals pull against each other. Where you cannot meet them all, choose the best balance.
