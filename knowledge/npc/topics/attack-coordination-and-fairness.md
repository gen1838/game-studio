# Attack coordination and fairness

Read this when several enemies fight at once, when players say hits are unfair, or when a fight goes quiet. The method is the studio's own, built on sources in `../references.md`.

## 1. The answer time sum

A hit can be avoided only when this holds:

```
wind-up + travel time at the closest allowed range
    >=  reaction time of the slowest group you support + time for the defence to start
```

Example. Wind-up 0.30 s, a bolt at 20 tiles a second from 4 tiles away: 0.30 + 0.20 = 0.50 s. If the slowest group reacts in 0.40 s and the block starts in 0.15 s, they need 0.55 s. It fails by 0.05 s, although 0.30 s "looks slow" to the designer who knows it is coming.

- Use the **closest** range. The far range always looks fine.
- Use measured reaction times from real players on the real input. They include noticing and choosing, so they are longer than a simple reflex test.
- Add the delay of the device if it is known.
- A cue counts only from the moment it can be sensed. Off screen, a glint is no cue. With sound off, a shout is no cue. Give important attacks two channels, such as shape and sound.
- Check overlaps. Two fair attacks can combine into one unfair moment if the defence for one is still recovering when the other lands.
- After a hit, leave time before the next one can land.

Quake's one second before a first ranged attack and DOOM's reaction counter show the same idea in shipped code [1] [2].

## 2. Tokens

One shared coordinator holds a small number of permits. An agent asks, attacks and gives the permit back.

```
request(agent, kind, now)   grant if a permit is free, the cue can be sensed, and the agent can reach
release(agent)              safe to call twice
sweep(now)                  take back permits from dead, removed or staggered agents, or after maxHold
```

Rules that prevent most bugs:

1. **Release in one place.** Call it from the exit step of the attack state, so that every way out passes through it. Never rely on "attack finished" alone; stagger, death, fear, a lost target and scene changes all skip it.
2. **Set a longest hold.** Use the full attack length plus a little. If the sweep ever takes one back, log it as a defect, because the exit step missed it.
3. **Separate reserved from attacking.** An agent that walks across the arena with a permit blocks others. Take it back if the attack has not started in time.
4. **Share fairly.** Prefer agents on screen, in range and longest without a turn. Rotate, as brawler designers advise [15].
5. **Weigh attacks.** A heavy attack may cost two. This keeps variety without stacking damage.
6. **Include ranged enemies** in some limit, even if it is a separate one. Exempt shooters are the usual source of unfair hits.
7. **Refused agents act.** Circle, call out, reposition, reload. Valve's soldiers fall back to cover or a rush when no slot is free [4].

Start with two permits, as in two Valve shooters [3] [4]. That is a starting point from other games, not a law. Scale permits, rests between attacks and mix with difficulty before you shorten cues.

## 3. Read the log before tuning

When someone says "they are too passive", do not raise aggression first. Ask the log, in this order:

1. How many permits were granted and how many came back?
2. Who holds the missing ones, and what state is that agent in?
3. When was the last attack? What did every living agent do after it?
4. Were requests refused, and for which reason?
5. Only if permits flow normally: are requests too rare, ranges too short, or rests too long?

More permits or more aggression can hide a leak for a few seconds. The fight then stops anyway.

## 4. Tests to automate

Run seeded fights without drawing anything. Force the ugly cases: stagger in the first tick of wind-up, death while holding a permit, target lost, arena left, pause and resume.

- permits in use never pass the limit
- no permit belongs to an agent that is not attacking or about to attack
- longest quiet time with engaged enemies stays under the design limit
- every hit had a cue that could be sensed for the required time
- no agent attacks from off screen without a second cue
- worst planning time in a single tick stays inside the budget

Passing means the rules hold. It does not mean the fight is fun or feels fair. Ask people.

## 5. Browser notes

Count simulation ticks, not drawn frames, since the browser draws at the display's rate and pauses hidden tabs [12]. Plan paths in a queue with a fixed number per tick, and let agents steer on their old path while they wait. A worker can plan off the main thread, but answers arrive later, so check that the target has not moved before you use one.
