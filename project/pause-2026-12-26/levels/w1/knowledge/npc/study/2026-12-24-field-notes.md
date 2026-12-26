# Field notes: enemies that hunt a player

**Status: tested, not in use.** Closed by the owner on 2026-12-25. Agents who read these notes did no better than agents who did not (`evaluation/EXAMS-3D.md`). Kept as a record; do not read before work.

For squads that chase, strike and let up. "(unproven)" means seen, but not tested as a fix.

## Do this first

1. **Build test players before the minds.** Add one faster than any sample you were given: full speed, nearest goal first, shortest pauses, never flees. Its run should last about half as long as your best sample's. (unproven)
2. **Print one line per test player and per squad size.** A group average hides the fast player inside "experts". (unproven)
3. **Script awkward scenes too:** a barrier that never reopens with the target visible behind it, and a runner who circles a block without ever waiting. (unproven)
4. **Compare every change on two map sets with fixed seeds.** One change can look clearly worse on one and better on the other. Keep it only if both agree.

## Mistakes you will probably make

**1. Rationing hits by progress.** You allow one hit early, two midway, three late, to spread the harm. Slower test players look fine. Fast ones finish before the allowance opens, while the squad misses on purpose.
*Fix:* allow the low end of your target from the start, plus one hit for the finale. Keep a pause after each landed hit, or hits bunch up.
*Check:* the fastest player's average harm, alone. This narrows the gap only a little.

**2. Shortening the wind-up to catch experts.** You assume they dodge. Mostly they have walked on. Blows hit 35 to 40% of the time when the player moved under one tile during the wind-up, 3 to 12% above 2.5.
*Fix:* leave the wind-up readable. Cutting 0.4 s for everybody did not improve expert runs, and unfair hits went from 2% to 24%.
*Check:* split misses into "dodged" and "walked out of it".

**3. Checking a role only when it starts.** An interceptor shows its attack face in front, the player passes, and it chases like everybody else. Your test looks only at the first moment.
*Fix:* test the role's promise every tick. Drop the attack face about 0.5 s after falling behind, not 1.5 to 2.5 s.
*Check:* share of all attack time spent in front, against other roles.

**4. Close-range tactics through a barrier.** The target is near in a straight line, so flanking and spacing keep replacing the long route. Characters set off, turn back, and look busy.
*Fix:* when a closed barrier crosses the line to the target and a way round exists, commit to walking to where the target is. Skip other movement choices until you arrive, have a clear line, or 25 s pass.
*Check:* time until each character reaches the target's side.

**5. Spending your hour on the fastest player.** These came out neutral, mixed or worse: shorter let-ups, more hunters at once, no blows at a fleeing back, blows timed for when the player stops.
*Fix:* make change 1, then report the weakness.
*Check:* two tries without a gain on both sets means stop.

**Limits.** Fix 1 needs a run with an end and a target for harm. Fix 3 is for roles players should recognise, not disguises.

## Before you stop

1. The worst player and smallest squad each have their own number.
2. The fastest player's harm is printed next to the target.
3. Each role keeps its promise more of the time than other roles do.
4. With the barrier shut for good, everyone who can go round has.
5. Unfair hits did not rise after the last tuning change.
6. The final version beats the previous one on both sets.
