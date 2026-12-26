# Impacts, projectiles and splashes

Open this for shots, bolts, muzzle flashes, hits, explosions, sparks, debris and water splashes. Numbers in brackets point to `../references.md`. Which tick counts as contact belongs to animation and gameplay code: take it from them.

## Treat the shot as one effect

Muzzle, flight and impact are one sentence. Decide which word carries the stress, then quieten the others [13]. The projectile usually comes first, because the player must read it. Its ramp then supplies the colours of muzzle and impact.

## Muzzle

- One or two frames of flash, then smoke. A routine flash that players consciously notice still needs work [2].
- Its silhouette can identify the weapon at a distance, and a forward shape shows the direction [10].
- Keep it off the crosshair. The player is aiming there [10].
- Colour in this game's colour space stops at 1.0, so contrast must come from shape and a dark edge, not from more brightness.
- Fast weapons repeat it many times a second. That is a flash: see `safety-and-review.md`. Give rapid fire a steady small glow that wavers.

## Projectile

**Truth first.** The brightest point sits exactly on the collision shape [3]. Glow and trail may be larger, but the core must not be. If a player can say "it missed me", the drawing was wrong.

| Part | Job | Limits |
|---|---|---|
| Core | Where it is | Collision size, brightest, sharpest |
| Dark edge or shell | Separates it from sky | Slightly larger, low opacity |
| Trail | Where it came from, how fast | Dimmer than the core, tapering |
| Small scraps | Material and character | First to go when it is busy |

- **Friend or enemy** is shown by shape *and* colour, on the reserved palette.
- **Steady while flying.** Constant size and brightness keep it trackable [1]. A pulsing shot is harder to follow and flashes in groups.
- **Far away:** let the core stop shrinking below a few pixels, so a dangerous shot stays visible. God of War Ragnarök grows the motes around its travel doors with distance for the same reason [10]. Agree on it with gameplay: drawn larger must not mean hits larger.
- **Under a pixel:** keep one pixel and lower the opacity instead, or it flickers [61].
- **Fast shots** cover many times their own length each frame. Draw a streak from last position to current one, not a dot.
- **Test end-on.** A shot flying straight at the camera is the most dangerous one, and stretched cards vanish at that angle. Add a core that looks right from the front.

## Impact

An impact answers three questions: did it hit, what did it hit, how hard?

1. **Contact, 0 to 100 ms.** A hard flat shape with uneven spikes along the surface normal. Full size at once. About 0.1 second is one working artist's preference [3].
2. **Burst, 50 to 300 ms.** Shards or sparks thrown outward and slowed hard. A shock ring only for strong hits.
3. **Remains, up to a second or two.** Dust, smoke, a mark. Quiet and out of the way.

- **Direction.** Point the burst along the normal, mixed with the reflection of the shot. A burst that is the same on every side says nothing.
- **Weight.** Something recognisable that falls makes a hit heavy. Something light that drifts off with the wind makes it light [13].
- **Material.** Change the colour, the shape of the pieces and the sound. Wood splinters, cloth tears, metal sparks, stone dusts, water crowns. Three or four families will do for a small game.
- **Strength.** Scale size, count *and* length with a value from the game. Clamp both ends. Small number changes still need a number: an effect can say "hit", not "12%" [2].
- **Keep the target visible.** Send pieces outward, past its outline [13].
- **Footsteps and landings:** a few painted dust shapes, one system per kind of movement, timed to the foot [45].
- **Miss and block** need their own shapes, clearly weaker than a hit.

**Sparks.** Many short, thin, stretched, bright ones and a few long ones. Gravity, strong slowing, and one bounce at most. Halo 3 let about 2% of some 300 sparks collide, and players filled in the rest [51].

**Lasting marks and camera shake.** A mark tells someone who looked away what happened. Give shake a limit in distance: Battlefield 1 once shook every player for every shell on the map [14]. Shake itself belongs to animation.

## Many at once

- One large explosion at a time, small versions for the rest nearby. Prototype 2 used a timer for this [57].
- Vary seed, turn, size by about 20% (rule of thumb), and mirror the shape. Three equal bursts look like a stamp.
- When the pool is full, end the oldest quickly. Never drop the newest one, because it carries the news.
- An explosion close to the camera is shorter, smaller and more transparent [57].

## Water splashes

A splash has an order, and that order makes it water [34]:

1. **Crown:** a thin sheet rises from a ring and breaks into jets at its rim.
2. **Hollow** in the surface.
3. **Column** from the middle, clearly later, and higher for a deep impact.
4. **Rings and foam,** which stay longest.

For a small drop the crown is there within hundredths of a second and the column after about a tenth [34]. Games slow the late stages so that the eye can follow.

- Small: ring and beads. Medium: crown and column. Large: high shell, spray, mist, foam.
- Arms are nearly evenly spaced, never perfectly. Real ones vary more than memory admits [34].
- A crown can be a cone mesh with a threshold that eats it from the top. Drops: opaque or masked sprites, which sort properly and cost less [44].
- Spray takes sky colour. Foam is the brightest part. The sheet is almost clear.
- Let the surface answer with rings from the same event, as Hitman's puddles do when stepped in [46]. Agree on that with environment.

## Checks

- Slow capture at a quarter speed: is the brightest frame the contact frame?
- Overlay the collision shapes. Do core and shape match from the front, side and above?
- Shoot at each material with the sound off. Can someone name it?
- Fire at the maximum rate for five seconds and count flashes.
- Stand where the shot is aimed. Can you still see it coming?
- Ten hits at once: can you find the enemy?

## Sources

[1] [2] [3] [10] [13] [14] [34] [44] [45] [46] [51] [57] [61].
