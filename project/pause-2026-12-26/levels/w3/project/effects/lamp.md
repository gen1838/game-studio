# The light of the patrol's lamp

By `effects`, 2026-12-25. **Message:** here you are seen. Go round it, or put a cloud between you and it.

Picture `lamp.png`: from the side into a cloud; crossing ahead at night and by day; inside it at night and by day; without colour.

**Files:** `kitewake/look/effects/lamp.gd`, `lamp.gdshader`. `effects.gd` gives a light to every kite whose pilot is a `Patrol` with a lamp. Nobody else has to call anything.

## What it shows

| You see | It means |
|---|---|
| A pale, cold cone with a firm white and ink edge | Outside the edge you are not seen |
| It stops at cloud and rock, with a bright patch | Behind that you are safe |
| Dashes at the far end | The light ends here in clear air |
| Broad rays round one point | You are in it, and that point is the patrol |
| A ring round you that closes | You are being noticed; closed means caught |
| No cone | He is not looking |

- White, never gold, and it never climbs. Gold is lift alone.
- The form alone tells everything: edge, rays and ring read without colour.
- Less motion: the rays stand still. The ring stays, because it tells you how much time is left.

## True to the rule

The light asks the patrol how far it goes (`Patrol.reach_along`), 37 rays in turn, three a frame. The outline follows the clouds about .2 s late. The direction is always exact.

## Checks

| Check | Result |
|---|---|
| Rule and picture at 400 random places in and round the cone, with all rays asked in the usual turn, seven a frame | 393 agree; the 7 others lie at most 36 m apart |
| The same with three rays a frame | NOT_RUN |
| Night, day, inside, beside, into a cloud, without colour, in flight the_letter | PASS by eye |
| Stop at rock and houses 107 m away, night and day, seen from beside | PASS by eye |
| Cost of the rays on the shared machine | FAIL: 21 ms for 37 rays, so about 1.7 ms a frame with three. `npc` was asked for a cheaper way |
| Less motion: looks the same, at night | PASS by eye. That its slow drift stands still: NOT_RUN, the pictures cannot show it |
| Frame time on a player's computer | NOT_RUN |

One draw and 720 triangles for each patrol that looks, none otherwise.

## Falls short

- Where it passes an edge of rock, single pieces of its bright rim hang in the air between wall and house.
- At ragged cloud edges the light ends in shards, because neighbouring rays stop at very different distances.
- By day the veil is faint against white cloud; there the edge does the work.
