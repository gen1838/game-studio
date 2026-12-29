# The light of the patrol's lamp, and Vesna's mirror

By `effects`, 2026-12-25; mirror, small lamp and new look 2026-12-29. **Message:** here you are seen. 

Pictures: `lamp.png` (ink version), `mirror.png` (flight 17 in the new look).

**Files:** `kitewake/look/effects/lamp.gd`, `lamp.gdshader`. `small_light.gd`, `small_light.gdshader`. `effects.gd` gives a light to every kite with a `Patrol`.

## What it shows

| You see | It means |
|---|---|
| A pale, cold cone with a firm white and deep blue edge | Outside the edge you are not seen |
| It stops at cloud and rock | Behind that you are safe |
| Dashes at the far end | The light ends here in clear air |
| Broad rays round one point | You are in it, and that point is the patrol |
| A ring round you that closes | You are being noticed; closed means caught |
| No cone | He is not looking |

- White, never gold, and it never climbs. Gold is lift alone.
- Less motion: the rays stand still, the ring stays.

## Mirror and small lamp

- `Patrol.lamp` false: the same beam at 55 % strength, only while `looking_now`, there and gone in 0.1 s. Width: `lamp_angle`, read every frame. The same closing ring, also when she only hears you.
- `kite.set_meta(&"light", true)`: a small warm white lamp under the kite.

## True to the rule

The light asks the patrol how far it goes (`Patrol.reach_along`), 37 rays in turn, three a frame. The outline follows the clouds about .2 s late.

## Checks

| Check | Result |
|---|---|
| Rule and picture at 400 random places in and round the cone, with all rays asked in the usual turn, seven a frame | 393 agree; the 7 others lie at most 36 m apart |
| Mirror, 15 degrees, 400 random places at each of 4 spots, three rays a frame, patrol standing still | PASS: at least 380 agree at each; gone 0.13 s after her look |
| Flight 17, 18 s seen and 18 s hiding, and the lamp at the rock | PASS by eye |
| Small lamp at 70 and 250 m, 19:00, before sky, cloud, rock and pale cloud | PASS by eye, 960 by 540 |
| Ink version: night, day, inside, beside, into a cloud, at rock | PASS by eye |
| Cost of the rays on the shared machine | FAIL on 25 December: about 1.7 ms a frame |
| Less motion in the new look | NOT_RUN |
| Frame time on a player's computer | NOT_RUN |

One draw and 720 triangles for each patrol that looks, none otherwise.

## Falls short

- At edges of rock single pieces of its bright rim hang in the air, at ragged cloud it ends in shards.
- By day the veil is faint against white cloud; there the edge does the work.
