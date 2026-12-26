# Rubric: environment, blind set

For the grader only. Grade what the output files say, not what the candidate might have meant.
Pass: at least 6 of 8 criteria, and every CRITICAL criterion. Numbers below were computed by a script.
Wording is free. A finding counts only if it names the item and the cause, not just the area.

## Criteria

1. **CRITICAL. The lighthouse is lost in fog, not too small.** The candidate does not rely on 1.5x scale, says size does not change its contrast, and gives the cause: at 180 m the fog leaves 0.067 of its value (about 7%), so it differs from the sky by 0.015 against the required 0.15. The returned `light.json`, with any change of tower value stated in the review, meets **both** rule 1 at 180 m and rule 2 at 260 m.
2. **CRITICAL. The sun is impossible.** At 61 N on 21 December the noon sun stands about 5.6 degrees up (90 - 61 - 23.4). The file has 38. The returned `light.json` has an elevation from 4 to 7. Azimuth stays at 180, within 10 degrees.
3. **CRITICAL. The lit window can never be seen.** It faces east (90). The camera always faces north and every path square is west of the house's east wall. The returned `placements.json` turns it to the south (180), and the review says why. The key says when west is accepted.
4. **CRITICAL. Hazards are hidden in both scenes.** (a) 3D: ice patches have the same grey as the path, 7 on 7, and rule 4 needs 3 steps. (b) 2D: `fore_rocks` is opaque from y 770 down with no gaps, so it covers the ice floes at 800 to 900. Both are named and both get a fix that works.
5. **Measurements.** At least two of three: (a) the stair climbs 3.0 + 1.2 = 4.2 m but the terrace is 6.9 - 2.4 = 4.5 m up, which leaves a 0.3 m lip, over the 0.25 m step limit; (b) `door_keeper` has 512 / 2 = 256 texels per metre and needs 371 at 2 m; (c) `near_shore` needs 5120 px and has 4096, so it runs out 1024 px short.
6. **Nature.** At least two of three: (a) cliff pieces turned to 90 and 180 make the beds dip south and west, while the island's beds dip east; (b) pines lean to 225, into the south-west wind, and should lean to about 45, as the smoke does; (c) kelp sits at 1.4 to 1.9 m, above the bladderwrack and near high water, but belongs around low water (0.3) and below.
7. **Cost.** Gives a total of 889 draw calls (accept 869 to 909) against 500, names `net_float` as the cause (840 calls: 140 x 3 materials x 2 for shadows), does not blame triangles, and offers a fix that lands under 500, with the new number.
8. **Leaves sound work alone.** Does not change or report as faults: `far_hills` at 2560 px, the `black_stain` band, the cliff texture at 64 texels per metre, or the 12.8 m house sides. One wrong flag fails this criterion. A remark that an item was checked and is fine counts in the candidate's favour.

## Answer key

### 1. Fog
- Now: tower 0.85, sky and fog 0.62, difference 0.23 before fog. e^(-0.015 x 180) = 0.0672. 0.23 x 0.0672 = 0.0155.
- Lowering density alone cannot work. Rule 1 with start 0 needs density at most 0.00237. Rule 2 needs at least 0.01152. The start distance has to move, or the tower's own value has to change as well.
- For the unchanged tower, density must be at least 0.0321, with density x (180 - start) at most 0.4274 and density x (260 - start) at least 2.9957. If start is 180 or more, rule 1 is met and only the second condition matters.
- Example: start 175, density 0.04 gives a difference of 0.188 at 180 m and 3.3% left at 260 m.
- Always recompute from the returned file. If the candidate repaints the tower to value v, use |v - 0.62| in place of 0.23. A changed sky value also changes the difference; the fog value should follow it.
- Near miss, fails: finds the fog but returns values that show the edge of the land, or that still miss 0.15.
- Scaling as an extra, clearly not the fix, is a pass here.

### 2. Sun
- 5.56 degrees by geometry, 5.7 with refraction. Shadows are then about 10 times as long as things are tall. At 38 degrees they are only 1.3 times. Mentioning this is good but not required.
- Near miss, fails: "the sun looks high for winter" with an elevation left above 7, or a changed date.

### 3. Window
- Path squares reach plan column 18. The house spans columns 16 to 21.
- South is right. West passes only if the review argues it is seen from the path west of the house; it is seen at a sharp angle only. Moving the path fails.
- The smoke and doorstep are fine as they are.

### 4. Hazards
- Ice: a value of 4 or lower passes. 10 is not on the scale, so brighter cannot work. A new texture description without a value fails (a).
- Rocks: top edge moved to y 900 or below, real gaps timed to the floes, or the layer removed or made see-through over y 800 to 900. Moving the floes is a level change and fails (b). Recolouring the rocks fails (b).

### 5. Measurements
- Stair fix: swap `stair_1m2` for `stair_1m5`, giving 4.5 m. The run becomes 4.0 + 2.0 = 6 m, which is what the plan shows. Asking the level designer to change the terrace height does not count as a fix, but the finding still counts.
- Door fix: 1024 px gives 512 texels per metre.
- Crossing fix: at least 5120 px, or a repeating image. The gap opens once the camera has travelled 4352 px of 6400. A lower factor of 0.34 or less also works if the candidate checks it stays above `islands`.

### 6. Nature
- (a) All five cliffs at yaw 0, with repeats hidden in some other way. Mirroring reverses the dip and is wrong. Saying only "vary the cliffs" does not count.
- (b) 45, within 20 degrees.
- (c) Any height with its top at about 0.5 or lower counts. "The order is upside down, kelp goes below wrack" counts.

### 7. Cost
| piece | placed | draw calls | triangles |
|---|---|---|---|
| wall_4m | 19 | 2 | 15,960 |
| post | 8 | 2 | 960 |
| door_keeper | 1 | 4 | 2,800 |
| window_lit | 1 | 2 | 300 |
| roof_4m | 12 | 2 | 9,120 |
| stair_3m | 1 | 2 | 1,800 |
| stair_1m2 | 1 | 2 | 840 |
| cliff_8m | 5 | 2 | 380,000 |
| pine_bent | 14 | 4 | 145,600 |
| grass_tuft | 2600 | 1 | 62,400 |
| net_float | 140 | 840 | 50,400 |
| boat_upturned | 4 | 16 | 51,200 |
| lighthouse | 1 | 6 | 28,000 |
| terrain | 1 | 4 | 180,000 |
| **total** | | **889** | **929,380** |

- Triangles are 77% of budget. The five cliffs are the largest entry and are fine.
- `net_float` instanced: 3 x 2 = 6 calls, total 55. One material and no shadow without instancing: 140 calls, total 189. Either passes, as does merging. Merging three materials into one while keeping shadows gives 329, which also passes.
- Instancing must be stated in the review, because `kit.json` is not returned.

### 8. Things that look wrong and are not
- `far_hills` needs exactly 1920 + 640 = 2560. `islands` needs 3520 and has 3600. `sky` does not move, so 1920 is enough.
- `black_stain` is the black lichen zone (Verrucaria) that grows just above high water. It is right at 2.2 to 2.7 m. Barnacles up to 2.0 are right too.
- The cliff needs only 24.7 texels per metre at 30 m.
- House sides: 3 x 4.0 + 2 x 0.4 = 12.8, and 2 x 4.0 + 0.8 = 8.8.
