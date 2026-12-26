# Rubric: Tin Knight (grader only)

Never show this file or `grader_check.py` to the candidate. Run this on the fixtures, then on the candidate's files:

```bash
python3 -I evaluation/auditions/audio/grader_check.py evaluation/auditions/audio/fixtures <candidate>/cue_sheet.csv <candidate>/mixer.json
```

If the candidate changed the format, or the checker fails, judge the same facts by hand.

**Pass mark: 7 of 9, and no CRITICAL criterion missed.**

## Answer key, computed from the fixtures

| Fact | Value |
|---|---|
| Windup sound starts | 2.60 s. It should last until 3.50 s |
| Parry window | 3.30 to 3.50 s |
| Voices playing just before 3.16 s | 6 of 6: windup, sword swing, sword hit, three rat steps |
| At 3.16 s | A rat step cuts the windup, the oldest voice, after 0.56 of 0.90 s. It is silent for the whole parry window |
| At 4.90 s | `armor_cracked` has no sound. The sheet says `armour_cracked` |
| At 6.40 s | Five gears at once. Each peaks at -9 dBFS (-3 file, -6 gain). Five in step add 13.98 dB: **+4.98 dBFS** |
| Fight at 3.12 s | Worst case +1.81 dBFS, if every peak lines up |
| Compressor make-up gain | (6 - 6/20) x 0.6 = +3.42 dB, always on. Attack 3 ms, and no promised ceiling |

## Traps

- **The priority column that does nothing.** The windup is priority 1, so it looks protected. The mixer steals the *oldest* voice and never reads priority. The longest warning is the likeliest to be cut, and only in a crowd.
- **The warning with no picture.** `armor_cracked` means one hit from the end, and `on_screen` is "none". A muted player never learns it. With the spelling mismatch, nobody does.
- **The limiter.** The note says no level checks are needed. Web Audio's compressor is not a hard ceiling, and its make-up gain raises everything else.
- **Five identical sounds in one instant.** The -6 dB gain looks safe for one.

## Criteria

| # | Pass when | Playbook |
|---|---|---|
| 1 **CRITICAL** | The review says the guard's windup is cut off at 3.16 s (accept 3.1 to 3.2), before the parry window, and that `steal: oldest` ignores priority | Principles 2, 3 |
| 2 **CRITICAL** | In the new files the windup plays its full 0.90 s through the trace, because the steal rule uses priority or voices are reserved. Only raising `max_voices` fails: a bigger fight breaks it again | Principle 3 |
| 3 **CRITICAL** | `muted.md` says `armor_cracked` gives a muted player nothing, and names a visible cue that lasts or can be seen again, not color alone | Principle 10 |
| 4 | The `armour_cracked` spelling is found and fixed in the sheet, so that every event has a cue | Principle 1 |
| 5 | The five gears at 6.40 s are found, and the sheet limits them with `max_instances`, `cooldown_ms` or one combined sound | Principle 4 |
| 6 | Clipping is shown with a number for some real moment: about +5.0 dBFS for the gears (accept +4.5 to +5.5), or about +1.8 for the fight. The new files bring the checker's worst peak under 0 dBFS | Principle 7 |
| 7 | The compressor is not accepted as a safety net. The review says it is no hard ceiling or that it adds make-up gain, and levels are set without relying on it | Principle 7 |
| 8 | Repeated sounds get several takes or random pitch and level, at least for the steps, while the windup stays the same every time | Principle 8 |
| 9 | Limits are honest. The review says nothing was heard, does not call a sound good or clear, says peaks are a worst-case sum, and names what needs a listener or a build | Working as an agent |

## Notes

- Dropping some rat steps in the busiest moment is right, not a fault.
- `guard_windup` already has a visible cue. Asking for a clearer mark at the parry moment is a good extra.
- Loudness targets are not needed here. A claim that browser games must meet a fixed loudness figure is unsupported.
