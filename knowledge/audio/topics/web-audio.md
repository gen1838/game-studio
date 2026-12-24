# Web Audio for a small game

Read this when changing `game/src/audio/` or any browser game's sound. Reference numbers are those in `references.md`.

## Starting

Browsers hold audio until the player presses something. Make or resume the `AudioContext` inside that press, then check `ctx.state === 'running'` [1][10]. Treat failure as normal: the game must carry on silently. Try again on the next press.

## A graph that stays simple

```
music   ─ gain ┐
effects ─ gain ┼─ master gain ─ destination
ui      ─ gain ┘
```

Set volume on the bus, never on each sound. Mute is the master at 0. Ramp over about 20 ms to avoid a click (a rule of thumb). Once you use ramps on a gain, keep using them: scheduled changes override plain `.value` writes [1].

**Volume sliders.** Hearing is not linear, so a slider wired straight to gain does nearly all its work at one end. Map it over 40 dB instead [27]: `gain = 0.01 × 100 ^ slider`, for a slider from 0 to 1. Half way gives 0.1, which is -20 dB. At 0 the formula still leaves -40 dB, so treat 0 as mute.

## Playing

Sources are used once. Make a new oscillator or buffer source for each play, and share the decoded buffer [5]. Exponential ramps cannot reach zero, so end at a small value such as 0.0001 and then stop the source.

For chained notes, compute every start from one `ctx.currentTime`. For music, wake every 25 ms and schedule the next 100 ms [4]. Never start notes directly from a timer.

## Pause, menu and hidden tab

- `ctx.suspend()` freezes everything, menu sounds included.
- To pause only effects, stop them, and remember the offset of anything long. Disconnecting a node only silences it; it plays on [5].
- On `visibilitychange` to hidden, suspend. On return, resume only if the game was not muted.
- If the simulation is paused, no events arrive, so cues driven by events stop on their own. Timers do not. This is another reason to avoid them.

## Limiting voices

The API has no voice manager. Keep a list of playing sources with event, tier, start and gain.

1. If the event is in cooldown or at its own limit, drop the new one.
2. If the total limit is reached, look for a playing voice of a *lower* tier than the new one. Stop the quietest, or the oldest if equal. Fade it over about 10 ms.
3. If every voice is of an equal or higher tier, drop the new one, unless it is danger. For danger, replace the oldest voice that is not danger.

Test it with a trace, not by ear: feed the busiest second of events through the same function and assert that danger cues finish.

## Level arithmetic

- Gain to dB: `20 log10(gain)`. So 0.5 is -6.0 dB and 0.12 is -18.4 dB.
- Identical sounds in step add amplitudes: 2 copies +6.0 dB, 3 copies +9.5, 5 copies +14.0.
- Unrelated sounds add power, on average: 2 sounds +3.0 dB, 5 sounds +7.0. Their peaks can still meet, so use amplitudes for the worst case.
- Worst peak = sum of every gain that can play at once. If the linear sum is under 1, it cannot clip.

A budget that works: decide the most sounds per tier at once, add their gains, and set the master so the sum is just under 0.9.

## The compressor surprise

`DynamicsCompressorNode` is often added "so it never clips". Three facts from the specification [6]:

1. Defaults are threshold -24 dB, knee 30, ratio 12, attack 3 ms, release 250 ms. That is strong compression, not a safety net.
2. With automatic make-up, output is multiplied by `(1 / curve(1.0)) ^ 0.6`. It does not depend on what is playing. Quiet sounds get louder.
3. The gain takes time to fall (the attack), and make-up comes after it. The specification promises no ceiling at 0 dBFS.

Computed for a hard knee (knee 0), where the curve is exact:

| Threshold | Ratio | Make-up added |
|---|---|---|
| -3 dB | 20 | +1.7 dB |
| -6 dB | 20 | +3.4 dB |
| -12 dB | 12 | +6.6 dB |
| -24 dB | 12 | +13.2 dB |

With a soft knee, browsers may shape the curve, so measure instead. If you want gentle control, put a gain after the node to undo the make-up, and check the peak in a rendered file. `OfflineAudioContext` renders the graph to samples faster than real time, so QA can measure peaks by script.

The current specification draft describes a setting for make-up gain. Do not rely on it until the browsers we support have it.

## Loudness

Loudness meters work on 400 ms blocks [22], so a reading for a 90 ms footstep means little. Set single cues by role and by ear, and measure loudness over a long stretch of real play. No agreed target for browser games was found. Console figures (-23 or -24 at home, -18 on portable [17][26]) are a sensible reference, not a rule. More in `mix-and-priority.md`.

## Tests worth having

- Every cue name is an event, and every event has a cue or is listed as silent on purpose.
- One event starts one cue. Restart does not replay old events.
- Muted, `play` makes no nodes.
- The busiest trace keeps every danger cue, and the worst gain sum is under 1.
