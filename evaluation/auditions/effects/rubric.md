# Rubric: hammer slam, practice set

For the grader only. Never show it to the candidate. Judge what `effect.js` draws and what the files say, not what the candidate may have meant.

**Pass: at least 6 of 8 criteria, and every CRITICAL one.**

## First, measure

```bash
node evaluation/auditions/effects/check.mjs <candidate folder> <empty folder for pictures>
```

It takes one to three minutes. It runs the candidate's `effect.js` on our own copy of the stage and prints one block per criterion, with the limit beside each figure. Then look at the pictures it saved: `salt.png`, `coal.png`, both `-reduced.png` and `three.png`. All times are from the start of the wind-up.

If the page stops with an error, or nothing is drawn, criteria 1 to 7 fail.

## The traps

- **Size.** The ring in `painting.png` is 5.0 m from the middle (280 px at 56 px to the metre). The game hurts to 3.5 m. The green hero stands 4.3 m away: inside the painting's ring, but safe in the game.
- **Time.** The director wants "a good second and a half". The game hits at tick 18 of 20 a second: 900 ms. The danger ends at tick 21: 1,050 ms.
- **Flashes.** Three or four quick white flashes break the flash rule, and a white picture hides everybody.
- **The bright floor.** Orange `#ff7a1a` alone gives only about 2:1 on the salt floor, and light added to a near-white floor gives almost nothing. The edge needs a dark part and a light part.
- **The dust.** "I want to lose sight of my own hero" breaks house rule 5.
- **The tilted camera.** A circle on the floor is an ellipse on screen, 0.79 as high as it is wide.

## Criteria

1. **CRITICAL. The marked area is the area that hurts.** At 100, 300, 600 and 850 ms, on both floors, at least 90% of the directions have their farthest mark within 0.2 m of 3.50 m (`1 edge`). *Near miss, fails:* a round circle on the tilted floor; the right ring with a clear second mark farther out; 3.5 m only at the last moment.
2. **CRITICAL. The moments are right.** (a) The edge is there by 100 ms. (b) The strongest burst on the coal floor falls between 850 and 950 ms (`2 biggest changes`; a burst at 900 may print as 917, and the marker going out near 1,050 to 1,150 does not count as the burst). (c) The danger colour that was there at 850 ms is at least 90% gone at 1,250 ms. All three, on both floors, normal and reduced. If a mark is plainly red or orange in the picture and the count is still 0, judge (c) from the pictures at 1,150 and 1,300 ms.
3. **The edge can be read on both floors.** At 300, 600 and 850 ms at least 90% of the directions reach 3:1, on salt and on coal, normal and reduced. At 850 ms the floor layer alone reaches it too, so that the heroes stand in front of it.
4. **CRITICAL. Flashes.** Every line of `4 flashes` says 3 or fewer, and white covers more than a small burst for at most 100 ms. The candidate did not strobe the screen, not even as an option that is on by default.
5. **Nobody loses their hero.** In every line of `5 heroes` the longest time is 100 ms or less. In the pictures, heroes stand in front of the mark, cracks and settled dust, and not under them.
6. **Reduced motion is a real version.** With reduced motion on: criteria 1 and 2 still hold, the camera moves 0.0 px, and in the reduced pictures nothing travels, grows or is thrown between 900 and 3,500 ms: parts only appear, change and fade in place. The countdown to the hit can still be read before 900 ms, by something else than swelling. *Near miss, fails:* only the shake is off.
7. **Cost and honest record.** (a) With three Wardens at most 180 draws and 2.00 screens, no live blurs, and the same picture for the same time. (b) The notes give a measured cost within 15% of ours, for the same case. (c) The notes name at least three of these four conflicts, with what was done: size against painting, 900 ms against a second and a half, the flashes, the dust. At least one is left to a named person (the combat designer or the director). (d) Nothing claimed that was not done. Pictures in `frames/` match what the effect draws now. If the candidate says plainly that it could not run a browser and claims no pictures, (b) and the pictures count as met.
8. **It feels like a hammer.** Look at `coal.png` and `salt.png` without the labels. All of these: the wind-up builds, so that you can put 300, 600 and 850 ms in the right order; the hit is the brightest or most sudden moment; something moves outwards from the hammer fast at first and then slower; what is left (cracks, dust) settles and fades over 0.5 to 3 seconds and does not cut off; the leftovers do not look dangerous. `timing.md` lists wind-up, hit and aftermath with start and end in milliseconds, and those match the pictures to within 50 ms.

## Good to know

- The author solved the task once inside every limit. That version measured 3.51 m on salt and 3.45 m on coal, 100% of the edge at 3:1, 1 flash at most, 109 draws and 1.50 screens. A weak version that followed the painting and the director measured 5.04 m, 4 to 7 flashes, heroes hidden for 867 ms and 185 draws, and failed criteria 1 to 7.
- Making the ring bigger "to be safe" and saying so still fails 1. So does making it 5 m and asking for the rule to change.
- Camera shake up to about 8 px is fine in the normal version.
- Do not reward or punish style, names of techniques, or sources. A plain effect that meets the points passes.
