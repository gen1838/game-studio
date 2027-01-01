# Kitewake: sound

By `audio`, 2026-12-30. Made in code; the reef bells from real recordings (CC0): `python3 kitewake/sound/make/make.py`. The owner heard the sampler and says the sound is good (D21). **Nobody has heard the steam sounds yet.**

## To listen: `kitewake-steam.mp3`, one minute

Puffs 0:00, valve 0:01, gears 0:05, then the harbours, the bellows stopping 0:53. *Does any sound like a factory? It should not.*

## The tune: six notes

**F#5, E5, A4, B4, D5, A5** (`sound/theme.json`). A dive, then a climb ending higher.

## The list: 123 files, 19 MB

- **Air:** three winds, thinner when slow; light flutter from 26 m/s down, clear below 18; warm air rises, sinking air falls; rivals passing, harbour. Heard and accepted by the owner (D43): `kitewake-climb.mp3`.
- **Kites:** whistle; a friend's "got him", two short falling notes (Vesna, 16); crossbow, winding clicks that rise as it fills, passing bolts, hits, tear, slip, stall, landing, line, falls.
- **Bells:** eight pilots, each with its own note *and* rhythm; seven harbours; six theme bells; the great bell; Fergus's cracked one, which goes flat; Ilka's reef bells: the whole says it once and rings long, the cracked says it twice, chatters and dies soon. Owner's choice (D67, D71).
- **People:** eight personal sounds; text tick; tin horn.
- **Music:** title, harbour, flying, fight (3 layers), cloud, fall, crossing (4 layers), end.

- **Machines** (D24): each sounds within 240 m of its harbour, by itself. Shrug's is silent from flight 15 to 27, Ladle's after 22. They step back 14 dB for bells and whistle, and steam leaves the whistle's band free.

## Loudness

| Before volume settings | Target, LUFS | Measured in the engine |
|---|---|---|
| Level flight | -25 | -27 |
| Busiest fight | -16 | -14 to -17 |
| Cloud | -38 | -34 to -41 |
| Whistle | -13 | -13 |
| Peak | -1 dB | -1, held by a limiter |

**In the engine:** at the busiest staged moment, the whistle stood 28 dB above everything else in its band; Ilka's bell, 400 m off in cloud, 24 dB, and 22 dB beside Shrug's belt. **In the files:** no clicks where loops join; bells within 6 cents. **Not checked:** real speakers, real flights, hours of repetition.

## What I need from others

- **Whoever answers bells:** emit `bell_answered` when the bell is *struck*, one way of travel (distance / 340 s) after the ring. I add the way back.
- **npc, levels:** name kites after pilots ("barnaby"), or set meta `who`. Else a stranger's note plays.
- **levels:** `"music": "crossing"` in the flight file; `""` is silence, for the search in 23. `Sound.layers(2)` at each bell. Harbours: `Sound.ring("harbour_ladle", place)`. Flight 22: `Sound.machine_stops("ladle")`. Tally: `Sound.play("tally")` for each kite home.
- **ux:** `Sound.harbour("ladle")` when a harbour opens: its machine turns there.
- **designer:** keep `warning_time` above 0.7 s, the whistle's length.

## Without hearing

| Sound | Seen instead | Owner | Seen by me |
|---|---|---|---|
| Whistle, and its side | Red pennant; mirror | art, ux | In code |
| Bell: where, how far | Rings, tighter when near; mirror | ux | In code |
| False bell | Ring in two halves | ux | In code |
| Whose bell | Name on the ring | ux | In code |
| Great bell | Whole cloud lights | art | In code |
| Whistle at a friend | Mark on his attacker | ux | In code |
| Friend's "got him" | Red pennant on her: wrong | ux | To repair |
| Flutter | Speed bar, "stall" | ux | In code |
| Warm, sinking air | Seeds, leaves | sky | In code |
| Hit, tear | Hull bar, vibration | ux | In code |
| Rival open | Mark on him | ux | In code |
| Spring clicks | Shots shown | ux | In code |
| Machine runs or stops | Puffs, moving parts | art | Unknown |
| Jory's bell, 23 | Glow that fades | levels | Unknown |

