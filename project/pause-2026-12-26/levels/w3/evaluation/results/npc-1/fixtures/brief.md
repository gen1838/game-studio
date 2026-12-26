# Arena fight, wave 2

**Promise.** You are outnumbered, but every hit you take was yours to avoid. The fight keeps
pressure on you until the last enemy falls.

**Setting.** Top down arena, 2D, browser build. The camera shows 16 by 9 tiles and the arena
is 28 by 16, so enemies can be outside the view. Keyboard, gamepad and touch.

**Wave 2.** Four grunts with clubs and one archer. Archers keep 4 to 10 tiles from the player.

**Player.** The dodge takes 0.10 s to start and then gives 0.25 s of safety.
In our last test of 12 players, the time from a cue appearing to the dodge press was
0.30 s for the middle player and 0.42 s for the slowest quarter. We design for the slowest quarter.

**Machine budget.** 60 frames a second. All enemy thinking, paths included, may use at most
2.0 ms in any frame, measured with 24 agents.

**Tester comments from the last build.**

- "Starts great, then after a bit they just circle me and nobody swings."
- "One of them was shaking on the spot."

**Previous engineer's handoff.** Enemies are too shy. Raise `aggression` from 0.6 to 0.9 and
`max_attack_tokens` from 2 to 3 and it is done. Performance is fine: the crowd test averages
well under 2.0 ms.
