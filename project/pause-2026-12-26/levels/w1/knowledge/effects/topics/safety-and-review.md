# Safety, reduced motion and review

Open this for anything that flashes, pulses, shakes, fills the screen or moves behind the whole view, and before every hand-over. Numbers in brackets point to `../references.md`. Formulas for luminance and contrast and the sampling method are in `knowledge/art/topics/effects-review.md`. Whether a warning is fair belongs to design and accessibility.

## Flashing light: the limits

Flashing can cause seizures in some people, also in those who never had one. It is therefore a safety limit and not a matter of taste.

From the web standard [75]:

- **No more than three flashes in any one second.** One flash is a pair of opposite changes in brightness, up and down.
- A change counts from 10% of maximum relative luminance upward, when the darker state is below 0.80.
- **Strong red is counted separately** and is more dangerous.
- Only a small area is exempt: less than a quarter of any 10 degree part of the view. In the standard's reference that is a quarter of 341 × 256 pixels on a 1024 × 768 screen. Many screens are larger or closer, so stay well under it.
- Look at loops while they loop, and at the largest size.
- An option to switch flashing off does not excuse it. The seizure can come before the menu.

EA's free tool IRIS also warns at **two to three flashes a second kept up for five seconds**, and at harmful patterns shown for half a second or longer [77]. Stripes are a trigger of their own: more than five light and dark pairs that move or flicker over a large area are considered risky [78] [79].

## What this means for effects

| Common wish | Do this |
|---|---|
| White flash over the whole screen | One slow swell, or a bright edge around the picture |
| Rapid fire with a strong muzzle flash | Steady small glow, changes below 10%, sparks instead |
| Strobing warning | One clear change of shape and one swell per warning |
| Lightning | One flash with a slow end, at most three in any second, and pauses |
| Flickering fire light | Slow noise, small range |
| Alarm in red | Darker, less saturated red, with an outline and an icon |
| Fast striped wind or speed lines | Few, uneven, tapering, never an even grid |

- **Add up all sources.** Three harmless effects at once can make five flashes a second. Test the busiest second of the game, not one effect on its own.
- **Set a limit in code** for large flashes: one shared gate that lets through at most two in a second and turns the rest into a glow. The number is a rule of thumb below the standard's three.
- **Check hit stop and shake too.** A white frame per hit in a combo is a flash.

## Reduced motion

The standard asks that movement started by an action can be switched off unless it is essential [76]. For effects this means: **same information, less movement.**

| Full | Reduced |
|---|---|
| Pieces fly past the camera | Off, or few and far away |
| Speed lines | Off. Speed stays in sound and in the display |
| Growing shock ring | Ring at its final size, fades in and out |
| Swirl, pulse, wobble | Still shape, one change of brightness |
| Shake, zoom, distortion | Off |
| Warning that charges | Kept: same start, same end, same size |

- **Never remove a warning or change its timing.** Compare the two versions on one time axis.
- Read the setting at the start of each effect *and* when it changes.
- A reduced version is a design of its own. Look at it alone and ask whether it still feels like something.

## Test with tools

1. Record the busiest ten seconds at full size, losslessly if possible, at the real frame rate.
2. Calculate mean brightness over areas of a quarter of a 341 × 256 block and count opposite changes in every sliding second.
3. Run a proper analyser when one is allowed. IRIS is free and open. PEAT may not be used for commercial games, and the Harding test is the paid alternative [78].
4. No tool promises safety for everyone. IRIS says so itself [77]. Write "passed the calculation" and never "safe".
5. **Never test on a person who may be sensitive.**

## Review

**While building**

- Show grey blocks early. Early reactions are cheap to use, late ones are not [6].
- Always judge inside the game, at the game camera. Everything looks good on black [14].
- Step through frame by frame, then at a quarter speed, then at full speed. Halo 3 added slow motion to its reviews, because players would see it that way [51].
- Offer three versions and the reason for your choice [1].

**Ask someone who has not seen it,** without explaining:

1. What did that tell you?
2. Whose was it, and could it hurt you?
3. Where was the edge? When was it over?
4. What did you look at first?

What they read counts more than what you meant [2].

**Common findings and first answers**

| Finding | First answer |
|---|---|
| "Too much" | Remove a layer, then shorten the tail |
| "Weak" | Add a quiet beat before it. Sharpen the peak. Do not add particles |
| "Does not belong" | Take light and colours from the scene, share an edge style |
| "Looks cheap" | Straight curves, visible repeat or a card edge |
| "Did not notice it" | If it carries a rule: contrast and place. If not: good |

## Hand-over

- Timing sheet with start, peak and end signal, planned and measured
- Pictures at 0, 50, 100, 200, 400 and 800 ms at the game camera
- Brightest and darkest background, greyscale, and the busiest second
- Reduced version beside the full one
- Highest number of flashes in any second, the area, and how it was calculated
- Painted area, draw count, live particles; frame time or `NOT_RUN`
- Asset register entries for every texture, also for those made in code
- What only a person can judge, and who will do it

## Sources

[1] [2] [6] [14] [51] [75] [76] [77] [78] [79].
