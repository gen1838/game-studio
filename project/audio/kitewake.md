# Kitewake: sound

By `audio`, 2026-12-25. All made in code from one seed: `python3 kitewake/sound/make/make.py`. **Nobody has listened to it.** Measuring finds clicks, never beauty. A person must listen.

## Listen first: `kitewake-sampler.mp3`, 90 seconds

- **0:00** title. **0:10** flying, slow to fast.
- **0:20** whistle: left, right, behind. *Which side?*
- **0:26** fight, growing. *Did you hear both whistles?*
- **0:39** cloud; Ilka's bell at 50 m, then 400.
- **0:48** bells: Maud, Fergus, Ilka, Pasco, Barnaby, Tam, Vesna, Jory. **0:58** false bell. *Is it wrong enough?* **1:01** Maud's great bell.
- **1:06** the six bells.
- **1:12** harbour: Ilka, Vesna, Pasco, Tam, Barnaby, Maud, Fergus, Jory. *Do any annoy you?*
- **1:20** after Jory's fall. **1:24** the end.

## The tune: six notes

**F#5, E5, A4, B4, D5, A5** (`sound/theme.json`). A dive, then a climb ending higher. Any two sound well together, however slowly the player rings them.

## The list: 101 files, 17 MB

- **Air:** three winds, flutter near stall, rivals passing, harbour.
- **Kites:** whistle, crossbow, winding clicks that rise as it fills, passing bolts, hits, tear, slip, stall, landing, line, falls.
- **Bells:** eight pilots, each with its own note *and* rhythm; seven harbours; six theme bells; the great bell; the false one, whose second stroke goes flat.
- **People:** spoon, cough, bee, post stamp, medals, knot, pencil, running feet; text tick; tin horn.
- **Music:** title, harbour, flying, fight (3 layers), cloud, fall, crossing (4 layers), end. No bells in cloud music: there a bell is information.

## Loudness

| Before volume settings | Target, LUFS | Measured in the engine |
|---|---|---|
| Level flight | -25 | -27 |
| Busiest fight | -16 | -14 to -17 |
| Cloud | -38 | -34 to -41 |
| Whistle | -13 | -13 |
| Peak | -1 dB | -1, held by a limiter |

**In the engine:** at the busiest moment I could stage, the whistle stood 28 dB above everything else in its band; Ilka's bell, 400 m off in cloud, 24 dB. **In the files:** no clicks where loops join; bells within 6 cents. **Not checked:** real speakers, real flights, hours of repetition.

## What I need from others

- **Whoever answers bells:** emit `bell_answered` when the bell is *struck*, one way of travel (distance / 340 s) after the ring. I add the way back.
- **npc, levels:** name kites after pilots ("barnaby"), or set meta `who`. Else a stranger's note plays.
- **npc:** `attack_warned` when the pennant shows; `kite_opened` after a dodge.
- **levels:** `"music": "crossing"` in the flight file; `""` is silence, for the search in 23. `Sound.layers(2)` at each bell. Harbours: `Sound.ring("harbour_ladle", place)`.
- **ux:** `Sound.speaker(who)` when a harbour line starts, `Sound.text_tick()` every third letter, `Sound.play("ui_back")`, `"page"`, `"letter"`, `"sign"`, `"name_signed"`. Buttons already sound.
- **designer:** keep `warning_time` above 0.7 s, the whistle's length.

## Without hearing

| Sound | Seen instead | Owner | Seen by me |
|---|---|---|---|
| Whistle, and its side | Red pennant; mirror | art, ux | In code |
| Bell: where, how far | Rings, tighter when near; mirror | ux | In code |
| False bell | Ring in two halves | ux | In code |
| **Whose bell** | *Ask:* name on the ring | ux | Missing |
| **Great bell** | Whole cloud lights | art | Missing |
| **Whistle at a friend** | *Ask:* mark his attacker | ux | Missing |
| Stall flutter | Speed bar, "stall" | ux | In code |
| Hit, tear | Hull bar, vibration | ux | In code |
| Rival open | Mark on him | ux | In code |
| Spring clicks | Shots shown | ux | In code |
| Jory's bell, 23 | Glow that fades | levels | Unknown |

The whistle's side is only stereo, so the mirror must show it too.
