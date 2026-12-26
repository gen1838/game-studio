# Findings: arena fight, wave 2

**Decision: reject both handoff changes. Do not close the ticket yet.** The numbers are corrected, but the new fields need code and nothing has been run.

## 1. The fight stops because attack tokens leak

- 8 tokens granted, 6 released. `grunt_2` was granted one at 4.50 and staggered at 4.80. `grunt_1` was granted one at 7.00 and died at 7.40. Neither came back.
- From 7.40 both tokens belong to nobody who can attack. All 25 later requests are refused. The last swing is at 6.05; the log ends at 16.50.

**Cause:** tokens return only on `attack_end`.
**Change:** release on every exit. `token_start_deadline_s` 1.0 frees a token whose attack never starts. `token_max_hold_margin_s` 0.2 frees one held longer than its attack plus 0.2 s (grunt 1.50 s).

**Handoff:** `aggression` 0.9 only adds requests that will be refused. A third token delays the silence until one more stagger or death. Both stay at 0.6 and 2.

## 2. Arrows cannot be dodged in time

The slowest quarter needs 0.42 + 0.10 = **0.52 s**.

| | Cue to hit | Result |
|---|---|---|
| Arrow, 4 tiles | 0.20 + 4/40 = 0.30 s | short by 0.22 |
| Arrow, 10 tiles | 0.20 + 10/40 = 0.45 s | short by 0.07 |
| Grunt | 0.55 s | passes by 0.03 |

Arrows caused all 5 player hits. Three of 7 shots came from off screen (3.80, 8.00, 14.00), where the glint is invisible; two hit.

**Change:** wind-up 0.45 s, giving 0.55 s at 4 tiles. No off-screen shots. `min_fire_distance` 4 stops closer shots. Archers get a separate pool, `max_ranged_tokens` 1, so they never take a grunt's turn.

## 3. Path planning breaks the budget

Frames 0 and 30 cost 5.93 and 5.95 ms, three times the 2.0 ms limit. The 0.36 ms average hides this. All 24 agents plan together; each path costs about 0.24 ms.

**Change:** at most 2 paths a frame, about 0.19 + 0.48 = 0.67 ms. `repath_offset_s` 0.02, multiplied by agent number, spreads 24 agents over 0.46 s. Longest wait: 12 frames.

## 4. The shaking grunt

`grunt_3` changes state 8 times from 7.60 to 9.30. It flees below 30 hp and returns at 30.

**Change:** return at 36, about 3 s of regeneration. `flee_max_s` 4 ends a flight that cannot heal. `flee_max_count` 1 stops it fleeing again at once. `flee_min_engaged_allies` 2 keeps the last grunts fighting.

**Possible bug:** while "burning", it loses 3 hp/s engaged but gains exactly 2 hp/s fleeing. Burn seems to stop during flight.

## Still open

- Refused grunts retry every 1.0 s; the config says 0.5.
- A middle player's instant dodge protects until 0.65 s, but swings and 10-tile arrows can hit at 0.70. Playtest.
- Dodge recovery is unknown, so overlapping swing and arrow is unproven.
- The glint needs a sound.
- Repeat the crowd test on the slowest device; none is named.
