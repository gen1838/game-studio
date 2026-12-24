# Level and encounter design playbook

## What good looks like

A first time player always knows where they could go next, and learns each new thing somewhere safe before it is used against them. Every required move fits the real movement numbers with room for error. No choice, key or fall can leave them stuck. Tension climbs in steps with real rests between, and a death costs a short, fair replay. The space is proven in plain blocks before anyone decorates it.

## Principles

1. **Derive every distance from the movement code.** Real controllers bend simple physics: Celeste halves gravity near the top of a jump while the button is held, allows a jump 0.1 s after leaving a ledge and nudges the player round corners [2]. Read or simulate the real controller, then write a metrics sheet: reach at each height, widest dash, distance walked while an ability recharges.
2. **Treat the maximum as a limit, never a target.** Community guidance is no pixel perfect jumps on the main path [1], and level design teachers say to build shorter than the maximum [14]. Studio rule of thumb: main route uses at most 85% of real reach, optional routes at most 95%.
3. **Teach, develop, twist, conclude.** Nintendo's Koichi Hayashida describes building levels on this four step pattern [16]. First meeting: failure costs seconds. Next: a harder use. Then: a combination or reversal. Last: a proof of skill. One new idea per level.
4. **No dead states.** Essential items must stay available and no route may end the level without a death or an exit [1]. Search over position plus inventory, not only over rooms: "all rooms connect" says nothing about a key left above a one way drop.
5. **Start safe, end safe, respawn safe.** SuperTux's designers warn that a death within about 5 seconds of starting makes players more likely to quit, and keep enemies away from spawn and reset points [1]. Keep patrols, projectiles and timers off every checkpoint.
6. **Raise pressure in waves.** Metazelda starts each new section slightly below the last peak [9]. Left 4 Dead's director builds up, holds a peak for a few seconds, then forces a rest [22]. Draw the curve per beat and mark the rests.
7. **Set density by difficulty and prove the rests exist.** osu! sets minimum rests for easier maps, such as a gap of a beat or longer every two measures at the lowest Normal [8]. Choose a rest rule per difficulty and check it by script.
8. **Do not skip steps in difficulty.** A set may not jump over a level or spike without reason [7]. Compare neighbours: if the next beat adds two new demands, split it.
9. **Lead with the space, not with text.** Good levels rely little on words and tell the player what to do rather than how [17]. Keep the next goal visible, give the main route the clearest shape, and put bonuses off it but never make them required [1].
10. **Make the arena better than its doorway.** Players retreat to the threshold and fight from there because it is safest [18]. Put cover, pickups, height or the goal inside, open a second way in, and pull them forward.
11. **Give each fight one intended experience.** Name it in a sentence, then combine a few enemy roles that force it [14] [21]. A platformer guideline keeps it to about three enemies on screen [1]. Let players see a dangerous foe before committing, as ghost vaults do [4].
12. **Fair in context, not only alone.** Roguelike makers test a room inside real floors, because surroundings and frequency change it: a small risk placed often will happen often [3] [5].
13. **Remove no brainers.** If one option always wins, or careful play means tedious repetition, change the layout or reward [6].

## Workflow

1. **Read the brief and the locked metrics.** Output: one sentence promise, new idea, length target, difficulty slot. Check: every number has a source file.
2. **Write the metrics sheet.** See `topics/metrics-and-reachability.md`. Check: reach comes from the real rules, including cooldowns.
3. **Write a beat sheet.** One row per beat: purpose, skill asked, cost of failure, pressure 0 to 5, rest. Check: teach comes before test; there is at least one rest.
4. **Draw the route graph.** Rooms, one way links, locks, keys, checkpoints. Check: the state search finds no stuck state.
5. **Block out the whole level roughly.** Plain shapes, whole route, no art. Bethesda's teams took every level through one pass before deepening any [15]. Check: start to exit completes with real collision.
6. **Build one beat to gameplay quality.** Integrate it before making the rest. Check: another role can play it from the build.
7. **Add encounters, checkpoints and bonuses.** Check: all metrics, density and respawn checks pass.
8. **Playtest with new people.** Treat the level as a guess and the test as an experiment [19]. Check: findings are written before any fix.
9. **Fix and repeat, layout first.** Check: rerun every check after each move of geometry.
10. **Hand off.** Level data, metrics sheet, beat sheet, check results, known risks, untested parts. Only then does art start.

## Quality checks

- Every required jump, dash or climb at or below 85% of real reach; list the largest three. (Studio rule of thumb.)
- Zero reachable stuck states over position, keys and abilities.
- Nothing harmful can touch a spawn or checkpoint for the first 5 seconds. (Our reading of [1].)
- The new idea appears first where failure does not kill.
- No more than about three active enemies on screen in a platformer unless the fight is the point [1].
- Longest replay after death is stated in seconds, and timed again after any reorder. SuperTux levels run about 90 seconds with a checkpoint near the middle, just before the harder part [1].
- No blind drop without a sign that it is safe [1].
- Next goal or a clear lead is visible at every checkpoint, at the smallest supported screen size.
- In fixed step games, checks run in ticks through the shipped rules, not a copy of them.

## Common failures

| Symptom | Likely cause | First fix |
|---|---|---|
| "Every gap is under the maximum" but one cannot be made | Flat range used for a raised ledge | Recompute reach at that height |
| Second dash in a row always fails | Landing shorter than the recharge walk | Lengthen the landing or shorten recharge |
| Player stuck with no death | One way link before a needed item | Loop back up, or move the item onto the forced route |
| First death is on the new mechanic | Test comes before teach | Swap the beats |
| Death loop at a checkpoint | Patrol or timer covers it | Move the patrol start, not just the checkpoint |
| Fights happen in the doorway | Inside offers risk only | Give a reason to enter and a second entrance |
| Designer finds it easy, testers do not | Own levels feel easier than they are [1] | Play it with a handicap; test new people |

## Where experts disagree

- **Follow the four steps strictly, or break them?** Use them for short levels with one new idea. Break the pattern when players already know the idea and need surprise.
- **Unavoidable deaths.** Crawl accepts a few in a game built on fresh runs [6]; SuperTux wants levels always winnable [1]. Browser players leave quickly, so default to always winnable.
- **Plan on paper or in blocks?** Drawings help thinking but cannot prove a level works [14]. Draw the graph, then block out early.
- **Rules or taste?** osu! separates rules, which must hold, from guidelines, which may bend with a reason [7]. Do the same in reviews.

## Working as an agent

**Files and code alone:** metrics sheets, beat sheets, route graphs, level data, reach and stuck state searches, density and rest checks, solver bots, overlap checks. **Needs outside tools:** a browser to see framing, screenshots at small sizes, real input. **Only people can judge:** whether it is fun, readable, tense or fair. A script that completes a level proves it possible, not good. Never write that a playtest happened unless one did. The look of places belongs to `environment`; agree on sight lines and silhouettes, and keep collision with you.

When reviewing, say what the issue is, why it matters and how to fix it, with the exact place [11]. Treat a changed level as unreviewed [12].

## Study next

- What margin do touch players need compared with keyboard and gamepad?
- How well do solver bots predict where people die?
- How short can a teaching beat be before players miss it?
- Which rest lengths keep browser players from leaving?
