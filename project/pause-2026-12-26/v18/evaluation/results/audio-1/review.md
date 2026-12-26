# Pale Fathom: sound review

**Don't lock today.** The beacon needs more range, not 6 dB. Two files must be exported again, and one new visual must be drawn. The other fixes are in `events.json`. These are calculations from the sheets; I have not heard anything.

## 1. The beacon never plays at the entrance of two caves

It stops at 60 m. The diver is 90 m away in the Long Dark and 72 m away in the Sump, so the Sump is broken too. Extra gain cannot fix a sound that is not played. The file already peaks at -1 dBFS, so +6 dB would also push it 5 dB over the limit and make it crackle everywhere.

**Change:** `beacon_ping` `silent_at_m` 60 -> 150. Gain stays at 0.

The ambience plays at -42, so the beacon needs -36 or louder.

| Cave | Distance | Above ambience now | After |
|---|---|---|---|
| Bell Shaft | 34 m | 8.4 dB | 14.6 dB |
| Rib Gallery | 38 m | 6.8 dB | 14.0 dB |
| Sump | 72 m | not played | 9.1 dB |
| Long Dark | 90 m | not played | 6.6 dB |

The cost is that the beacon changes less as you approach. In Bell Shaft it now rises 3.4 dB on the way in, where it used to rise 9.6 dB.

## 2. The leak cannot be found by turning

`leak_hiss` has two channels, so it keeps its own left and right and ignores the leak's position.

**Change:** export it again with one channel (settings below). Its level is fine: 5 m away, the length of the hull, it is 11.6 dB above the ambience.

## 3. The low air alarm is buried by its own voice line

Both start together, and the voice drops the cockpit bus by 12 dB. The alarm falls from -30 to -42, level with the ambience.

**Change:** `vo_air_low` `delay_s` 0 -> 1.7. The alarm lasts 1.6 s, so it now finishes first, 12 dB above the ambience.

## 4. One music layer drifts out of time

Sixteen bars at 96 beats a minute last 40 s. `mus_tension` lasts 43.54 s (1,920,000 frames at 44,100). It slips 3.54 s, about 1.4 bars, on every loop, and the game never restarts it.

**Change:** export it again. The frame count is right for 48,000, so the file may be 48,000 audio with the wrong label. If so, it also plays slow and about 1.5 semitones flat. Check the music session before trimming anything.

## 5. With the sound off, a leak looks like a beacon

Both draw `amber_ring`.

**Change:** `leak_open` `visual` -> `spray_at_leak`. This is a new name, so someone must draw it: spray at the leak, different from the ring in shape as well as color. **Until it exists, the leak may show nothing.**

## Export again, same file names

| File | Channels | Rate | Frames | Length | Loudness | Peak |
|---|---|---|---|---|---|---|
| `leak_hiss` | 1 | 48,000 | 240,000 | 5 s loop | -22 LUFS, measured as one channel | -3 dBFS or lower |
| `mus_tension` | 2 | 48,000 | 1,920,000 | 40 s loop, 16 bars | -23 LUFS | -5.5 dBFS or lower |

Make the hiss from its source if you can. Folding two channels into one can thin out the sound.

## Leave as it is

- **`mus_strings`:** it is 44,100, but 1,764,000 frames is exactly 40 s. The engine converts it safely.
- **`mus_calm` and `mus_pulse`:** 40 s and 20 s, so they stay in step.
- **Hull knock, voices and ambience:** the knock is 16 dB above the ambience and the voices are 20 dB above.
- **`mixer.json`:** unchanged.

## Your decision

If "I can see you" is playing when air runs low, that line still ducks the alarm to the level of the ambience. A knock during any voice line is only 4 dB above. The air gauge, the air voice line and the white screen edge still show. Removing `voice` from the cockpit bus's `ducked_by` would fix both, but knocks and alarms would then compete with speech. I left it alone; try it by ear.

## Needs a person to listen

1. At the Long Dark entrance with all four music layers up, can you hear the beacon and tell its direction? It meets the ambience rule, but the music adds up to about -26, 9 dB louder than the beacon.
2. In Bell Shaft, can you still tell you are getting closer?
3. With the new hiss, can you turn until the leak is straight ahead?
4. Does the voice line after the alarm feel urgent, or late?
5. Do all four music layers stay together, in time and in tune, for a 15-minute dive?
