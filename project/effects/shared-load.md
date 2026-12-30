# A load between two kites: gusts and ropes

By `effects`, 2026-12-30, for flight 21. **Message of the gust:** the wind will lift or drop this one of you, in two seconds.

Picture `shared-load.png`, one row for each gust: Barnaby up, you down, Barnaby down at 18:00, you up at 21:00. In each row 0.1, 0.5, 1, 1.8 and 2.5 s after `gust_seen`, then a strained line.

**Files:** `kitewake/look/effects/shared_look.gd` and `gust.gdshader` (new), `effects.gd`.

## What it shows

| You see | It means |
|---|---|
| Gold strokes and seeds come up from below a kite | It will be lifted |
| Slate strokes and leaves come down on a kite | It will be dropped |
| They reach the kite and rush past | It blows now |
| The ropes turn red and go straight | The line strains; red is full a little after half |

The signs are those of warm and of sinking air. They stay within 6 m of their kite; the other flies 14 m away. Place and movement tell the direction without colour.

Less motion: slower strokes, no humming rope, the same warning.

## True to the rule

The sign reads `shared.gust_warning` and `SharedLine.gust_on`, the red reads `strain`.

**For QA, a corrected check.** Specified before the first film: the front of the sign stands 0.5 m before the kite at the moment the wind starts (`MEETS`). My check counted it as arrived 1 m before, and allowed 0.2 s. When I let the sign begin 6 m away instead of 10, it came more slowly over that last metre and failed: 93 against 105 ticks. I changed the check to 0.6 m, not the sign.

## Use

```gdscript
var look := Effects.share(shared_load, you, other)  # each time the load is taken
bell.global_position = look.bell_at()               # in _process
```

Null when there are no Effects. All of it goes at `set_down()` and when a flight starts. Two draws for the ropes, one for each gust.

One gust for each kite at a time: a second one for the same kite would start its sign again.

## Checks

| Check | Result |
|---|---|
| Five gusts in the real game: no tick of wind without its sign, front at the kite within 0.2 s of the wind, gone after it, ropes gone at `set_down` | PASS, private test, with the corrected check above |
| Which kite and which way, from 0.1 s on; 8:00, 18:00, 21:00, less motion | PASS by eye; first version weak in the first second, second had kinked strokes |
| Effects, preparing, no new way of drawing in flight, main efab5d9 | PASS, 15 checks |
| In flight 21 with the bell, gusts up on Barnaby by day | PASS by eye, pictures by levels |
| In cloud | NOT_RUN: no gust there |
| A person tells which kite and which way in time | NOT_RUN |
| Frame time on a player's computer | NOT_RUN |
