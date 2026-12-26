# Evidence: environment artist

Six attempts: 0e009c, 12a3e0, 80470d (plain); 478199, 5a6458, a3f636 (with notes). Each fix went alone into a copy, then through the full unmodified scorer (50 measured points; repeat run of 0e009c identical). The other 50 points came from three judges. I had no judges for the copies, so looks rest on my eye. Marks below are measured points, before → after.

## Blind check by three fresh judges (after the first draft)

17 before-and-after pairs from the attempts, in random order. The judges were not told that one side was a fix. They are the same family of model as the artists. One picture can carry side effects of a fix, so "better" covers the whole view.

| Fix | Measured | Votes for the fix | Verdict |
|---|---|---|---|
| Lamp in every night view | +0.1 to +0.3 | 12 of 12 | **proven** |
| Steam as a jet | 0, 0, -0.7 | 9 of 9 | **proven to look better**; watch the camera glide |
| Hole shows the view | +0.4, +0.5 | 6 of 6 | **proven** |
| Lighter sky on wet nights | +0.5, +0.8 | 6 of 6 | **proven** |
| Quiet the rival door (12a3e0, 478199) | +1.3, +0.3 | 6 of 6 | **proven** |
| Also darken the goal's pale frame (5a6458, a3f636) | +1.2, +0.9 | 1 of 6 | **rejected**: the number rose, the picture got worse |
| One dark bank for the near plants | +0.1, -0.3 | 0 of 6 | **rejected** |

In 12a3e0 the goal's frame was darkened too; judges liked the quieter rival and disliked that frame. The door sections below are the writer's first reading, before this check.

## Rules

**1. Goal louder than rival: proven.** Fault in all six (0.16 to 1.83 of 5).

| Attempt | Door part | Total |
|---|---|---|
| 5a6458 | 0.35 → 1.60 | 36.3 → 37.5 |
| 12a3e0 | 0.16 → 1.01 | 28.2 → 29.5 |
| a3f636 | 1.03 → 1.92 | 37.3 → 38.2 |
| 478199 | 1.83 → 2.17 | 33.0 → 33.3 |

No part fell. In 12a3e0, 0.4 of the gain is camera jumps that stopped. Still far from full marks. On a wet night the rival in 5a6458 nearly vanishes, so it went slightly too far there.

**2. Hole shows a contrasting view: proven.** Black slabs in 0e009c and 5a6458, which judges disliked. 478199 and a3f636 already had open gaps over pale water.
- Dangers part: 5a6458 4.11 → 4.55, 0e009c 4.86 → 5.22. Totals 36.3 → 36.8, 39.2 → 39.6. Largest loss elsewhere 0.03.
- Weak spot: in 0e009c on a wet night the gaps fell from 8.8 and 6.4 to 3.9 and 2.1 of 10.
- By eye: holes read as holes. The mist's top edge is a little hard.

**3. Lift the sky on wet nights only: proven.** The landmark was weak on wet nights in all six; worst in 0e009c and 80470d.
- Outline contrast: 0e009c 2.3 → 10.6, 80470d 4.7 → 7.7.
- Landmark part: 1.02 → 1.79, 2.05 → 2.61. Totals 39.2 → 40.0, 32.5 → 33.0. Night part unchanged.

**4. A lamp in every view: proven, but small.** Judges called the night yard "the day darkened" in 0e009c, 12a3e0, 80470d and a3f636. 478199, with a moon and one lamp, was praised.
- Night part: 3.61 → 3.86, 2.03 → 2.20, 2.73 → 2.84, 3.94 → 3.99. Totals +0.3, +0.1, +0.1, +0.5 (a3f636's total gain is spread over many parts, so probably not the lamp).
- By eye: clear in 0e009c, 80470d and 12a3e0. Weak in a3f636, where the lamp hangs on pale cloth.

**5. Steam shape: likely.** All six; all three judges.
- Measured: 0e009c 39.2 → 39.2, 478199 33.0 → 33.0, 12a3e0 28.2 → 27.5. The loss in 12a3e0 is four extra camera jumps; cause not found (the untouched copy already jumped there three times).
- By eye at player size: a venting jet instead of a block. Still dense, so that it reads as danger.

**6. Rooted near bank: likely.** Judges disliked clumps in 12a3e0 and 5a6458. Totals 28.2 → 28.3, 36.3 → 36.0. By eye: calmer and grounded, but plain.

**Something in the bottom third: likely.** Not tested. Attempts with water or a quay there (0e009c, a3f636) had the best composition marks.

## Failed

- **Quieting the rival to its wall's tone:** contrast fell (39.7 → 16.7, 31.5 → 11), but it stopped reading as a door. No gain.
- **Shading the rival's whole front:** about the same as removing the frame.
- **Opening the hole only:** gap marks fell from about 8 to 0 in both attempts. Darker beams alone did not help.
- **Mist rising behind the figure:** figure marks fell (5a6458 at noon, 7.2 → 3.0 of 10).
- **Lifting the sky every night:** landmark gained, night part lost more (3.61 → 2.32, 2.73 → 0.77).
- **Steam with a hard spike:** left the bottom corners empty. **Mottled steam:** scored full marks and looked like a lump.

## Way of working

The attempts' files show no clear difference in method between strong and weak. The first steps come from what their checkers missed: a minimum contrast with no upper limit, no goal-to-rival ratio, a ring that skipped the frame, no wet night.

## Script

`standout.mjs` (60 lines) was tried on pictures from 12a3e0, 5a6458 and 0e009c. It flagged the loud rival, slabs, flat steam and lost landmark; most warnings stopped after the fixes. It missed the steam in 12a3e0, which was striped but still a block. It also flags dark holes at night, which can be right. I set its limits on these pictures.
