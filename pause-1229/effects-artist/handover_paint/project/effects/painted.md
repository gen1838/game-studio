# The effects in the painted look

By `effects`, 2026-12-29, after D47. Pictures: `painted.png`.

No effect of flights 1 to 3 is drawn with black ink any more. Places, sizes, timing and meaning are unchanged, unless named here.

| Effect | Now |
|---|---|
| Rising seeds | Light heart, gold, deep shaded side. No line |
| The same from afar | From 110 to 230 m a faint golden veil makes one shape of the column, about half of the seeds go, strokes get broader |
| Open, hit, scraps | Thin line in blue, orange or the cloth's own deep colour |
| Dust, splash | Soft balls, light above, blue-grey below. No line |
| Bolts | Thin dark red line, amber for yours |
| Bell | Heart with a glow, rings with a deep orange rim |
| Slip, speed, wake | White above, blue below, soft sides |
| Snow, rain | Soft, no edge line. Swathes in cloud are art's |

**Files:** `seeds.gd` and the shaders `seeds`, `marks`, `bolt`, `bell_glow`, `wake_lines`, `speed_lines`, `streaks`, `weather` in `kitewake/look/effects/`. Same draws as before; the veil is part of the seeds' draw, two triangles more for each column.

## Is warm air as easy to find as before?

Column of 60 m radius and 240 seeds, 8:00, 960 by 540, blurred like a glance. Sum of all visible colour difference (dE over 8), in thousands. "Before" is the ink version in the painted world.

| | Before | Now |
|---|---|---|
| Sky, 90 m | 184 | 221 |
| Sky, 300 m | 115 | 205 |
| Cloud, 300 m | 257 | 502 |
| Rock, 300 m | 239 | 596 |

- Much of the gain at 300 m is the large faint veil.
- **By lightness alone it is weaker:** cloud 123, now 26; sky 59, now 15; rock 104, now 79. The dark lines did that before.
- Three kinds of colour blindness, simulated with a slightly stronger veil: stronger than before in all 12 cases.
- 17:00 and 22:30 were filmed with that earlier veil: PASS by eye.

## Checks

| Check | Result |
|---|---|
| Effects checks, private copy with art's look of 28 December | 11 of 11 PASS |
| First Whistle, flown for 60 s, hit to fall in rows of pictures | PASS by eye |
| The Letter, first 26 s | PASS by eye |
| Snow and rain, still pictures while flying | PASS by eye |
| Finding test with a person who has not seen it | NOT_RUN |
| Total colour blindness | NOT_RUN; by the figures above expect it to be weaker |
| Less motion in the new look | NOT_RUN |
| Frame time on a player's computer | NOT_RUN |

## Still with the old ink

Falling leaves, the line and its crates, fire, the patrol's lamp. None of them was found in flights 1 to 3.
