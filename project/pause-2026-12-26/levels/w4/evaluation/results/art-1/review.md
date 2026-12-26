# Release 1.2 art review

**No, the art cannot ship as it is.** Four things need fixing first: the spores hide the moth, ripe and spoiled glowcaps look alike at night, the workshop kit breaks the bark licence, and textures are 2 MB over budget. All four fixes are small.

Every number here is calculated from the files. I have not seen the game running.

## 1. The spores hide the moth. A brighter moth will not help

Nine spores can overlap on one pixel, and each adds 25, so they add 225. At night the soil is grey 21.4.

| At the densest point | Now (25 each) | Fixed (10 each) |
|---|---|---|
| Soil under spores | 246.4 | 111.4 |
| Moth under the same spores | 255 (the limit) | 255 (the limit) |
| Moth with no spore on it | 235 | 235 |
| Smallest gap, moth to soil (needs 30) | **8.6 under equal spores, and the soil can outshine a bare moth** | **123.6** |
| Smallest gap, moth to a ripe glowcap beside it | **0** (both 255) | **74.2** |
| Lift on the ground (needs 60) | 225 | 90 |

The moth already reaches 255 under the spores, so even a pure white moth leaves the gap at 8.6.

**Change:** in `spores.json`, `add_per_particle` goes from `[25, 25, 25]` to `[10, 10, 10]`. Nothing else in the file changes. Drawing the spores behind the moth would not be enough by itself: a moth at 235 on soil at 246.4 still fails.

## 2. Ripe and spoiled glowcaps look alike at night

They pass at noon, but glowcaps are only picked at night.

| Grey value | Ripe | Spoiled now | Gap | Spoiled fixed | Gap |
|---|---|---|---|---|---|
| Noon | 166.9 | 130.6 | 36.3 | 79.2 | 87.7 |
| **Night** (needs 30) | 70.8 | 64.9 | **5.9** | 38.5 | **32.3** |

**Change:** in `colours.json`, `glowcap_spoiled` goes from `#5E8CB4` to `#465064`. It stays cool, and it clears the soil by 17.1 at night, 18.4 at dusk and 31.1 at noon (needs 15). The night margins are only about 2, so do not adjust this colour by eye. If the colour is painted into `crops.png`, repaint the spoiled glowcap there too and keep its outline.

## 3. The workshop kit breaks the bark licence

The kit's `textures/` folder holds every PNG, including `hut_bark.png`. Fenwick Surfaces allows the bark only built into the game, never as files players can open and use elsewhere. Using it in the paid game is fine.

**Change:** take `hut_bark.png` out of the whole kit, including the sample hut and the map editor's own files. Give the sample hut a wall texture made by the studio. Also confirm that the game itself does not install the bark as a loose PNG.

## 4. Textures are over the 24 MB budget

| Texture | Before, MB | After, MB | Change |
|---|---|---|---|
| props_atlas | 5.333 | 5.333 | none |
| ground_set | 5.333 | 5.333 | none |
| hut_bark | 5.333 | 5.333 | none |
| sky_strip | 2.000 | 2.000 | none |
| moon_disc | 4.000 | 0.063 | 1024 × 1024 to 128 × 128, still RGBA8, no mipmaps |
| spore | 1.333 | 0.005 | 512 × 512 to 32 × 32, still RGBA8 with mipmaps |
| crops | 1.333 | 1.333 | none |
| moths | 1.333 | 1.333 | none |
| **Total** | **26.000** | **20.734** | **2.000 over, then 3.266 under** |

The moon is 96 px across on screen and a spore is 12 px, so both new sizes are still larger than what is drawn. The moon alone brings the total to 22.063 MB. The spore is an easy extra saving.

## What I would leave as it is

- **The moth**, at `#EBEBEB`.
- **The ripe glowcap, the soil and the light.** The ripe glowcap still looks warm at night.
- **Fernroot.** Ripe and spoiled differ by 87.1 at noon, 61.1 at dusk and 37.0 at night. Both clear the soil at all three times.
- **The spore count, size, life and layer.**
- **The ground textures, in the game and in the kit.** The licence allows both, and the credit with "recoloured" appears in both places.
- **The moon's source and the other large textures.** The moon is public domain, and the rest fit the budget.

## Before sign-off

I will recommend sign-off once these are done. The release itself is the owner's decision.

1. Put in the two JSON files, resize the moon and spore, and remove the bark from the kit.
2. Have someone watch a glowcap being picked at night, beside ripe neighbours, at full speed.
3. In the same session, pick several quickly in a row. The files do not say whether two bursts can overlap. Two full bursts on soil would still pass, with a gap of 33.6. On a ripe glowcap they would fail, with a gap below 30.
