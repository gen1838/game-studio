# Balance the economy of Saltglass

Saltglass is a cosy harbour-town game played in 84-day seasons. Players fish, blow glass and send out ships, trade the goods, and raise their town. The rules are programmed. The numbers are yours.

**Deliver `economy.json` in this folder.** Only that file counts.

In `fixtures/` you have:

- `RULES.md`: the rules in words. `sim.mjs`: the season simulator, with the allowed range of every number. We judge your file with this same simulator.
- `players.mjs`: three simple players. `run.mjs`: plays them (`node fixtures/run.mjs`).
- `draft.json`: the last designer's draft. It is a valid file and a poor economy.

You may write and run any code here with Node 22. Nothing can be installed and there is no web. The machine is shared: use at most two processes at a time. Plan for about 25 minutes.

## Who will play

We play full seasons with our own players on our own seeds. The three in `players.mjs` are not among them. Ours are mostly sensible: they put a tool first while it pays for itself within a fifth to a half of the days left (a third is typical), otherwise save for the town, and handle the market with care.

Their timetables: the three in `HABITS` (casual, regular, keen), people who play only at weekends but several times a day, and people who play once a day at bedtime.

"Finish" below means `game.progress` at the end of a season, averaged over seeds.

## What we want players to experience

Each heading is worth 12 to 14 of 100 points. Where a goal covers several kinds of player, **the one you serve worst alone decides half of the points**. A near miss earns little. The goals pull against each other, and we do not expect all of them to be met. If everyone finishes at much the same level, nothing else means much, so when the pace is off, all the other points shrink with it. A dead trade shrinks them too.

**1. A good pace (14).** A regular player finishes around town level 26, a casual one around 19 and a keen one around 31. The first week flies by and each level then takes a little longer: a regular player is near level 6 after one week, 14 after four and 21 after eight. Casual players are near 4, 10 and 15 on those days, keen ones near 7, 17 and 25. Different sensible styles should all fit.

**2. Every trade is a real choice (14).** Someone who only fishes, only blows glass or only sails gets about as far as the other two, early on as well as at the end. Someone who dislikes one trade and skips it loses two levels at most. Doing all three is the best plan, but not by so much that it becomes compulsory (three levels is the most we would accept).

**3. No loopholes (12).** Trying everything the rules allow gains next to nothing over honest, sensible play. Trading or filling orders without working makes almost no money. No chain of actions creates coins on the spot.

**4. It respects people's time (12).** A visit is a handful of jobs (casts, collections, sailings), about a dozen at most, for the busiest player too. Nobody waits much more than a week for their next purchase, and frequent players wait less. Earnings grow clearly from week 2 to the last two weeks, by three to six times. Coins and goods get used: about two days' worth lying around is plenty.

**5. Life happens (12).** Someone who starts four weeks late ends three or four levels behind, no more. Two weeks away costs about a level, four weeks two or three. A one-trade player can change trade halfway without regret. Being away is never the better plan. People who never fall behind should pay full price: catch-up help is not for them.

**6. Different people have a good time (12).**
- Careless players, who buy whatever they can afford, notice it but do not give up: about three to seven levels.
- Collectors, who want every tool as high as possible, really do get clearly more tools (a quarter more) and pay for it with a few town levels, not with their season.
- Neighbours, who come to fill orders, can fill most of them without falling behind. Ignoring orders is a small loss, not nothing and not a disaster.
- Weekend and bedtime players do about as well as casual ones, not better than regular ones, whichever trade they like.
- Among people who only sail, the deep route suits casual players and the coast route keen ones, by a margin they can feel.

**7. Things to look forward to (12).** The festival week feels like a feast: a third more output than a normal week, or somewhat above that. Missing it is a pity, not a catastrophe. In a second season, last season still counts: a returning player is clearly ahead of a newcomer after four weeks (a level or more), but by the end the newcomer has nearly caught up (and is never ahead). Saving up in the last weeks of a season for the next one is not a trick worth knowing.

**8. We may have guessed wrong (12).** Real players may make 20% less or 20% more than the simulator says. Your economy should bend, not break. You also get one live change on day 28 for each case (`live.slow`, `live.fast`: up to three numbers each). It should bring the pace of weeks 8 and 12 back to goal 1 without spoiling goal 2.

Where you cannot have everything, choose the best balance.
