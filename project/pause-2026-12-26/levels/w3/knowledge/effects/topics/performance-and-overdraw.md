# Cost, overdraw and scaling down

Open this when you set a budget, when a fight stutters, or before you add a full-screen or close-to-camera effect. Numbers in brackets point to `../references.md`. Frame budget and target devices come from the project; ask when they are missing.

## Where the time goes

An effect has four bills. Find out which one you are paying before you change anything.

| Bill | Grows with | First test |
|---|---|---|
| **Painted pixels (overdraw)** | Size on screen × layers × shader length | Shrink the window. Faster? This is it [74] |
| Draw calls | Number of systems, materials, passes | Hide half of the systems, same total area |
| Motion on the CPU | Scripts, `CPUParticles3D`, sorting by depth | Freeze the updates, keep drawing |
| First use | New shaders and textures | Is only the first time slow? |

For effects it is usually the first one. Particles are transparent, they overlap, and nothing hides what lies behind [58] [60]. Two full-screen layers double the work for every pixel [16]. The count of particles says very little: 1,000 sparks of 4 pixels cost less than one puff over the whole screen.

**The camera decides the cost.** The same smoke is cheap far away and ruinous when the player stands in it [15]. Measure at the worst distance.

## Estimate before building

`painted screens = sum of (width × height on screen) ÷ screen area`

Work it out for the busiest moment. Working limits to start from (rules of thumb, replace them with measurements on the slowest target device):

- one ordinary effect at normal distance: under 0.2 screens
- everything in the busiest moment: under 2 screens
- anything over the whole screen: one layer, short, simple shader

Prototype 2 counted the real pixels of each effect with a tool and gave artists the numbers and the responsibility for them [57]. Here, a debug view with a flat faint additive colour on all effects does the same job: brighter means more layers.

## Make it cheaper, in this order

1. **Remove a layer nobody misses.** Turn off each in turn and compare.
2. **Shorten it.** Half the life is half the overlap.
3. **Fewer, larger, better textured.** Many small faint sprites cost more and look worse [58].
4. **Trim the card.** Fit the mesh to the shape, with six or eight corners instead of four, so that no empty border is painted [58].
5. **Cut-out or dithered** instead of transparent, for splashes, scraps and leaves [16] [44].
6. **Simplify the shader.** Fewer texture reads, work moved into the vertex function, no light per pixel. In one engine's close-up test, light per pixel took about seven times as long as light per vertex [52].
7. **Fade near the camera,** and make the vertex shader shrink the card to nothing once it is invisible, or it is still painted [16].
8. **Share materials and textures,** so pieces can be drawn together [59].

**Near fade without a wall.** If everything fades at the same distance, the player sees a moving wall and the cost jumps. Bungie gives each particle a slightly different distance. That looks softer, and the cost changes gradually [61].

## Pools and limits

- **Set a maximum for each family** (impacts, trails, smoke, ambience) and create them all at loading. Allocation in the middle of a fight gives hitches [59].
- **When a pool is full, the oldest one ends early** with a quick fade. O'Conor keeps separate stores by type, so that sparks cannot push out an explosion [57].
- **Limit the rate of big things:** one large explosion at a time, small versions for the rest [57].
- **Skip what cannot be seen:** small and far, or behind the camera [57]. Never skip what warns the player.
- **Plan for the limit from the start.** Halo 3 allowed 256 effects at once. During a demonstration a huge enemy was shown without its effects because the limit had been reached [51].

## Quality levels

| Rank | Examples | When it gets tight |
|---|---|---|
| 1. Rules | Danger, warnings, hits, state | Never cut. At most fewer extra pieces [59] |
| 2. Answer to the player | Muzzle, boost, pick-up | Shorter, fewer accents |
| 3. Life in the world | Seeds, dust, chimneys | Half, then a quarter |
| 4. Finish | Haze, extra embers, distortion | First to go |

- **Distance versions** use fewer, larger pieces, not the same with less opacity [57].
- **Thin steadily.** Bungie removes particles by a random number when the graphics card falls behind, so nothing disappears all at once [61].
- **A level must not change the information.** Compare high and low side by side: same edge, same start, same end.
- Budget by how many can play together, how long it lasts and how rare it is. A rare, short effect may cost more [12].

## Sorting without paying

Sort only what shows a fault. Light that adds, weak contrast, tiny pieces and pieces drawn in birth order rarely do [59]. Choose the look so that order does not matter, before you turn on depth order.

## Measuring

1. Pick the worst case: most copies, closest camera, brightest scene, slowest device.
2. Record frame time with effects on, off and on again. Take the difference in milliseconds. FPS hides it.
3. Use at least ten seconds, and note the worst 1% and not only the average.
4. Make sure V-Sync is off for the test [74].
5. Change one thing. Measure again. Keep the table in the hand-over.

A virtual machine or server without a graphics card draws in software. Its frame times say nothing about a player's machine. Painted area, number of draws and number of live particles are still valid there. Mark real frame time `NOT_RUN` until a real device has run it.

`knowledge/release/topics/measuring-frames.md` covers the method for whole builds.

## Checks

- Painted area at the worst moment is written down, with its method.
- No system or material is created after loading.
- Ten minutes of fighting leaves the number of nodes where it started.
- The low level shows every warning exactly like the high one.
- Standing inside smoke costs no more than the budget.

## Sources

[12] [15] [16] [44] [51] [52] [57] [58] [59] [60] [61] [74].
