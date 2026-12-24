# NPC behaviour playbook

## What good looks like

Players can read what a character is about to do, believe why it did it, and answer in time. Opponents press hard yet take turns, so a loss feels earned. Companions stay close, useful and out of the way. When a plan fails, the character does something sensible instead of standing still. All of it fits a fixed slice of the frame, even in the worst frame, and every decision can be explained from a log.

## Principles

1. **Start from the player's experience, not the technique.** Write what the player should feel, notice and be able to do. Then list the few behaviours that produce it. Cleverness nobody can see is wasted cost.
2. **Give the player time to answer.** Old shooters already did this: Quake monsters play a sight sound and wait 1 second before a first ranged attack, though melee is exempt [2]; DOOM monsters hold ranged fire until a reaction counter runs out, unless they were just hit [1]. Add cue, travel and active time, and compare it with the reaction time plus the time the defence needs to start.
3. **Limit how many attack at once.** Half-Life squads share two engage slots [3]; Half-Life 2 soldiers use two attack slots and wait for a free one [4]. Kingdoms of Amalur budgets the total weight of creatures close to the player and, separately, of attacks under way [15]. Everyone else needs a visible job: circle, flank, taunt, take cover.
4. **Every reservation has an owner and a way out.** gdx-ai's notes stress that cancelled tasks must free what they hold [6]. Release tokens in the state's exit step, and on stagger, death, removal and lost target. Add a time limit as a safety net.
5. **Use what the character knows, not what the game knows.** Store last seen place, time and certainty. Limit sight by angle, range and walls. In DOOM sound spreads through open areas and is stopped by closed doors [1]. Cheat only to help the player, and rarely [18].
6. **Say it out loud.** F.E.A.R.'s soldiers felt coordinated largely because they announced what they were doing [16]. Give each important decision a cue: pose, sound, short line. Limit repeats: Half-Life 2's code spaces alerts by 10 s, though a comment there says the line may never play [4].
7. **Plan for failure.** Valve's soldier code picks a fallback when no attack slot and no cover is available, so nobody stands idle [4]. For each action write what happens if it cannot start, is interrupted or takes too long.
8. **Choose the simplest structure that holds the behaviour.** State machines suit a few clear states [7]. Trees suit success, failure and priorities; a mix is normal [6]. Scoring suits many comparable choices [17]. Planners suit many ways to one goal [16].
9. **Stop flip-flopping.** Use different limits to enter and leave a state, a minimum time in each choice, or a bonus for the current one. Scored choices near a tie need this most.
10. **Refresh on a schedule.** Source checks for players every 0.15 s and for other characters every 0.25 s or slower [5]. Do not ask for a new path every frame; do it when the target has moved enough, and spread agents over frames [8].
11. **Budget the worst frame.** Averages hide the frame where every agent plans together. Browsers flag main thread work of 50 ms or more as a long task [11], but a 60 frame game misses frames far earlier, at 16.67 ms for everything.
12. **Vary within limits.** Small random differences in timing and choice hide the pattern. Use the seeded generator so that a bug can be replayed.
13. **Build the debug view first.** Show state, reason, target, token, path and last sensed place. Engines ship such overlays [20], and a Pac-Man remake shows each ghost's target and allows rewind [13].

## Workflow

1. **Write the behaviour brief.** Role, what the player should feel, how to beat it, what it must never do. Check: a designer can say how the player wins.
2. **Fix the fairness numbers.** Cue, active, recovery, range, attack limits, player reaction and defence time. Check: the sum in `topics/attack-coordination-and-fairness.md` passes for the slowest group you support.
3. **Set the budget.** Agents on screen, milliseconds in the worst frame, paths per frame. Check: agreed with `performance`.
4. **Draw the decisions.** States or tree, with enter, exit and failure for each. Check: from every state, every interruption leads somewhere.
5. **Build one character in one room** with the debug view and an event log. Check: the log explains each change of mind.
6. **Add senses and movement.** Check: it never acts on facts it has not sensed; unreachable targets do not stall it.
7. **Add a group.** Tokens, spacing, cues. Check: the group tests pass for long runs, with deaths and staggers forced.
8. **Stress it.** Double the agents, block paths, kill mid attack, pause and return. Check: worst frame inside the budget.
9. **Tune with people**, one number at a time. Check: the cause of a complaint is found in the log before a number changes.
10. **Hand off** the rules, numbers file, tests, budget result and untested parts.

## Quality checks

- Cue to hit is at least the supported reaction time plus the start of the defence, at the closest allowed range.
- No attack starts where the player cannot see or hear its cue.
- Attackers never exceed the limit. No token is held by a dead, staggered or removed agent, in 1,000 seeded fights.
- Longest time with a live, engaged group and no attack is stated and inside the design limit.
- No agent changes state more than about twice a second without an outside event. (Studio rule of thumb.)
- Worst frame, not average, is inside the budget with the largest supported group.
- Same seed and inputs give the same decisions.
- No agent stands idle while an enemy is known, unless the spec says it waits.

## Common failures

| Symptom | Likely cause | First fix |
|---|---|---|
| Fight goes quiet after a while | Tokens lost on stagger or death | Release on every exit, add a time limit |
| Shaking on the spot | Same limit in and out, or too frequent repathing [9] | Separate the limits, repath less often |
| Regular frame spikes | All agents plan on one frame | Offset agents, cap requests per frame |
| "It hit me from nowhere" | Off screen attack or short cue | Forbid it or add sound and an edge marker |
| Knows where you are through walls | Reads the player's position directly | Use last sensed place |
| Freezes at a wall | Unreachable target, no fallback | Check where the path really ends [8] |
| Different on fast screens | Timers count drawn frames, which follow the display [12] | Count simulation ticks |

## Where experts disagree

- **Planner, tree or script?** F.E.A.R. used planning [16]; Halo's team built large prioritised trees [14]. For a small browser game, use a state machine per character plus one shared coordinator. Move up when transitions become hard to follow.
- **Fixed attack turns or open pressure?** Tokens keep fights readable, but expert players feel them. Raise limits with difficulty, not cue speed first.
- **Honest senses or useful cheats?** Stealth needs strict senses. In fast action, players rarely notice small cheats that help them, and hate ones that hurt them.
- **How much variation?** Puzzle like enemies need fixed patterns. Brawls need some noise.

## Working as an agent

**Files and code alone:** specs, state tables, code, seeded simulations, log analysis, fairness sums, forced failure tests, timing in Node. **Needs outside tools:** real browser timing on slow devices, animation and sound sync, overlays on screen. **Only people can judge:** whether an enemy is fun, or feels fair, smart, scary or annoying. Say so at the end of every spec. Report "the numbers allow a response", not "it is fair". Raising aggression is not a repair until the log shows why nobody attacked.

## Study next

- What reaction times do our own players show on touch, keyboard and gamepad?
- How many attackers stay readable on a phone screen?
- Which cues still work with sound off?
- When does moving paths to a worker pay for its message delay?
