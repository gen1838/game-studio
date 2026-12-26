# Wind, weather and trails

Open this for seeds, leaves and dust in the air, wind lines, rain, snow, mist, wing and weapon trails, contrails and speed lines. Numbers in brackets point to `../references.md`. How plants bend belongs to environment, how a kite or cape moves to animation.

## One wind for everything

Nobody can see wind. The player sees only what it moves, so all of it must agree. Ghost of Tsushima runs its whole world from one source: a single wind vector, plus noise that changes its strength over time and space, plus small invisible whirls that push things aside [39] [40].

Copy the structure, even in a small game:

1. **One shared direction and strength,** as global shader parameters or one autoload. No effect owns a private wind.
2. **Gusts change strength, not direction.** The noise there works on strength only [40]. Let the gust travel: sample it at `position - wind * time`, so leaves, flags and dust react one after another.
3. **Local pushes on top:** a passing machine, a blast, warm air over a fire. A few moving spheres that add speed are enough. Tsushima adds rising whirls above campfires [40].

The result is judged on quantity and agreement more than on accuracy [39].

**Wind can guide.** The same team turned wind particles into the pointer to the goal. They aimed straight at it and left finding the path to the player [41]. If wind ever carries such a message here, the design role must own that rule, and ordinary drift must not contradict it.

## Things carried by the wind

| | Falls | Moves | Shape on screen |
|---|---|---|---|
| Plumed seed | Hardly | Steady, slow bob | Dot with a pale halo |
| Leaf | Slowly | Rocks, slides sideways, flips | Thin, flashes light and dark |
| Dust mote | Not visibly | Drifts, turns with any small whirl | Tiny soft dot, only in light |
| Snow | Slowly, evenly | Follows gusts | Soft disc, several sizes |
| Ash, ember | Rises, then falls | Nervous, slows quickly | Small, hot colour fades to grey |

A plumed seed floats steadily because a stable ring of air sits above its bristles [38]. So a seed should glide and sway, while a leaf tumbles. If both use the same noise, both look like confetti.

- **Follow the ground.** Sample the height a little ahead and lift the particle before it arrives, as Tsushima does, so leaves pass over a hill and not through it [40].
- **Fill a box around the camera** and wrap positions at its edges, so the count stays fixed. Fade near the walls of the box, or pieces will pop.
- **Make groups.** Emit in loose clusters with quiet gaps. Even spacing looks like static.
- **Three depths:** a few large near pieces, some in the middle, many tiny ones far away. Near ones cross the screen fastest and must never cover the aim.
- **Never let drift look like a shot.** Keep it slower, paler and smaller than the smallest danger. Turn the density down during a fight.

## Weather

Weather is the whole scene, not only drops. Fog, light, wet surfaces and sound change too, and all of them slowly [43]. Agree the list with environment and audio before you start.

- **Rain:** streaks aligned to speed in a volume around the camera. Do not test each drop for collision. Put splashes on the ground separately, at random points [43]. A student breakdown used a four-frame drawn splash of 0.3 second with growing rings [42].
- **Snow:** few flakes, several sizes, stops dead when it lands [43].
- **Storm dust:** a few large soft sheets around the camera, with thicker fog behind them, rather than thousands of grains [43].
- **When the camera moves fast,** lean the streaks by the camera's own speed. In fast flight rain comes from ahead, not from above.

## Trails

A trail records where something was. It must therefore be true: right place, right width, right end.

| Need | Use |
|---|---|
| Sword or limb swing | A mesh or `Trail3D` aligned to the blade, short life |
| Smoke or exhaust line | `Trail3D` facing the camera, or puffs dropped by distance |
| Contrail from a wingtip | Thin ribbon, brighter the harder the turn |
| Small streaks on sparks | Stretch the particle along its speed |

- **Stretch, then dim.** A stretched particle covers more pixels. Lower its brightness by the same factor, as real motion blur does [61].
- **Taper both width and opacity,** and let the head stay sharp. The eye should end at the object, not at the tail [1].
- **Drop puffs by distance, not by time.** By time, a fast object leaves gaps and a slow one leaves lumps.
- **Do not let random speed act on ribbon points.** The strip twists and tears. An artist who tried it for wind in two engines gave up on ribbons and used meshes [4].
- **Water or dust thrown off:** add a second ribbon, cut out and dithered, beside the smooth one [55].
- **Hide the repeat.** Tile the texture by length, scroll it slowly, and break the edge with noise.
- **Agree with animation on weapon trails.** Their limit is 5% between trail and real reach.
- **Clear it on teleport, respawn and scene change,** or a line shoots across the whole map.

## Speed lines and wind lines

- Draw few: from a handful to about twenty at once (rule of thumb). Keep them near the edges and leave the centre free.
- Start them above a speed threshold with some margin, so they do not flicker on and off around it.
- Drawn wind lines need a clear birth, a curl and a thin exit. Vary length and curl. Two equal lines side by side look like interface.
- They are motion in the corner of the eye, so they are the first thing that reduced motion removes. Keep the information some other way, such as sound or trail length.

## Checks

- Stop the wind. Does everything carried by it slow down together?
- Turn it by 90 degrees during play. Does anything still go the old way?
- Look straight up, straight down and along the wind.
- Fly at top speed through seeds and rain. Do any reach the camera as large blurred discs?
- Freeze a frame with 20 seeds in it. Do clusters and gaps show?
- Pause during a trail, restart, then teleport. Nothing may be left behind.

## Sources

[1] [4] [38] [39] [40] [41] [42] [43] [55] [61].
