# The light of the patrol's lamp, and Vesna's mirror

By `effects`, 2026-12-25; mirror, small lamp and new look 2026-12-29. **Message:** here you are seen. 

Pictures: `lamp.png` (ink version), `mirror.png` (flight 17 in the new look).

**Files:** `kitewake/look/effects/lamp.gd`, `lamp.gdshader`. `small_light.gd`, `small_light.gdshader`. `effects.gd` gives a light to every kite with a `Patrol`.

## What it shows

| You see | It means |
|---|---|
| A pale, cold cone with a firm white and deep blue edge | Outside it you are not seen |
| It stops at cloud and rock | Behind that you are safe |
| Dashes at the far end | The light ends here in clear air |
| Broad rays round one point | You are in it, and that point is the patrol |
| A ring round you that closes | You are being noticed; closed means caught |
| No cone | He is not looking |

- White, never gold, never climbing. Gold is lift alone.
- Less motion: the rays stand still, the ring stays.

## Mirror and small lamp

- `Patrol.lamp` false: the same beam at 55 % strength, only while `looking_now`, there and gone in 0.1 s. Width: `lamp_angle`, read every frame. The same closing ring, also when she only hears you.
- `kite.set_meta(&"light", true)`: a small warm white lamp under the kite.

## True to the rule

The light asks the patrol how far it goes (`Patrol.reach_along`), 37 rays in turn: all in 0.3 s while he looks, in 0.6 s between looks or from 350 m on. Whether you are seen the patrol asks for itself.

## Checks

| Check | Result |
|---|---|
| Mirror, 4 spots, 400 places each, standing still | PASS: at least 380 agree; gone 0.13 s after her look |
| In flight past cloud and rock: places seen, but not in the beam | PASS: 0.1 %, for 0.2 s at most, 0.4 s from 600 m; before 0.03 %, 0.1 s |
| Ring for the whole 2 s of warning | PASS: 118 of 120 frames |
| Flight 17, 18 s seen and 18 s hiding, and the lamp at the rock | PASS by eye |
| Small lamp at 70 and 250 m, 19:00, before sky, cloud and rock | PASS by eye |
| Rays, old and new in one run, shared machine | PASS: 0.32 ms a frame, before 0.45; first frame of a look 0.35, before 6.8; between looks 0.16, before 0 |
| Less motion in the new look | PASS by eye |
| Frame time on a player's computer | NOT_RUN |

One draw and 720 triangles for each patrol that looks, none otherwise.

## Falls short

- At edges of rock single pieces of its bright rim hang in the air, at ragged cloud it ends in shards.
- By day the veil is faint against white cloud; there the edge does the work.
