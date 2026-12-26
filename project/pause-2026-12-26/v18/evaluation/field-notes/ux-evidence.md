# Evidence (desk `uxreal`; scores are the measured half, out of 50)

Attempts: 562c83 (33.0), 0bd017 (32.2), b64609 (31.2), dfe7b6 (29.1), 5335bc (28.5), ec0ba7 (22.7). Each fix went alone into a copy, rescored in full with the unchanged scorer.

**What everyone lost.** Presses per job: 3.9 of 16 on average, notes and plain alike. Following a suggestion was already cheap in all six (1.6 to 1.9 presses, television pad). The player's own choice cost 3.5 to 4.7 there, and 1.9 to 2.7 on an upright phone.

**Why they missed it.** One bot pressed only "most urgent". One audit pressed random keys and checked layout only. One attempt printed the right average, set no target, and moved on. No attempt worked as step 1 asks: it comes from a shared gap, not from a winner's habit.

| Rule | Seen in | Before and after | Verdict |
|---|---|---|---|
| Count the player's own choices | all six | Gap measured; the habit itself was not tested | likely |
| Adjustment buttons on the thing, on phones | all six | b64609 31.2 to **33.9**; 562c83 33.0 to **35.4**; 5335bc 28.5 to **31.5**. Upright phone presses per job: 1.6 to 1.3, 1.8 to 1.5, 2.1 to 1.6. One other part fell by 0.2 in two of them | **proven** |
| Top alarm's answer stays pinned at large text | 0bd017, 5335bc; probably dfe7b6 | 0bd017 32.2 to **34.1**; 5335bc 28.5 to **31.1**. No other part fell by more than 0.1 | **proven** |
| A held button names its object | b64609, named by both experts | Not tested. 562c83 already does it and was not faulted | likely |
| No stray letters | all six, 12 to 33 cases each over seven screens | Cases: 0bd017 28 to 0, b64609 33 to 0, 5335bc 18 to 0, 562c83 23 to 6. Score unchanged (0bd017 32.2 to 32.2) | likely |
| A last fitting step that removes repeats | all six slice something, 2 to 17 cases | Laptop, long words: b64609 7 to 0, 562c83 2 to 0. Score flat: 31.2 to 31.0, 33.0 to 33.1 | likely |

The last two rest on judges' complaints (space was their lowest mark, 5.5 of 10), my counts, and my eye on before and after pictures. No judge saw the fixes.

## Fixes that failed or were dropped
- **Adjustment buttons squeezed into two-column phone tiles** (562c83): no phone gain. Long names made the automatic layout choose a level that hides them. One row per thing worked. Tiles worked in 5335bc, which already kept an empty strip.
- **The same buttons on wide screens too** (5335bc): 30.0, against 31.5 on phones only. More stops to cross; the busy shift lost 1.7. In 562c83 wide buttons, part of its fix above, still paid.
- **Alarm bar as a button that opens the full choice**: b64609 31.2 to 31.6, 562c83 33.0 to 32.7. The alarm part gained in both (+0.2, +0.4), but ordinary jobs lost 0.7 in one, cause unknown. Left out.
- **All fixes together**: 562c83 35.5; b64609 33.3, below its best single fix. The bar button added about 10 px, so the layout hid the adjustment buttons.
- **Break points in every long word**: removed stray letters but split words that had fitted.
- **Removing repeats without measuring heights again** (b64609): nothing moved.

## Not solved
- ec0ba7 lost a room in the busy shift. One choice in its long, one-column people list took 19 pad presses. Not tested.
- Choosing a person for a far room often still costs 4 to 8 pad presses.

## The script
`faults.mjs` (76 lines) counts key presses, phone taps and swipes, stray letters and sliced buttons:
- Phone taps for an adjustment, before and after the fix: 2.0 to 1.0 in b64609, 562c83 and 5335bc.
- Pad presses, every pair: 5.2 in b64609, 5.7 in 562c83. After the fix in 562c83 (walk cut short), turning down fell from 6.3 to 4.8 and other actions rose by up to 0.6.

It needs actions named in an attribute and works best with a frozen clock. It does not notice covered buttons.
