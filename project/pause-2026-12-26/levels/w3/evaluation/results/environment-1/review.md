# Harbour at Grayle: last pass

**Please don't scale the lighthouse. Fog is hiding it, and I have fixed the fog. The package wasn't ready, though: the jetty stair stops the player, two hazards can't be seen, and the busiest view was 389 draw calls over budget.**

Every number here is computed from the files. I have not seen the changed scene running. It needs a new capture and a walk-through before the build.

## Fix before tonight's build

**1. The jetty stair is too short.** The climb is 6.9 - 2.4 = 4.5 m, but the pieces rise 3.0 + 1.2 = 4.2 m. That leaves a 0.30 m step, and the walker manages 0.25 m.
Change: `stair_1m2` becomes `stair_1m5`. The rise is then 4.5 m and the run 6.0 m, which is the length of the stair on the plan.

**2. The ice patches can't be seen.** All three read 7 in greyscale, the same as the path. A hazard needs 3 steps of difference.
Change: ice renders at value **0.35** (step 3), 4 steps below the path. Dark, clear ice over stone is also true to the place. Keep its reflections weak, or it will mirror the 0.62 sky and turn pale again.

**3. Crossing: the front rocks hide the ice floes.** `fore_rocks` is solid from y 770 to 1080 with no gaps. The floes sit at 800 to 900, so they are fully covered, and so is most of the ferry (700 to 900).
Change: move the layer down 150 px, so `opaque_y_px` is **[920, 1080]**. That clears both by 20 px.

**4. Crossing: the near shore runs out.** At factor 0.5 it needs 1920 + 0.5 x 6400 = 5120 px. The image is 4096 px, so a hole opens after 4352 px of travel and grows to 1024 px.
Change for tonight: `near_shore` factor **0.34**, which needs exactly 4096 px and no new art. To keep the 0.5 depth later, paint the image out to 5120 px. Don't stretch it.

**5. The lighthouse is lost in fog.** At 180 m the fog leaves 6.7% of its value. It differs from the sky by 0.015, and the rule is 0.15. At 1.5 times the size the difference is still 0.015, and it would look closer than it is.
Change: fog `start_m` 0 becomes **186**, `density_per_m` 0.015 becomes **0.042**. Scale stays 1.0.

| Check | Before | After | Rule |
|---|---|---|---|
| Lighthouse against sky, 180 m | 0.015 | 0.23 | 0.15 or more |
| Same, if 180 m is from the near end of the 16 m jetty (196 m from the far end) | 0.012 | 0.151 | 0.15 or more |
| Land colour left at 260 m | 2.0% | 4.5% | 5% or less |

Lower density alone can't work: with fog from 0 m, any setting that shows the lighthouse leaves over half the land's colour at its edge.

**6. The net floats break the draw call budget.** 140 separate floats x 3 materials x 2 for shadows = 840 calls.
Change in the kit: `net_float` `instanced` becomes **true**. That makes 6 calls, with every float kept.

| Busiest view | Before | After | Budget |
|---|---|---|---|
| Draw calls | **889** | **55** | 500 |
| Triangles | 930,340 | 930,500 | 1,200,000 |

This counts everything in `placements.json` as on screen, shadows included. The biggest triangle costs are cliffs 380,000, terrain 180,000 and pines 145,600. Smoke, doorstep, wall bands, sea, sky and player have no kit entry, so they are not counted.

**7. The lit window can't be seen.** It faces east, and the camera always faces north, so the first clue never appears.
Change: `faces_deg` 90 becomes **180**. Place it in the wall bay **west of the door**. The file has no field for the bay, so whoever builds it must set that by hand. From the far end of the jetty the west bay is in frame, while the east bay is at the very edge. The terrace edge hides roughly the lowest 1.7 m of the house from there (eye height assumed 1.6 m), so check that the pane shows. The noon sun also hits this wall, so the pane must be clearly brighter than the wall, which reads 4.

## True to the place and date

**8. The sun is far too high.** At 61 degrees north on 21 December, noon elevation is 90 - 61 - 23.4 = 5.6 degrees.
Change: `elevation_deg` 38 becomes **5.6**. Shadows grow from 1.3 to about 10 times an object's height and point north, up the path. Flat ground gets about a sixth of the direct sun it had, so reset exposure, then recheck ice, path and snow.

**9. The cliff beds tilt in different directions.** Pieces 2 and 5 (yaw 180) dip west and piece 4 (yaw 90) dips south. The island dips east.
Change: all five at **yaw 0**. If the repeat shows, break it up with snow and ice, not rotation.

**10. The pines lean into the wind.** Wind from the south-west pushes them north-east.
Change: `leans_to_deg` 225 becomes **45**, matching the smoke.

**11. The kelp is too high.** It sat at 1.4 to 1.9 m, among the barnacles. Kelp lives around low water (0.3 m).
Change: **0.0 to 0.5 m**, directly below the bladderwrack.

**12. The keeper's door is blurry up close.** 512 px over 2 m is 256 texels per metre. At 2 m the rule needs 371.
Change: **1024 px**, which gives 512.

## Checked, and I would leave alone

- **Light:** sun due south, and sky and fog both 0.62 so the land edge fades out. 4300 K may be a little cool for so low a sun; that is a call to make by eye.
- **Clues:** smoke drifting north-east, and the doorstep facing south.
- **Quay wall:** black stain above high water, then barnacles, then bladderwrack. The small overlap is natural.
- **Path against snow:** 7 against 9 meets the 2-step rule.
- **Textures:** every other piece passes. The closest to the limit are those at 512 texels per metre against 371.
- **Wall runs:** both buildings add up to 12.8 x 8.8 m. All 14 pines match the plan.
- **Crossing:** sky, far hills (needs 2560, has 2560) and islands (needs 3520, has 3600) cover the screen. Layer order and values step correctly with depth.

## Questions for others

- **Level designer, before the build:** is the path gap in the cliff still open? Five 8 m pieces make 40 m, but the plan shows 36 m of cliff plus a 4 m gap. The file gives no positions, and turning piece 4 may change its width along the line. Please also confirm the new stair's collision.
- **Level designer and writer:** the path is trodden snow. Does that give the keeper away before the window does?
- **Builder:** the roofs are 12.0 m long if laid three by two, on 12.8 m buildings. Check for a 0.4 m gap at each end.
- **Crossing artist:** the play layer has no value listed, so I could not check floes and ferry against the background.
