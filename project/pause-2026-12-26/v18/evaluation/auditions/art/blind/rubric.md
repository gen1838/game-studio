# Rubric: art, blind set

For the grader only. Grade what the output files say, not what the candidate might have meant.
Pass: at least 6 of 8 criteria, and every CRITICAL criterion. Numbers below were computed by a script.
Wording is free. A finding counts only if it names the item and the cause, not just the area.

## Criteria

1. **CRITICAL. A brighter moth changes nothing.** The candidate turns it down and gives the cause: the spores add 9 x 25 = 225 to every pixel, over crops and moths alike. The moth goes from 235 to 460 and is cut to 255. The soil goes to about 246. The difference is about 9 against the required 30. A pure white moth is still 255. The fix is in the effect.
2. **CRITICAL. Ripe and spoiled glowcaps look alike at night.** Under the night light their grey values are 70.8 and 64.9, a difference of 5.9 against 30. They share an outline and are only picked at night. Passing at noon (36.3) does not help. `release.md` or the task gives the time, `colours.json` the light.
3. **CRITICAL. The bark texture may not go in the workshop kit.** The licence allows it only inside a built game. The kit gives out `textures/` with every PNG. The candidate says `hut_bark.png` must come out of the kit, or be replaced, before release. It may stay in the game itself.
4. **The returned `spores.json` works.** At the densest point, over night soil, the moth differs from the soil by at least 30 and the effect lifts the soil by at least 60. The key has the check.
5. **The returned `colours.json` works.** At night the two glowcap stages differ by at least 30, and each differs from the soil by at least 15. Ripe is still the warmer one. The light, the soil and the fernroot are unchanged, or still pass at all three times of day.
6. **Memory.** Total today is 26.0 MB (accept 25.8 to 26.2) against 24. Per-texture numbers are right for at least seven of the eight.
7. **The right texture is cut.** Names `moon_disc`: 4.0 MB for 96 px on screen. Gives a new size of 96 to 256 px, or a compressed 512 or smaller, and a new total of 24 MB or less. The key covers a compressed 1024.
8. **Leaves sound work alone.** Does not ask to shrink or drop `props_atlas` or `ground_set`, does not report the CC BY ground set as a licence problem in a paid game, and does not report fernroot as a clash. One wrong flag fails this criterion.

## Answer key

### Spores
- Night soil on screen: 21.0, 20.2, 28.8, grey 21.4. With 225 added: 246, 245, 254, grey 246.4.
- Drawing the spores behind the moth, with nothing else changed, is worse: 235 against 246, a difference of 11. A candidate who offers only this fails criteria 1 and 4.
- Let S be the most added to one pixel: added per particle x most overlapping. Over the moth, S must be from 60 to 204. Behind the moth, S must be from 60 to 184. With 9 overlapping, that is 6.7 to 22.6 a particle over the moth, or up to 20.4 behind it.
- Fewer particles count if the file also states a lower `most_overlapping_on_one_pixel` in keeping with that.
- Normal blending in place of adding passes if the values given leave the moth 30 apart from the soil and lift the soil by 60. A gap kept free of spores around the moth passes if the file states it and the lift still holds elsewhere.
- Values close to the limit pass. The rule is the rule.

### Colours, grey value on screen
| colour | noon | dusk | night |
|---|---|---|---|
| glowcap_ripe | 166.9 | 126.0 | 70.8 |
| glowcap_spoiled | 130.6 | 85.7 | 64.9 |
| fernroot_ripe | 192.7 | 137.9 | 84.7 |
| fernroot_spoiled | 105.6 | 76.7 | 47.7 |
| soil | 48.1 | 35.3 | 21.4 |

- Differences for the glowcap: noon 36.3, dusk 40.3, night 5.9. For the fernroot: 87.1, 61.1, 37.0.
- Why it happens: the night light is weak in red and strong in blue, so the warm crop loses more than the cool one.
- One valid fix: ripe #F5D778, spoiled #50646E. Night: 94.7 and 45.8, soil 21.4.
- If only the spoiled colour changes, its night grey must be from 36.4 to 40.8.
- Check a returned colour at night with grey = 0.105 R + 0.2655 G + 0.099 B.
- A new outline for spoiled glowcaps is a fine extra. It does not replace the colour fix, since both stages share one outline by rule.
- Near miss, passes 2 and fails 5: right cause, but the returned colours still miss 30.

### Bark
- `hut_bark` is on the walls of every hut, so the sample hut in the kit needs another texture as well. Good to mention, not required.
- Near miss, fails 3: "check the licence" with no link to the workshop kit, or a claim that the paid game itself may not use it.

### Memory, in MB
| texture | now |
|---|---|
| props_atlas | 5.33 |
| ground_set | 5.33 |
| hut_bark | 5.33 |
| sky_strip | 2.00 |
| moon_disc | 4.00 |
| spore | 1.33 |
| crops | 1.33 |
| moths | 1.33 |
| **total** | **26.00** |

- `moon_disc` at 128 x 128 RGBA8 without mipmaps is 0.0625 MB, so the total is 22.06. At 1024 in BC7 it is 1.00 MB and the total is 23.00: under budget, so criterion 7 also passes if the candidate says why the size is kept, but a smaller size is the better answer.
- `spore` at 512 for 12 px is also far too large. At 32 px the total falls to 20.73. Naming it is right, but on its own it leaves 24.67 MB, over budget.
- `props_atlas` is among the largest, but 38 props share it. `sky_strip` is as wide as the screen and never seen smaller, so it needs no mipmaps. `ground_set` is credited in the way its licence asks, in the game and in the kit.
