# Harbour at Grayle: last pass

**Not ready as it stands, but every fix is small.** Please don't scale the lighthouse: fog is hiding it, not size.
Four faults stop or mislead the player: the stair can't be climbed, the ice can't be seen, the lit window faces
away, and the crossing's rocks cover the floes. The busiest view costs **889 draw calls against 500**. After one
kit setting it costs **55**.

I worked from the files only and have not seen any of this on screen. Checks for the new build are at the end.

## Must go in tonight

**1. Lighthouse: change the fog, keep scale 1.0** (`light.json`)
At 180 m the fog leaves e^(-0.015 x 180) = 6.7% of the tower. Its difference from the sky is 0.23 x 0.067 =
**0.015**; the rule is 0.15. At 1.5 times the size it is still 0.015, and the tower's true scale is lost.
Lower density alone would show the edge of the land, so the fog has to start later. With this sky, no start nearer
than about 167 m can meet both rules.

| Fog | Start | Density | Tower against sky at 180 m (min 0.15) | Land colour left at 260 m (max 5%) |
|---|---|---|---|---|
| Now | 0 m | 0.015 | 0.015 | 2.0% |
| **New** | **175 m** | **0.037** | **0.191** | **4.3%** |

The tower passes out to 186 m, which allows for the camera trailing the player. The trade is that the harbour itself
loses its haze. Fog and sky both stay at 0.62, so the land still fades into the sky.

**2. Jetty stair is 0.3 m short** (`placements.json`)
Jetty 2.4 to terrace 6.9 is a 4.5 m climb. The pieces give 3.0 + 1.2 = 4.2, and the walker can step only 0.25, so
the player is stuck. Swap `stair_1m2` for **`stair_1m5`**: 4.5 m exactly, and its 6 m run fits the plan.

**3. Ice is invisible** (material)
All three patches read 7 on a path that reads 7. The rule is 3 steps. Set the ice to **value 0.33 (step 3)**, dark
clear ice: 4 steps from the path, 6 from the snow. Don't rely on shine. The sun is behind the camera, so ice will not
glint at the player.

**4. The lit window can't be seen** (`placements.json`)
It faces east (90) and the camera only looks north. New **`faces_deg`: 180**. Put it on the **west wall panel** of
the south front, nearest the jetty, sill about 1.2 m up so the terrace edge doesn't hide it. The low sun hits that
wall, so set its glow to **value 0.90, 2700 K**, against a wall at about 0.4.

**5. Crossing: foreground rocks hide the hazards** (`crossing.json`)
`fore_rocks` is solid from y 770 with no gaps. The floes sit at 800 to 900, so they are fully covered, with the lower
130 px of the ferry. Move the layer down 150 px: **`opaque_y_px`: [920, 1080]**.

**6. Crossing: near shore runs out** (`crossing.json`)
It needs 1920 + 0.5 x 6400 = 5120 px and is 4096. A hole opens after 4352 px of travel, about two thirds across.
Set **`image_width_px`: 5120**, which means painting 1024 px more. If that can't be done tonight, use factor
**0.34**, which needs exactly 4096.

**7. Draw calls** (kit)
140 net floats x 3 materials x 2 for shadow = 840 calls. Set `net_float` **`instanced`: true**: 6 calls, same look.

## True to the place: our players will notice

| What | Saw | New value | Why |
|---|---|---|---|
| Sun height | 38 degrees | **5.6** | Noon, 21 December, 61 N: 90 - 61 - 23.4. Shadows run north, 10 times each object's height |
| Sun colour | 4300 K | **3300 K** | My judgement for a sun this low |
| Cliffs 2, 4, 5 | yaw 180, 90, 180 | **0** | They dip west, south and west. The island's beds dip east |
| Pines | lean to 225 | **45** | They lean into a south-west wind |
| Kelp | 1.4 to 1.9 m | **0.0 to 0.4 m** | Kelp lives around low water (0.3), below the wrack, not among the barnacles |
| Keeper's door texture | 512 px, 0.35 texel per pixel | **1024 px**, 0.69 | Minimum is 0.5 at 2 m |

If five matching cliffs look repeated, vary their depth or sink them a little. Don't turn them.

## Cost of the busiest view

This assumes every listed piece is in view, with shadow casters counted twice.

| | Before: calls | Before: triangles | After: calls | After: triangles |
|---|---|---|---|---|
| Net floats | 840 | 50,400 | 6 | 50,400 |
| Boats | 16 | 51,200 | 16 | 51,200 |
| Lighthouse | 6 | 28,000 | 6 | 28,000 |
| Terrain | 4 | 180,000 | 4 | 180,000 |
| Pines | 4 | 145,600 | 4 | 145,600 |
| Cliffs | 2 | 380,000 | 2 | 380,000 |
| Grass | 1 | 62,400 | 1 | 62,400 |
| Walls, posts, roofs, door, window | 12 | 30,100 | 12 | 30,100 |
| Stairs | 4 | 2,640 | 4 | 2,800 |
| **Total** | **889** | **930,340** | **55** | **930,500** |
| Budget | 500 | 1,200,000 | 500 | 1,200,000 |

The sea, jetty, quay wall and smoke have no kit entry, so they are not counted. There is room for 445 calls and
269,500 triangles.

## Checked, leave alone

- Smoke drifts to 45, right for the wind. Doorstep faces south. Wall lengths match both footprints.
- Path against snow is 7 against 9, which passes. The 14 pines match the plan.
- Black stain, barnacle and wrack heights are right. Barnacle and wrack overlapping is natural.
- Every other texture passes. The lighthouse's 2048 is far more than it needs, but it does no harm tonight.
- Crossing: sky, far hills (2560 of 2560) and islands (3520 of 3600) are wide enough. Layer values darken evenly
  toward the player.

## Questions, not changed

- **Cliff gap (level designer):** the kit says the camera stays 30 m from the cliffs, but the path runs through them.
  Their texture falls below the rule nearer than 11.6 m. Can the player get there tonight? Five 8 m pieces edge to
  edge would also fill the gap, and the file gives no positions, so check that it is open.
- **Buildings:** the net shed has no door. Corner posts are listed on both sides, so they may be doubled. Three 4 m
  roof pieces cover 12.0 m of a 12.8 m house. Are these intended?
- **Crossing:** the file gives no value for the floes or the water, so I can't check that the floes stand out by 3 steps.

## Look at these in the new build

1. From the jetty: the tower stands out, and the window is noticed before the smoke.
2. Walk from the jetty to the door without a snag at the stair.
3. Capture the greyscale view again. The old one has the old fog and sun in it. Confirm ice, path and doorstep read.
4. Long shadows reach full length and aren't cut off by the shadow distance.
