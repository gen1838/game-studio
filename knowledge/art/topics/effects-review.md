# Reviewing an effect before it ships

Read this when an effect plays while the player can still be hurt, or must act.

## 1. Write down the job

One line: "tells the player X, at time T, while they are doing Y". If nobody can finish the line, the effect is decoration and gets the smallest budget. Rank it against the danger, the player and the goal.

## 2. Pick the worst case, not the nice case

Combine the conditions that really occur together:

- the danger appearing and active, in its reserved colour
- the brightest and busiest background
- the most copies of the effect at once
- the smallest supported screen
- reduced motion on, then off

Include the time after the effect looks finished. Fading tails do much of the harm because nobody looks at them.

## 3. Sample over time

Take samples at least every 50 ms, and closer around the start of any danger. For each sample calculate what the eye receives.

- **Blended colour** for one layer: `result = below + (above - below) × opacity`, channel by channel, in list order. Ordinary canvas blending works on the screen values directly. Additive or linear engines differ, so use a real capture there.
- **Relative luminance**: divide each channel by 255. If the value is 0.04045 or less, divide by 12.92. Otherwise use `((c + 0.055) / 1.055) ^ 2.4`. Then `L = 0.2126 R + 0.7152 G + 0.0722 B`.
- **Contrast**: `(lighter + 0.05) / (darker + 0.05)`.

Blend both the danger and its surroundings through every layer in front of them. Report the lowest value and the total time below 3:1. The average hides the problem.

**The layer order mistake.** Moving a glow behind a danger removes the veil and leaves a new problem: the danger now sits on the glow. Coral `#FF5A36` on peach `#FFB267` has a contrast of about 1.7:1. Fix the value or size of the glow as well as its order.

## 4. Count flashes

A flash is a rise and fall in brightness, or the reverse. The web guideline counts a pair of opposing changes of 10% or more of full brightness when the darker state is below 0.80, and treats strong red changes as a separate case. More than three in any one second fails, unless the flashing area stays small.

- Slide a one-second window along the timeline. Do not divide the total by the length.
- Add up separate effects that flash close together.
- For the area, the guideline's working figure is 341 by 256 CSS pixels, about 87,000 square pixels, at a common viewing distance.
- A full-screen pulse is always large. Prefer one slow swell to any repeated flash.
- This is a screening calculation. A real capture and a proper analysis tool are stronger evidence, and neither promises safety for every person.

## 5. Count the cost

- **Memory:** width × height × 4 bytes for each uncompressed image. A sheet of 8 by 8 frames at 4096 gives 512 pixel frames. If the effect is drawn at 120 pixels, a 1024 sheet with 128 pixel frames does the same work for one sixteenth of the memory.
- **Painted area:** add the area of every layer in the frame and divide by the screen area. Three full-screen layers cost 3.0 screens, even if two are almost invisible.
- **Test:** shrink the window or resolution. If frame time falls, painted area is the limit. If it does not, look at script or draw count.
- **First use:** load and draw the effect once behind a loading screen to avoid a hitch at the best moment.

In a browser canvas, pre-render soft glows to an image instead of blurring live, and draw with whole pixel positions.

## 6. Repair in this order

1. Shorten it. Most reward effects say enough in 300 to 500 ms, as a rule of thumb.
2. Shrink it, or open a gap around the player and danger.
3. Lower its opacity and move it behind the actors.
4. Change its colour away from anything reserved.
5. Reduce particle count and make each one larger.
6. Move the reward somewhere safer: the player's outline, a score badge or a sound.

Never repair it by moving the danger.

Then check that it still feels like a reward. An effect cut to nothing has failed its job too.

## 7. Evidence to hand over

- A sheet of frames across the full life, with the worst sample marked
- Lowest contrast, time below 3:1, highest flash count in a second, peak painted area and texture memory, before and after
- The calm version beside the full one
- How each number was made: calculated, captured or seen by a person
- A named person to watch it at full speed on a phone

Sources: playbook references 1 to 4, 6 to 11, 13, 16 and 20.
