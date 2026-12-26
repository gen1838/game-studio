# Telemetry for small browser games

Sources are in `../references.md`. Numbers without a source are rules of thumb.

## Decide whether you need it

With fewer than a few dozen players, watching a recording teaches more than a chart. Use local logs in playtests first: they answer the same questions, stay on the machine, and need no server. Send data over the network only when a question truly needs many players, and only after the owner has approved it.

## Work backwards from questions

| Question | Signal | Events |
|---|---|---|
| Do players understand the recharge? | Presses rejected at the second gap, and whether the next press is on time | `dash_rejected`, `dash_ready`, `dash_started` |
| Where do they fail? | Falls by location | `landed`, `fell` |
| Do they give up? | Starters who never clear, and the last thing they did | `run_started`, `cleared`, `session_end` |
| Is it the device? | Failures by input type and frame time | `session_start` |

If you cannot name the choice that an event would inform, do not add it.

## Event design

- **Name by player action, past tense, one style.** `dash_rejected`, not `btnErr2`. Do not keep both `level_start` and `started_level`.
- **Keep names few and put detail in fields.** Building a name from level, weapon and damage creates millions of names. GameAnalytics uses exactly this as a warning, and asks for numbers to be sent as values [21][22].
- **Give every event the same envelope:** `schema_version`, `build_id`, `session_id` (random, new on each visit), `seq` (1, 2, 3), `t_ms` since the session started, `input_type`.
- **Use the simulation's own events.** Do not recompute state in the analytics code. One Dash has them in `game/rules/DASH_EVENTS.json`.
- **Note known gaps.** `dash_rejected` holds a tick and a reason but no position. The last `landed` event names the solid, so "after `landed` on `island`, before the next `dash_started`" isolates the second gap.
- **Never change what an event means.** Add a new name or raise `schema_version`.

Example:

```json
{"schema_version":1,"build_id":"test-787ee70a8961","session_id":"r4nd0m","seq":17,"t_ms":14230,"input_type":"keyboard","event":"dash_rejected","reason":"cooldown","last_solid":"island"}
```

## Losing the end of the session

Players close the tab, so the final events are the easiest to lose, and players who quit are the ones you most need.

- Do not rely on `unload` or `beforeunload`. Mobile browsers often never fire them.
- Flush when `visibilitychange` reports the page as hidden, using `navigator.sendBeacon()`. The queue holds up to 64 KiB [17].
- Hidden does not always mean finished. A player may come back, so treat the last flush as the end, not the first.
- Use `seq` to find holes. Missing numbers estimate loss when no server event exists to compare with [11].
- Treat client clocks as unreliable. Stamp the time on arrival as well [19].

## Before you read a chart

1. Do sessions match across sources, for example portal visits and `session_start`?
2. Are there duplicates, gaps in `seq`, negative or impossible times?
3. Are test runs, bots and team sessions removed? Automated QA runs must send a flag, or no data at all.
4. Is only one build in the chart?
5. For an A/B test, does the split match the plan? With a planned 50/50 split, 1,000 against 1,150 gives p of about 0.001 (own calculation), which means the assignment or logging is broken. Do not explain it away.
6. Are quitters in the base? Report starters, reached, failed, cleared.

Then look at a chart for each step (a funnel) before any average. Use medians and the full spread. In Emily Greer's worked example, one big spender makes the averages differ by 42% while the medians are equal [30].

## Reading results honestly

- Players who used a feature and stayed longer do not prove that the feature keeps players. Keen players use more of everything. The Project Gotham Racing 4 study found such patterns and suggested design changes [12]. Treat ideas like these as hypotheses to test.
- **Split by when people arrived.** The keenest players come first, and people who start on a Saturday differ from those who start on a Tuesday. Compare the same week and the same day after starting, never "before the patch" with "after" [30].
- **Split new from old players.** The same change can please one and annoy the other, and the average hides both [30].
- **Watch the thing you want, not the step before it.** A simpler shop raised the share of buyers by 9% and cut income by 11% [30].
- **Do not carry a result to another platform.** A version that won by 47% on one lost badly on another [30].
- Most tests show no clear change [30]. Report that as a result.
- Small games rarely have the traffic for A/B tests. A move from 40% to 42% needs about 9,500 players in each group (own calculation: two sided 5% test, 80% power). Below that, fix problems you can see.
- One segment in twenty will look significant by chance at the usual 5% level [11]. Decide segments before looking.
- An early jump may be curiosity. Check whether it holds on later days and visits [11][20].

## Privacy

- Collect no names, emails, chat, IP addresses in the data set, exact location or fingerprint. Say what is collected in plain words before play.
- Writing an ID to local storage can itself need consent. In the UK, guidance reported as final in April 2026 covers local storage, and its exception for statistics does not cover providers that use the data for their own purposes [24]. Rules differ by country, so ask for legal advice before launch.
- If children under 13 may play, US rules (COPPA) apply to lasting identifiers as well as names [26]. The owner needs advice first.
- Set a deletion date and name the person who will do it.
- Third party analytics scripts are code running in our game. Prefer our own small logger.
