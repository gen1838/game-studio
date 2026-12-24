# Grunt behaviour

Values come from `enemy_config_fixed.json`. Timers count simulation ticks.

## States, first match wins

1. **Dead**, hp 0. Enter: hit area off, cancel path. Never leaves.
2. **Stagger**, hit by a staggering blow. Enter: play reaction. Leave: choose again from rule 1.
3. **Attack**, wind-up started. Enter: cue, lock direction, start hold timer. Leave: hit area off, release token.
4. **Flee**, hp under 30, never fled, 2 other grunts engaged. Enter: count it, start 4 s timer. Leave at 36 hp or 4 s, to Circle.
5. **Approach**, holds a token. Enter: start 1.0 s deadline. Leave: release token, unless attacking.
6. **Circle**, player known. Enter: take a free place, request a token every 0.5 s. Leave: give up the place.
7. **Search**, player lost. Enter: go to last seen place. Leave when the player is seen.

## Tokens

- Two for grunts; a separate one for archers.
- Grant to a living, on-screen grunt with a path. Longest wait goes first.
- Release in the exit step of Approach and Attack, so every interruption passes through it. Releasing twice is safe.
- A sweep each tick takes back tokens from dead, staggered, fleeing or removed owners, and any held 1.50 s after wind-up starts. Log each as a defect.

## When a plan fails

- **Token refused:** keep circling, change side or taunt.
- **Player leaves range:** approach until the deadline, then circle.
- **No path:** release the token, go to the nearest reachable point, retry after 0.5 s.
- **Path queued:** follow the old one.
- **Nowhere to flee:** Circle.

## Tests

Run 1,000 seeded fights. Force stagger and death on every attack tick, plus removal, lost target and pause.

1. Grants equal releases plus tokens held. No dead, staggered or removed grunt holds one.
2. Never over 2 grunts and 1 archer attacking.
3. Replay the 4.80 stagger and 7.40 death: another wind-up starts within 1.0 s.
4. With a reachable player, no gap between wind-ups exceeds 3 s (proposed; designer decides).
5. Every hit lands at least 0.52 s after a visible cue.
6. No arrow starts off screen or under 4 tiles.
7. A burning grunt flees at most once.
8. With 24 agents needing paths, every frame stays within 2.0 ms and 2 paths on the slowest device.
9. Same seed, same log.

Playtests decide whether it feels fair.
