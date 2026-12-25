# Shape, value and colour

Open this when an effect is hard to read, looks like another one, vanishes on some backgrounds or turns into white fog. Numbers in brackets point to `../references.md`. How to calculate contrast is in `knowledge/art/topics/effects-review.md`. Reserved colours are in the art role's style guide: use them, never invent new ones.

## Decide in this order

Outline, then brightness, then movement, then hue. Hue comes last because it fails first: coloured light, colour-blind players, fog and glow all change it. Colour must never be the only sign of a state [2].

## Shape

Every shape makes a promise about the rule behind it.

| Shape | Reads as | Use for |
|---|---|---|
| Spikes, shards, straight edges | Sudden, harmful | Hits, hostile shots |
| Round, soft, closed | Calm, held, helpful | Healing, shields, rest |
| Teardrop, arrow, comet | Direction | Projectiles, dashes |
| Ring on the ground | A place that matters, often "come in" [2] | Goals. Hostile rings need another cue |
| Broken, torn edges | Fading, weak | The end of anything |

- **Match the outline to the rule.** If the damage is a disc of 4 m, the readable edge stands at 4 m. If the art is messy, add a clean ring at the true edge [1].
- **Contrast shapes inside one family.** Overwatch gave one hero soft floating shapes for healing and shrapnel for harm, and kept iterating until the two felt different [21].
- **Cover the pose as little as possible.** RAGE 2 sends blood outward along the surface it hit. It breaks the outline of the enemy and leaves the body visible [13].
- **Check the silhouette alone.** Fill the effect with flat black on white. If two effects of different meaning have the same black shape, change one.

Use three sizes: one main shape, a few medium ones, small accents. Uneven numbers and gaps look natural. An equal scatter reads as noise. Randomising *where* a burst emits, rather than each particle, gives clumps with gaps [61].

## Value

**One focal point.** The brightest spot sits where the player must look: the head of the projectile, the point of contact. Everything else steps down from there [1].

**Make room for the bright part.** Brightness is a difference. On a mid-grey sky at 0.5, a glow can add only 0.5. Darken the background a little first, to 0.2, and the same glow gains 0.8 [3]. So:

- put a soft dark shape under the glow, slightly larger and barely visible
- place dark pieces right after the bright frame [7]
- order layers dark at the back, bright in front, small accents on top [11]

This matters most in Compatibility, where colour stops at 1.0 and there is no brighter white to reach for (see `godot-particles.md`).

**Leave the extremes alone.** Keep pure white for one or two frames at the peak, on a small area (rule of thumb; Riot's guide is reported to warn against pure black and white too [23]). An effect that is white all over has no shape left.

**Rank it against the scene.** Riot's order from quiet to loud is ground, characters, effects, interface [22]. In a game about dodging, danger comes above your own effects. Say so in the notes and check it with several effects at once.

**Test on both ends.** One capture on the brightest background, one on the darkest. Additive glow disappears on bright sky. Dark smoke disappears at night. If an effect must work on both, give it a bright core *and* a dark edge.

## Colour

- **Build a ramp, not a tint.** Four or five steps from dark to near white, and let the hue turn on the way: dark red, red, orange, yellow, pale yellow. Each element gets its own ramp [1]. A tint of one hue looks like coloured plastic.
- **Colour a grey texture through the ramp.** One texture then serves many effects, and the range is richer than a flat tint. Halo 3 did this for some 30 muzzle flashes with a grey image and a strip of 256 colours [51].
- **Give each ability a second colour.** An all-orange shot is lost among fires. A little blue beside it brings it back [13]. Main colour carries the family, second colour separates it from the scene.
- **Keep some of every channel in glowing colours.** Layers that add up should end in white. Orange with no blue in it can only pile up to yellow [53].
- **Spread the ramp across the parts.** Cooler at the muzzle, warmer at the impact pulls the eye along the path [13].
- **Reserve colours by meaning,** then stay with them. Similar things look similar, and different things do not [2]. Healing that looks like damage is a bug, not a style.

## When it is lost on screen

Try in this order. Each step is one change and one new capture.

1. Remove a layer. Usually the haze.
2. Raise the contrast of the main shape only: dark edge or dark shape beneath.
3. Cut the count by half and make the rest larger.
4. Change its movement so it differs from what lies behind: still against moving, across against along.
5. Only then change the hue.

## Fast checks

- **Greyscale capture at half size.** Can you point to the main shape within a second? Blizzard artists check in greyscale as well [11].
- **Blur it** until only big shapes remain. The focal point must survive.
- **Three versions:** too weak, too strong, chosen. Compare side by side in the scene [1].
- **Beside its neighbours:** all effects of one team in one picture, all of the other team in a second. Someone new sorts them by side without help.

## Sources

[1] [2] [3] [7] [11] [13] [21] [22] [23] [51] [53] [61].
