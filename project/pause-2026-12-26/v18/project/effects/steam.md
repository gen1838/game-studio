# Steam

By `effects`, 2026-12-25, second version. **Message:** somebody is home; the biggest plume is the harbour machine. It never means lift: white, leaning over with the wind; no gold, no spiral.

**Why again:** the lead read the first version's curls as paper ribbons or birds. They floated free and had pointed ends.

**Files:** `kitewake/look/effects/steam.gd`, `steam_plume.gdshader`. No textures; all made in code for this project.

## The drawing

A fat white stem in the mouth, a chain of rounded puffs that grow and lean, one or two small curls at the end. One grey step, a thin line on the shaded side only. A pipe has about 1.45 times the steam of a chimney at equal size, and pipes also get larger sizes.

## Timing sheet

From the moment a puff leaves its vent. Everything reads game time.

| | Chimney | Pipe |
|---|---|---|
| Next puff after | 0.95 to 1.15 s | 0.68 to 0.83 s; every fourth is left out, the rest |
| Neck pinches off | about 1.1 s | about 1.0 s |
| Turns into curls | 2.2 to 3.0 s | 2.0 to 2.6 s |
| Gone | 3.7 s | 3.3 s |

Weaker springs (`strength`, its own for each call): smaller, slower. **Less motion:** 0.4 of the pace, less drift, still there.

## For environment

`SteamLook.at(vents, strength)`, already called in `sky/island.gd`. Each vent must sit in the middle of its mouth: the stem starts there.

## Checks

| Check | Result |
|---|---|
| In the game, flight 2, same drive before and after, pale rock and sky; one plume at 0.5, 1.0, 1.5 s | PASS by eye, `steam-before-after.png` (left old mist, right new). The houses changed too: that is environment's and art's work |
| Before the cloud sea in the game | PASS by eye, `steam-on-cloud.png`, from about 45 m and more |
| White, pale and dark walls; less motion; 17:18, 23:00; strength 1, 0.5, 0 together | PASS on a test bench, `steam-times.png`. On pure white only the grey and the line hold the shape |
| Cost | One draw call and 2 triangles a vent. Visible steam: 7.9% of the picture from 14 m, 6.9% for ten vents at 38 m. The shader is heavier than before |
| Developer check | PASS, 1 of 1. It does not test steam |
| Less motion through the saved setting in the game | NOT_RUN for this version |
| Frame time on a player's computer, look in motion | NOT_RUN |

**Found on the way:** a drive's `"save"` has no effect. The driver loads it, then `Game._ready` loads the normal save over it. For the architect.
