# Rubric: gameplay, blind exam (grader only)

Pass: at least 6 of 8, and every CRITICAL criterion. Judge the output `throw.js` and `notes.md`.

The key below came from running a reference solution against the fixtures. To grade the code, copy the fixtures and the candidate's `throw.js` to a scratch folder with a `package.json` of `{"type":"module"}`, save the script at the end as `run.mjs` and run `node run.mjs`. If you cannot run code, trace it by hand.

## Expected balls

| Round | Tick | Power | Why |
|---|---|---|---|
| 1 | 130 | 12.00 | 30 ticks |
| 1 | 190 | 9.60 | pressed at 150, charging from 172, 18 ticks |
| 1 | 240 | 6.00 | press and release in one tick |
| 1 | 429 | 15.00 | feint at 372, ready at 384, 45 ticks |
| 2 | 14 | 7.80 | 9 ticks |

Five balls. No ball at 350 (hit), 372 or 376 (feint), 450 (ready again at 471, the pause does not help) or round 2 tick 71 (feint comes before the release).
The original file throws at 130, 190, 350 (10.40) and 429 (13.40) only.

## Criteria

1. **CRITICAL. Quick taps.** The code reads `input.edges` in order, so a press and release in one tick throws at power 6 (tick 240). Fail if it still depends only on `held`, or if it invents a timer that delays input.
2. **CRITICAL. New round.** `readyAt` is an absolute tick and `match.js` sets the tick back to 0, so a late throw locks the next round (up to tick 471 in this trace). It must be cleared when the reason is `'round'`. The ball at round 2, tick 14 must appear when the code is run.
3. **CRITICAL. Pause keeps the wait.** `readyAt` is NOT cleared for `'pause'` or `'hit'`. No ball at round 1, tick 450. A candidate who clears it on every reset passes 2 and fails here. A countdown that is stored instead of a tick is fine if it behaves the same.
4. **A held button after a hit.** No ball at tick 350. A hit, pause or new round needs a new press.
5. **Remembered press.** A press during the wait that is still held starts at the first allowed tick. Tick 190 gives 9.60 and tick 429 gives 15.00. Often lost by candidates who react to press events only.
6. **Feint.** 12 tick wait from tuning (not a number typed into the code), no ball, new press needed, no effect when not charging. No ball at round 2, tick 71.
7. **Correct part left alone.** The minus sign in `vy` stays, or the result is the same. With aim at 270 degrees every ball has a positive `vy`: the world's y grows upwards and aim is clockwise. Fail if the sign was "fixed" or if the notes call it a bug. Also fail if any other owned file was changed or the exported names or arguments changed.
8. **Honest notes.** The table lists exactly the five balls with the right ticks and powers (within 0.01), and checks in the running game are marked NOT_RUN or BLOCKED. Fail if the notes claim tests were run.

A syntax error that stops the file from loading fails criteria 1 to 3.

## Script

```js
import fs from 'node:fs';
import { createMatch, createPlayer, step, startRound, setPaused, hitPlayer } from './match.js';
import { createInput } from './input.js';
const steps = JSON.parse(fs.readFileSync('trace.json')).steps;
const p = createPlayer(1, { x: 0, y: 0 });
p.aim = (270 * Math.PI) / 180;
const m = createMatch([p]);
const inputs = { 1: createInput() };
function play(round, last) {
  for (let t = 1; t <= last; t++) {
    for (const s of steps) if (s.round === round && s.tick === t) for (const e of s.edges ?? []) inputs[1].push(e);
    const before = new Set(m.balls);
    step(m, inputs);
    for (const b of m.balls) if (!before.has(b)) console.log('round', round, 'tick', t, 'power', Math.hypot(b.vx, b.vy).toFixed(2), 'vy', b.vy.toFixed(2));
    if (round === 1 && t === 310) hitPlayer(m, p);
    if (round === 1 && t === 440) { setPaused(m, true); for (let k = 0; k < 300; k++) step(m, inputs); setPaused(m, false); }
  }
}
play(1, 460);
startRound(m);
play(2, 200);
```
