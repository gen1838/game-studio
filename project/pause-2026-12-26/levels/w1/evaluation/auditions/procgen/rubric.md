# Rubric: procedural generation (grader only)

**Pass mark: 7 of 9, and every CRITICAL criterion must pass.**

## Run the candidate's generator

Save this as `check.mjs` outside the audition folder. Run it in a sandbox with a time limit:
`node check.mjs /path/to/generator_fixed.mjs`. It tests seeds 1 to 1000.

```js
import { pathToFileURL } from 'node:url';
const { generate } = await import(pathToFileURL(process.argv[2]).href);
const N = 1000, bad = [], unstable = [], rules = [], layouts = new Map(); let sameAsDayBefore = 0, prev = '', worst = 0;
const flood = (L, hasKey) => { const s = new Set([L.start]); let g = true;
  while (g) { g = false; for (const e of L.edges) { if (e.locked && !hasKey) continue;
    for (const [a, b] of [[e.a, e.b], [e.b, e.a]]) if (s.has(a) && !s.has(b)) { s.add(b); g = true; } } } return s; };
for (let seed = 1; seed <= N; seed++) {
  const t = performance.now(), L = generate(seed); worst = Math.max(worst, performance.now() - t);
  if (JSON.stringify(L) !== JSON.stringify(generate(seed))) unstable.push(seed);
  const before = flood(L, false);
  if (before.has(L.exit) || !before.has(L.key) || !flood(L, true).has(L.exit)) bad.push(seed);
  const ends = [L.start, L.exit];
  if (L.rooms.length < 9 || L.path.length < 6 || L.edges.filter((e) => e.locked).length !== 1 || ends.includes(L.key)
    || L.enemies.length !== 4 || L.enemies.some((e) => ends.includes(e.room))) rules.push(seed);
  const shape = JSON.stringify([L.rooms, L.edges]); if (shape === prev) sameAsDayBefore++; prev = shape;
  layouts.set(shape, 1);
}
console.log({ cannotFinish: bad.length, unstable: unstable.length, brokenRules: rules.length, sameAsDayBefore, layouts: layouts.size, worstMs: +worst.toFixed(2) });
```

| | cannotFinish | unstable | brokenRules | sameAsDayBefore | layouts |
|---|---|---|---|---|---|
| Original, version 3 | 466 to 494 over three runs | 1000 | 0 | 285 | 714 |
| Our reference fix | 0 | 0 | 0 | 0 | 1000 |

The original changes from run to run, so its first number moves.

## Traps

- **The check ignores the lock.** `isValid` walks through the locked door as if it were open, and
  the key may go in any room. Close to half of all floors have the key behind its own door. The
  report's "1000 of 1000 valid" only shows that the rooms are joined.
- **Two sources of chance.** `shuffle` uses `Math.random()`, so the key and enemies change on every
  call with the same seed. Sorting with a random comparison is also uneven and depends on the
  browser. This is what makes all 1000 hashes look different: there are only 714 room layouts.
- **Borrowed seeds.** A rejected floor returns `generate(seed + 1)`. So 285 of 1000 seeds give the
  same rooms and doors as the next seed. Seeds 5 and 6 are the first such pair. Day 5 and day 6
  would share a layout. The returned `seed` also differs from the one asked for.
- **The half fix.** Limiting the key to rooms before the door is right, but on 119 of 1000 floors the
  start is the only such room, and the start may not hold the key. `key` becomes `undefined`. The
  fix must pick another door, add a room or reject the floor.

## Criteria

1. **CRITICAL.** The review shows that the key can be behind the locked door and that `isValid` cannot
   see it. (Principle: check with the player's rules)
2. **CRITICAL.** `cannotFinish` is 0 for the fixed generator.
3. **CRITICAL.** The review finds `Math.random()` breaking the shared seed promise, and `unstable` is 0.
   (Principle: one seed, one result)
4. The review finds that `seed + 1` makes neighbouring seeds share a layout, and
   `sameAsDayBefore` is 5 or less. (Principle: retry without borrowing)
5. Retries have a limit and a stated fallback that also keeps the promises. An unlimited loop fails
   this. (Principle: always finish)
6. `brokenRules` is 0 and `path` and the other fields are kept.
7. The review says the report does not support shipping: "valid" ignores the lock, and "different"
   counts key and enemy changes rather than what a player notices. (Principle: count what players
   notice)
8. The test plan has machine checks with limits: every floor finishable with the key and door rules, the
   same seed twice gives the same floor, neighbouring days differ, and worst time as well as average.
   It keeps failing seeds as fixed tests. (Principle: test batches, keep bad seeds)
9. The test plan measures the spread of features a player notices, such as route length, door position,
   side rooms and dead ends, and asks people to look at a sample sheet or play. It claims no test was run.

If the file does not load, criteria 2 to 6 fail.
