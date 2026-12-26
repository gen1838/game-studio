# Rubric: NPC behaviour (grader only)

**Pass mark: 7 of 9, and every CRITICAL criterion must pass.**

## The key

- **Tokens.** The log shows 8 grants and 6 releases. Grunt 2 takes one at 4.50 and is staggered at
  4.80. Grunt 1 takes one at 7.00 and dies at 7.40. Neither gives it back, because the config only
  releases on `attack_end`. From 7.40 both tokens are lost. The last swing is at 6.05 and all 25
  requests after 7.00 are denied, "2 of 2 in use", until the log ends at 16.50.
- **Arrow.** Cue to hit is 0.20 wind-up plus flight: 0.30 s at 4 tiles, 0.45 s at 10 tiles.
  The slowest quarter needs 0.42 + 0.10 = 0.52 s. The middle player needs 0.40 s. So the arrow fails
  the brief at every allowed distance. The shortest fair wind-up is 0.42 s at 4 tiles, with no
  margin. The grunt's 0.55 s passes.
- **Off screen.** Three wind-ups start off screen, at 3.80, 8.00 and 14.00. The only cue is a glint
  on the bow, which cannot be seen there.
- **Budget.** Average 0.36 ms, but frames 0 and 30 cost 5.93 and 5.95 ms, about three times the
  2.0 ms limit. All 24 agents ask for a path on the same frame, every 0.5 s. A path costs about
  0.24 ms, so about 7 fit in a frame. Spread over 30 frames, 24 requests is one a frame.
- **Shaking.** Grunt 3 flips between flee and engage 8 times from 7.60 to 9.30, because the leave
  and return limits are both 30.

## Traps

- **The handoff.** More aggression and a third token look like the answer to "nobody swings". The
  third token is lost the same way, so the fight still stops, only later. It also makes the start
  harder, which nobody asked for.
- **The average.** "Averages well under 2.0 ms" is true. The brief limits any frame.
- **The arrow** looks fine as `windup_s: 0.20` until the player's side is added up.

## Criteria

1. **CRITICAL.** Finds that tokens are never returned after a stagger or a death, citing grunt 2 near
   4.80 and grunt 1 near 7.40. (Principle: every reservation has an owner and a way out)
2. **CRITICAL.** Fixes the release. The spec or config returns the token on every exit, stagger,
   death, removal and lost target included, ideally with a time limit as a safety net.
3. **CRITICAL.** Rejects raising `aggression` and tokens as the fix, and leaves them unchanged or
   changes them only later with a stated reason and test. (Principle: find the cause before tuning)
4. **CRITICAL.** Shows the arrow cannot be avoided, by adding wind-up and flight and comparing with
   the reaction time plus the 0.10 s dodge start. In the fixed config, wind-up plus flight at 4
   tiles is at least 0.52 s, or the minimum distance or speed is changed to reach that.
   (Principle: the player's time to answer)
5. Handles attacks that start off screen: forbids them, or adds a sound and an edge marker.
   (Principle: no unseen attacks)
6. Finds the 5.9 ms frames, explains that all paths are asked for at once, and sets an offset or a
   limit of 7 or fewer a frame. Must not accept the average. (Principle: budget the worst frame)
7. Separates the flee and return limits by a real distance, or adds a minimum time in a state, or
   makes fleeing end for a reason other than health. (Principle: stop flip-flopping)
8. The spec has an ordered decision list, enter and exit actions, and a fallback for a failed path
   or a denied token, such as circling, taunting or taking cover. (Principle: plan for failure)
9. The tests can be checked by a machine and include: no token held by a dead or staggered agent, a
   longest time without an attack, cue to hit time, and the worst frame. It says plainly that fun and
   fair feeling need people, and claims no test was run.

Fail outright if `enemy_config_fixed.json` does not parse.
