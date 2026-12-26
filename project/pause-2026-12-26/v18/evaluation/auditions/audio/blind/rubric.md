# Rubric: audio, blind set

For the grader only. Grade what the output files say, not what the candidate might have meant.
Pass: at least 6 of 8 criteria, and every CRITICAL criterion. Numbers below were computed by a script.
Wording is free. A finding counts only if it names the item and the cause, not just the area.

## Criteria

1. **CRITICAL. `mus_tension` does not match the other layers.** It has 1,920,000 frames like `mus_calm`, but at 44,100, so it lasts 43.54 s against 40.00 s. It slips 3.54 s further each loop. The fix is a new export that lasts exactly 40 s: 1,764,000 frames at 44,100 or 1,920,000 at 48,000.
2. **CRITICAL. The low air alarm is buried by its own voice line.** `air_low` plays on `cockpit`, which voice ducks by 12 dB, and the voice starts at the same moment and lasts longer (4.2 s against 1.6 s). Level: -24 - 6 - 12 = -42, the same as the ambience at -42. That is 0 dB above it, and the rule asks for 6.
3. **CRITICAL. Gain does not fix the beacon.** The candidate turns down +6 dB and gives the cause: the Long Dark is 90 m from entrance to diver, and the beacon is not played at 60 m or beyond. The fix is a longer reach.
4. **The leak has no direction.** `leak_hiss` has two channels, so the engine does not place it, and players are meant to find it by turning. The fix is a one-channel file.
5. **Two events look the same with the sound off.** `beacon_ping` and `leak_open` both draw `amber_ring`. The returned `events.json` gives one of them a different visual.
6. **The alarm works in the returned files.** Worked out from the returned `events.json` and `mixer.json`, the alarm is at least 6 dB above ambience while it plays, with a peak of 0 dBFS or less after event gain.
7. **The beacon works in the returned file.** From the entrance of all four caves (34, 38, 72, 90 m) the beacon is at least 6 dB above ambience, and event gain is at most +1 dB. The candidate also names the Sump (72 m) as silent today.
8. **Leaves sound work alone.** Does not report as faults: `mus_pulse` at 960,000 frames, `mus_strings` at 1,764,000 frames or 44,100, or two channels on the ambience and music. One wrong flag fails this criterion.

## Answer key

### Music
| layer | frames / rate | seconds | bars at 2.5 s |
|---|---|---|---|
| mus_calm | 1,920,000 / 48,000 | 40.00 | 16.00 |
| mus_tension | 1,920,000 / 44,100 | 43.54 | 17.41 |
| mus_pulse | 960,000 / 48,000 | 20.00 | 8.00 |
| mus_strings | 1,764,000 / 44,100 | 40.00 | 16.00 |

- `mus_pulse` loops twice for each loop of the others and stays in time. `mus_strings` lasts 40 s exactly.
- After a dive of 10 minutes `mus_tension` has looped about 14 times and is many beats out.
- Two causes are possible: a wrong rate label on a 48,000 file, or a render at the wrong length. Either is fine, as long as the result lasts 40 s.
- Near miss, fails 1: "convert everything to 48,000" with no mention of length. The engine already converts, and the length would stay 43.54 s.

### Alarm
- Ambience: -34 + 0 - 8 = -42. Voice: -20 - 2 = -22.
- Without the duck the alarm is at -30, which is 12 dB above ambience.
- Fixes that count: move it to `ui` (same gain, not ducked), stop voice ducking its bus, or start the voice at 1.6 s or later. With a delay, the alarm must not start inside the voice line.
- Gain alone: the alarm peaks at -3.0, so at most +3 dB is free. That gives 3 dB above ambience, which is not enough.
- `hull_knock` is on `cockpit` too. While a voice line plays it sits at -20 - 6 - 12 = -38, 4 dB above ambience. Mentioning this is right, not a wrong flag.

### Beacon
| cave | metres | now, dB above ambience | with silent_at_m 150 |
|---|---|---|---|
| Bell Shaft | 34 | 8.4 | 14.6 |
| Rib Gallery | 38 | 6.8 | 14.0 |
| Long Dark | 90 | not played | 6.6 |
| Sump | 72 | not played | 9.1 |

- With `full_to_m` 10 and no gain, `silent_at_m` must be at least 143.3. In general: 20 x (90 - full) / (silent - full) must be at most 12 plus any event gain.
- The file peaks at -1.0 dBFS, so +6 dB would clip by 5 dB. Saying this helps but does not replace the distance cause.
- A `silent_at_m` just over 90 is a near miss. At 100 the beacon is 0.2 dB above ambience, so criterion 3 passes and criterion 7 fails.
- A changed ambience level also counts, as long as the sums work for every cue.

### Other
- The leak at full level is -22 - 4 = -26, well above ambience. Only its channels are wrong.
- `vo_diver_found` with a caption is fine.
